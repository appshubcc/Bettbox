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

fn run(command: Command) -> i32 {
    match command {
        Command::Help => {
            println!("{USAGE}");
            0
        }
        Command::ResetKillSwitch => match killswitch::reset() {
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
        },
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
