//! Bettbox Kill Switch — fail-closed Windows Filtering Platform (WFP) guard.
//!
//! The Kill Switch installs a dedicated WFP provider and a highest-priority
//! user-mode sublayer that permits only what the VPN needs (loopback IPC, the
//! verified core binary, the active TUN adapter, DHCP and optionally LAN) and
//! blocks everything else on the four ALE authorization layers, for IPv4 and
//! IPv6 alike. Because the rules live in the kernel, a core crash, a TUN drop
//! or a profile switch cannot leak a single packet, and the helper service can
//! restart the core without ever opening the guard.
//!
//! Module layout:
//! * [`plan`] — the filter policy as platform-independent data (unit-tested).
//! * `windows` — the WFP engine, transactions and raw filter construction.
//! * `stub` — no-op implementation so non-Windows targets keep compiling.
//!
//! Every fallible path returns a structured error: the helper is built with
//! `panic = "abort"`, so a panic here would take the whole service down.

pub mod plan;

#[cfg(not(windows))]
mod stub;
#[cfg(windows)]
mod windows;

#[cfg(not(windows))]
use stub as imp;
#[cfg(windows)]
use windows as imp;

use anyhow::{anyhow, bail, Context, Result};
use once_cell::sync::Lazy;
use serde::{Deserialize, Serialize};
use std::sync::{Mutex, MutexGuard};

const UNSUPPORTED: &str = "Kill Switch is only supported on Windows";

fn default_true() -> bool {
    true
}

/// TUN adapter reference: an interface name (resolved to a LUID at apply time)
/// or a raw interface LUID.
#[derive(Debug, Clone, PartialEq, Eq, Deserialize, Serialize)]
#[serde(untagged)]
pub enum TunInterface {
    Name(String),
    Luid(u64),
}

impl TunInterface {
    fn describe(&self) -> String {
        match self {
            TunInterface::Name(name) => name.clone(),
            TunInterface::Luid(luid) => format!("luid:{luid}"),
        }
    }
}

/// Body of `killswitch.enable`.
#[derive(Debug, Clone, Deserialize)]
pub struct EnableParams {
    /// Absolute path of `BettboxCore.exe`; verified against the embedded hash.
    pub core_exe_path: String,
    #[serde(default)]
    pub tun_interface: Option<TunInterface>,
    #[serde(default = "default_true")]
    pub allow_lan: bool,
    #[serde(default)]
    pub strict_mode: bool,
    /// Absolute path of the GUI, exempted for the lockdown health probe.
    #[serde(default)]
    pub gui_exe_path: Option<String>,
    /// Local proxy listener ports, blocked on loopback during lockdown.
    #[serde(default)]
    pub proxy_ports: Vec<u16>,
    /// Apply the policy directly in lockdown (used when the guard is
    /// re-armed, e.g. on a core restart, while a lockdown is in effect).
    #[serde(default)]
    pub lockdown: bool,
}

/// Body of `killswitch.lockdown`.
#[derive(Debug, Clone, Deserialize)]
pub struct LockdownParams {
    pub enabled: bool,
}

/// Body of `killswitch.update_tun`.
#[derive(Debug, Clone, Deserialize)]
pub struct UpdateTunParams {
    #[serde(default)]
    pub tun_interface: Option<TunInterface>,
}

/// Snapshot returned by every command and by `killswitch.status`.
#[derive(Debug, Clone, Serialize, PartialEq, Eq)]
pub struct KillSwitchStatus {
    pub supported: bool,
    pub active: bool,
    /// `"standard"`, `"strict"` or `"none"`.
    pub mode: &'static str,
    pub lockdown: bool,
    pub filter_count: u32,
    pub tun_bound: bool,
    pub tun_interface: Option<String>,
    pub allow_lan: bool,
    pub core_exe_path: Option<String>,
    pub last_error: Option<String>,
}

/// Configuration that produced the filter set currently in the kernel.
#[derive(Debug, Clone)]
pub struct AppliedConfig {
    pub core_exe_path: String,
    pub core_app_id: Vec<u8>,
    pub gui_app_id: Option<Vec<u8>>,
    pub tun_interface: Option<TunInterface>,
    pub tun_luid: Option<u64>,
    pub allow_lan: bool,
    pub strict_mode: bool,
    pub proxy_ports: Vec<u16>,
}

#[derive(Default)]
struct Runtime {
    config: Option<AppliedConfig>,
    lockdown: bool,
    filter_count: u32,
    last_error: Option<String>,
}

static RUNTIME: Lazy<Mutex<Runtime>> = Lazy::new(|| Mutex::new(Runtime::default()));

fn lock() -> MutexGuard<'static, Runtime> {
    RUNTIME.lock().unwrap_or_else(|e| e.into_inner())
}

fn apply_config(config: &AppliedConfig, lockdown: bool) -> Result<u32> {
    let plan = plan::build(&plan::PlanInput {
        core_app_id: &config.core_app_id,
        gui_app_id: config.gui_app_id.as_deref(),
        tun_luid: config.tun_luid,
        allow_lan: config.allow_lan,
        lockdown,
        proxy_ports: &config.proxy_ports,
    });
    imp::apply(config, &plan)
}

fn snapshot(rt: &Runtime) -> KillSwitchStatus {
    let config = rt.config.as_ref();
    KillSwitchStatus {
        supported: imp::is_supported(),
        active: config.is_some(),
        mode: match config {
            Some(config) if config.strict_mode => "strict",
            Some(_) => "standard",
            None => "none",
        },
        lockdown: rt.lockdown && config.is_some(),
        filter_count: rt.filter_count,
        tun_bound: config.map(|c| c.tun_luid.is_some()).unwrap_or(false),
        tun_interface: config.and_then(|c| c.tun_interface.as_ref().map(TunInterface::describe)),
        allow_lan: config.map(|c| c.allow_lan).unwrap_or(false),
        core_exe_path: config.map(|c| c.core_exe_path.clone()),
        last_error: rt.last_error.clone(),
    }
}

fn record<T>(rt: &mut Runtime, result: Result<T>) -> Result<T> {
    match &result {
        Ok(_) => rt.last_error = None,
        Err(error) => rt.last_error = Some(format!("{error:#}")),
    }
    result
}

fn unsupported<T>() -> Result<T> {
    Err(anyhow!(UNSUPPORTED))
}

fn ensure_supported() -> Result<()> {
    if imp::is_supported() {
        Ok(())
    } else {
        unsupported()
    }
}

/// Arm the Kill Switch.
///
/// The whole policy is applied in one WFP transaction: either the complete
/// filter set becomes active or nothing changes, so a failure can never leave
/// a half-open guard behind.
pub fn enable(params: EnableParams) -> Result<KillSwitchStatus> {
    let mut rt = lock();
    let result = enable_inner(&mut rt, params);
    record(&mut rt, result)?;
    Ok(snapshot(&rt))
}

fn enable_inner(rt: &mut Runtime, params: EnableParams) -> Result<()> {
    ensure_supported()?;

    let core_exe_path = params.core_exe_path.trim().to_string();
    imp::verify_core_binary(&core_exe_path).context("core binary verification failed")?;
    let core_app_id =
        imp::resolve_app_id(&core_exe_path).context("failed to resolve the core application ID")?;

    let gui_exe_path = params
        .gui_exe_path
        .map(|path| path.trim().to_string())
        .filter(|path| !path.is_empty());
    let gui_app_id = match gui_exe_path.as_deref() {
        Some(path) => {
            imp::verify_gui_binary(path).context("GUI binary verification failed")?;
            Some(imp::resolve_app_id(path).context("failed to resolve the GUI application ID")?)
        }
        None => None,
    };

    let tun_interface = params.tun_interface.filter(|tun| match tun {
        TunInterface::Name(name) => !name.trim().is_empty(),
        TunInterface::Luid(luid) => *luid != 0,
    });
    // A missing adapter is not an error: the Kill Switch is armed before TUN
    // comes up, and `update_tun` binds it once the core creates the adapter.
    let tun_luid = match tun_interface.as_ref() {
        Some(tun) => imp::resolve_tun_luid(tun).context("failed to resolve the TUN interface")?,
        None => None,
    };

    let config = AppliedConfig {
        core_exe_path,
        core_app_id,
        gui_app_id,
        tun_interface,
        tun_luid,
        allow_lan: params.allow_lan,
        strict_mode: params.strict_mode,
        proxy_ports: plan::sanitize_proxy_ports(&params.proxy_ports),
    };

    let filter_count = apply_config(&config, params.lockdown)?;
    rt.config = Some(config);
    rt.lockdown = params.lockdown;
    rt.filter_count = filter_count;
    Ok(())
}

/// Disarm the Kill Switch and remove every Bettbox WFP object.
pub fn disable() -> Result<KillSwitchStatus> {
    let mut rt = lock();
    let result = remove_inner(&mut rt);
    record(&mut rt, result)?;
    Ok(snapshot(&rt))
}

fn remove_inner(rt: &mut Runtime) -> Result<()> {
    ensure_supported()?;
    let removed = imp::remove_all()?;
    rt.config = None;
    rt.lockdown = false;
    rt.filter_count = 0;
    crate::ops::logs::log_message(format!(
        "Kill Switch disabled, removed {removed} WFP filter(s)"
    ));
    Ok(())
}

/// Emergency recovery: force-remove all Bettbox WFP filters, the sublayer and
/// the provider, regardless of what the helper believes is installed.
pub fn reset() -> Result<KillSwitchStatus> {
    let mut rt = lock();
    let result = (|| -> Result<()> {
        ensure_supported()?;
        let removed = imp::remove_all()?;
        imp::close_session();
        let remaining = imp::count_filters()
            .context("failed to verify the Kill Switch rule count after reset")?;
        if remaining > 0 {
            rt.filter_count = remaining;
            bail!(
                "{remaining} Bettbox WFP filter(s) are still installed; \
                 stop the helper service and run reset-killswitch again"
            );
        }
        rt.config = None;
        rt.lockdown = false;
        rt.filter_count = 0;
        crate::ops::logs::log_message(format!(
            "Kill Switch reset, removed {removed} WFP filter(s)"
        ));
        Ok(())
    })();
    record(&mut rt, result)?;
    Ok(snapshot(&rt))
}

/// Enter or leave lockdown.
///
/// Lockdown revokes the TUN and LAN permits so no application traffic can
/// reach the core (and therefore no DIRECT fallback can leak), while keeping
/// the core itself able to re-establish the upstream tunnel.
pub fn set_lockdown(enabled: bool) -> Result<KillSwitchStatus> {
    let mut rt = lock();
    let result = (|| -> Result<()> {
        ensure_supported()?;
        let config = rt
            .config
            .clone()
            .ok_or_else(|| anyhow!("Kill Switch is not active"))?;
        if rt.lockdown == enabled {
            return Ok(());
        }
        let filter_count = apply_config(&config, enabled)?;
        rt.lockdown = enabled;
        rt.filter_count = filter_count;
        crate::ops::logs::log_message(format!(
            "Kill Switch lockdown {}",
            if enabled { "engaged" } else { "released" }
        ));
        Ok(())
    })();
    record(&mut rt, result)?;
    Ok(snapshot(&rt))
}

/// Re-resolve the TUN adapter (new LUID after a core restart) and re-apply.
///
/// An adapter that cannot be resolved right now leaves the TUN permit absent,
/// which keeps the guard closed until the adapter shows up again.
pub fn update_tun(params: UpdateTunParams) -> Result<KillSwitchStatus> {
    let mut rt = lock();
    let result = (|| -> Result<()> {
        ensure_supported()?;
        let mut config = rt
            .config
            .clone()
            .ok_or_else(|| anyhow!("Kill Switch is not active"))?;
        config.tun_interface = params.tun_interface.filter(|tun| match tun {
            TunInterface::Name(name) => !name.trim().is_empty(),
            TunInterface::Luid(luid) => *luid != 0,
        });
        config.tun_luid = match config.tun_interface.as_ref() {
            Some(tun) => {
                imp::resolve_tun_luid(tun).context("failed to resolve the TUN interface")?
            }
            None => None,
        };
        let filter_count = apply_config(&config, rt.lockdown)?;
        rt.config = Some(config);
        rt.filter_count = filter_count;
        Ok(())
    })();
    record(&mut rt, result)?;
    Ok(snapshot(&rt))
}

/// Current state, reconciled with what is actually installed in the kernel.
pub fn status() -> KillSwitchStatus {
    let mut rt = lock();
    if imp::is_supported() {
        match imp::count_filters() {
            Ok(count) => {
                rt.filter_count = count;
                if count == 0 && rt.config.is_some() {
                    // Removed behind our back (CLI reset, or a purged dynamic
                    // session): report the truth instead of a stale state.
                    rt.config = None;
                    rt.lockdown = false;
                }
            }
            Err(error) => rt.last_error = Some(format!("{error:#}")),
        }
    }
    snapshot(&rt)
}

/// Service shutdown: drop dynamic filters, keep persistent ones in strict mode.
pub fn shutdown() {
    let mut rt = lock();
    let strict = rt.config.as_ref().map(|c| c.strict_mode).unwrap_or(false);
    if imp::is_supported() && !strict {
        if let Err(error) = imp::remove_all() {
            crate::ops::logs::log_message(format!("Kill Switch teardown failed: {error:#}"));
        }
    }
    imp::close_session();
    rt.config = None;
    rt.lockdown = false;
    rt.filter_count = 0;
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn enable_params_accept_optional_fields() {
        let minimal: EnableParams =
            serde_json::from_str(r#"{"core_exe_path":"C:\\Bettbox\\BettboxCore.exe"}"#)
                .expect("minimal body");
        assert!(minimal.allow_lan, "allow_lan defaults to true");
        assert!(!minimal.strict_mode);
        assert!(!minimal.lockdown, "lockdown defaults to false");
        assert!(minimal.tun_interface.is_none());
        assert!(minimal.gui_exe_path.is_none());
        assert!(minimal.proxy_ports.is_empty());

        let full: EnableParams = serde_json::from_str(
            r#"{
                "core_exe_path":"C:\\Bettbox\\BettboxCore.exe",
                "tun_interface":"Bettbox",
                "allow_lan":false,
                "strict_mode":true,
                "gui_exe_path":"C:\\Bettbox\\Bettbox.exe",
                "proxy_ports":[7890,7891],
                "lockdown":true
            }"#,
        )
        .expect("full body");
        assert_eq!(
            full.tun_interface,
            Some(TunInterface::Name("Bettbox".into()))
        );
        assert!(!full.allow_lan);
        assert!(full.strict_mode);
        assert!(full.lockdown);
        assert_eq!(full.proxy_ports, vec![7890, 7891]);

        let by_luid: EnableParams = serde_json::from_str(
            r#"{"core_exe_path":"C:\\Bettbox\\BettboxCore.exe","tun_interface":1689399632855040}"#,
        )
        .expect("luid body");
        assert_eq!(
            by_luid.tun_interface,
            Some(TunInterface::Luid(1689399632855040))
        );
    }

    #[test]
    fn bodies_require_their_mandatory_fields() {
        assert!(serde_json::from_str::<EnableParams>(r#"{}"#).is_err());
        assert!(serde_json::from_str::<LockdownParams>(r#"{}"#).is_err());
        assert!(serde_json::from_str::<UpdateTunParams>(r#"{}"#).is_ok());
    }

    #[test]
    fn status_is_serializable() {
        let status = KillSwitchStatus {
            supported: true,
            active: true,
            mode: "strict",
            lockdown: false,
            filter_count: 42,
            tun_bound: true,
            tun_interface: Some("Bettbox".into()),
            allow_lan: true,
            core_exe_path: Some("C:\\Bettbox\\BettboxCore.exe".into()),
            last_error: None,
        };
        let value = serde_json::to_value(&status).expect("serialize");
        assert_eq!(value["mode"], "strict");
        assert_eq!(value["filter_count"], 42);
        assert_eq!(value["tun_bound"], true);
        assert!(value["last_error"].is_null());
    }

    #[cfg(not(windows))]
    #[test]
    fn commands_are_inert_without_windows() {
        assert!(!imp::is_supported());
        assert!(enable(EnableParams {
            core_exe_path: "C:\\Bettbox\\BettboxCore.exe".into(),
            tun_interface: None,
            allow_lan: true,
            strict_mode: false,
            gui_exe_path: None,
            proxy_ports: vec![],
            lockdown: false,
        })
        .is_err());
        assert!(disable().is_err());
        assert!(reset().is_err());
        assert!(set_lockdown(true).is_err());
        assert!(update_tun(UpdateTunParams {
            tun_interface: None
        })
        .is_err());

        let status = status();
        assert!(!status.supported);
        assert!(!status.active);
        assert_eq!(status.mode, "none");
        assert_eq!(status.filter_count, 0);
        shutdown();
    }
}
