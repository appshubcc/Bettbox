use crate::ipc;

const DEFAULT_PIPE_NAME: &str = r"\\.\pipe\Bettbox.Helper";

fn pipe_name() -> String {
    std::env::var("HELPER_PIPE_NAME").unwrap_or_else(|_| DEFAULT_PIPE_NAME.to_string())
}

pub async fn run_service() -> anyhow::Result<()> {
    crate::rpc::init_auth_key();
    #[cfg(windows)]
    {
        ipc::named_pipe::run(&pipe_name()).await
    }
    #[cfg(not(windows))]
    {
        ipc::unsupported::run(&pipe_name()).await
    }
}

/// Stop the managed core and tear the Kill Switch down.
///
/// Standard mode removes the WFP objects here; strict mode keeps its
/// persistent filters so traffic stays blocked until the user disables it.
pub fn stop() -> String {
    let result = crate::ops::core::stop_core();
    crate::killswitch::shutdown();
    result
}
