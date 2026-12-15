//! Non-Windows placeholder for the Kill Switch.
//!
//! The helper service only ships on Windows, but the crate must keep building
//! (and testing) everywhere, so the platform layer degrades to explicit
//! "unsupported" results instead of silently pretending to guard anything.

use anyhow::{anyhow, Result};

use super::plan::FilterSpec;
use super::{AppliedConfig, TunInterface};

const UNSUPPORTED: &str = "Kill Switch is only supported on Windows";

pub(super) fn is_supported() -> bool {
    false
}

pub(super) fn verify_core_binary(_path: &str) -> Result<()> {
    Err(anyhow!(UNSUPPORTED))
}

pub(super) fn verify_gui_binary(_path: &str) -> Result<()> {
    Err(anyhow!(UNSUPPORTED))
}

pub(super) fn resolve_app_id(_path: &str) -> Result<Vec<u8>> {
    Err(anyhow!(UNSUPPORTED))
}

pub(super) fn resolve_tun_luid(_tun: &TunInterface) -> Result<Option<u64>> {
    Err(anyhow!(UNSUPPORTED))
}

pub(super) fn apply(_config: &AppliedConfig, _plan: &[FilterSpec]) -> Result<u32> {
    Err(anyhow!(UNSUPPORTED))
}

pub(super) fn remove_all() -> Result<u32> {
    Err(anyhow!(UNSUPPORTED))
}

pub(super) fn count_filters() -> Result<u32> {
    Ok(0)
}

pub(super) fn close_session() {}
