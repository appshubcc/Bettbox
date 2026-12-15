// The IPC server is Windows-only. On other hosts the crate is built for its
// unit tests and the CLI, so the request-handling types are intentionally
// unused there.
#![cfg_attr(not(windows), allow(dead_code))]

#[cfg(not(all(feature = "windows-service", target_os = "windows")))]
use crate::service::hub::run_service;
#[cfg(not(all(feature = "windows-service", target_os = "windows")))]
use tokio::runtime::Runtime;

mod cli;
mod ipc;
mod killswitch;
mod ops;
mod rpc;
mod service;

#[cfg(all(feature = "windows-service", target_os = "windows"))]
pub fn main() -> windows_service::Result<()> {
    if let Some(code) = cli::dispatch(std::env::args().skip(1)) {
        std::process::exit(code);
    }
    service::windows::main()
}

#[cfg(not(all(feature = "windows-service", target_os = "windows")))]
fn main() {
    if let Some(code) = cli::dispatch(std::env::args().skip(1)) {
        std::process::exit(code);
    }
    if let Ok(rt) = Runtime::new() {
        rt.block_on(async {
            let _ = run_service().await;
        });
    }
}
