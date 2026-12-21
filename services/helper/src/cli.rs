//! Command line entry points of the helper binary.
//!
//! The binary is normally started by the Service Control Manager with no
//! arguments. These subcommands exist so a user or developer can always
//! recover the network from an elevated prompt, even when the GUI and the
//! helper service are gone:
//!
//! ```text
//! BettboxHelperService.exe reset-killswitch
//! ```

use crate::killswitch;

const USAGE: &str = "\
Bettbox helper service

Usage:
  BettboxHelperService.exe                    Run as a Windows service (started by the SCM)
  BettboxHelperService.exe reset-killswitch   Remove every Bettbox WFP kill switch rule
                                              (run from an elevated prompt)
  BettboxHelperService.exe killswitch-status  Print the current kill switch state
";

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Command {
    ResetKillSwitch,
    KillSwitchStatus,
    Help,
}

/// Parse the first argument. `None` means "not a CLI invocation".
pub fn parse<I, S>(args: I) -> Option<Command>
where
    I: IntoIterator<Item = S>,
    S: AsRef<str>,
{
    let first = args.into_iter().next()?;
    match first.as_ref().trim().to_lowercase().as_str() {
        "reset-killswitch" | "killswitch-reset" | "--reset-killswitch" => {
            Some(Command::ResetKillSwitch)
        }
        "killswitch-status" | "--killswitch-status" => Some(Command::KillSwitchStatus),
        "help" | "--help" | "-h" | "/?" => Some(Command::Help),
        _ => None,
    }
}

/// Handle a CLI invocation, returning the process exit code.
pub fn dispatch<I, S>(args: I) -> Option<i32>
where
    I: IntoIterator<Item = S>,
    S: AsRef<str>,
{
    parse(args).map(run)
}

/// Name of the helper service, matching `service::windows::service_name`.
#[cfg(windows)]
fn helper_service_name() -> String {
    if let Ok(name) = std::env::var("HELPER_SERVICE_NAME") {
        if !name.trim().is_empty() {
            return name;
        }
    }
    std::env::current_exe()
        .ok()
        .and_then(|path| {
            path.file_stem()
                .map(|stem| stem.to_string_lossy().to_string())
        })
        .filter(|stem| stem.contains("Dev"))
        .unwrap_or_else(|| "BettboxHelperService".to_string())
}

/// Stop the Windows helper service so its dynamic WFP session is closed
/// before the CLI removes persistent leftovers.
///
/// WFP does not allow one session (the CLI's cleanup session) to delete
/// filters owned by another process's dynamic session. Stopping the service
/// closes that session, purging its filters, and returns once the SCM reports
/// the service as stopped (or the service does not exist).
#[cfg(windows)]
fn stop_helper_service() {
    use std::time::Duration;
    use windows::core::PCWSTR;
    use windows::Win32::System::Services::{
        CloseServiceHandle, ControlService, OpenSCManagerW, OpenServiceW, QueryServiceStatus,
        SC_MANAGER_CONNECT, SERVICE_CONTROL_STOP, SERVICE_QUERY_STATUS, SERVICE_STATUS,
        SERVICE_STOPPED, SERVICE_STOP,
    };

    let name = helper_service_name();
    let name: Vec<u16> = name
        .encode_utf16()
        .chain(std::iter::once(0))
        .collect();

    let manager = match unsafe {
        OpenSCManagerW(PCWSTR::null(), PCWSTR::null(), SC_MANAGER_CONNECT)
    } {
        Ok(handle) => handle,
        Err(_) => return,
    };
    let service = match unsafe {
        OpenServiceW(
            manager,
            PCWSTR(name.as_ptr()),
            SERVICE_STOP | SERVICE_QUERY_STATUS,
        )
    } {
        Ok(handle) => handle,
        Err(_) => {
            let _ = unsafe { CloseServiceHandle(manager) };
            return;
        }
    };

    let mut status = SERVICE_STATUS::default();
    let _ = unsafe { ControlService(service, SERVICE_CONTROL_STOP, &mut status) };
    for _ in 0..100 {
        if unsafe { QueryServiceStatus(service, &mut status) }.is_err() {
            break;
        }
        if status.dwCurrentState == SERVICE_STOPPED {
            break;
        }
        std::thread::sleep(Duration::from_millis(100));
    }

    let _ = unsafe { CloseServiceHandle(service) };
    let _ = unsafe { CloseServiceHandle(manager) };
}

#[cfg(not(windows))]
fn stop_helper_service() {}

fn run(command: Command) -> i32 {
    match command {
        Command::Help => {
            println!("{USAGE}");
            0
        }
        Command::ResetKillSwitch => {
            stop_helper_service();
            match killswitch::reset() {
                Ok(status) => {
                    println!("Kill Switch reset: all Bettbox WFP rules were removed.");
                    println!("  mode         : {}", status.mode);
                    println!("  filters left : {}", status.filter_count);
                    0
                }
                Err(error) => {
                    eprintln!("Kill Switch reset failed: {error:#}");
                    1
                }
            }
        }
        Command::KillSwitchStatus => {
            let status = killswitch::status();
            println!("supported     : {}", status.supported);
            println!("active        : {}", status.active);
            println!("mode          : {}", status.mode);
            println!("lockdown      : {}", status.lockdown);
            println!("filters       : {}", status.filter_count);
            println!("tun bound     : {}", status.tun_bound);
            println!(
                "tun interface : {}",
                status.tun_interface.as_deref().unwrap_or("-")
            );
            println!("allow lan     : {}", status.allow_lan);
            println!(
                "core          : {}",
                status.core_exe_path.as_deref().unwrap_or("-")
            );
            if let Some(error) = status.last_error.as_deref() {
                println!("last error    : {error}");
            }
            0
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn recognises_the_emergency_reset_command() {
        assert_eq!(parse(["reset-killswitch"]), Some(Command::ResetKillSwitch));
        assert_eq!(
            parse(["--reset-killswitch"]),
            Some(Command::ResetKillSwitch)
        );
        assert_eq!(parse(["killswitch-reset"]), Some(Command::ResetKillSwitch));
        assert_eq!(
            parse(["  Reset-KillSwitch  "]),
            Some(Command::ResetKillSwitch)
        );
    }

    #[test]
    fn recognises_status_and_help() {
        assert_eq!(
            parse(["killswitch-status"]),
            Some(Command::KillSwitchStatus)
        );
        assert_eq!(parse(["--help"]), Some(Command::Help));
        assert_eq!(parse(["/?"]), Some(Command::Help));
    }

    #[test]
    fn service_start_and_unknown_arguments_are_not_cli() {
        assert_eq!(parse(Vec::<String>::new()), None);
        assert_eq!(parse(["--service"]), None);
        assert_eq!(parse(["install"]), None);
    }
}
