use crate::ipc;
use once_cell::sync::Lazy;
use tokio::sync::Notify;

const DEFAULT_PIPE_NAME: &str = r"\\.\pipe\Bettbox.Helper";

static SHUTDOWN: Lazy<Notify> = Lazy::new(Notify::new);

fn pipe_name() -> String {
    std::env::var("HELPER_PIPE_NAME").unwrap_or_else(|_| DEFAULT_PIPE_NAME.to_string())
}

pub fn request_shutdown() {
    SHUTDOWN.notify_one();
}

pub async fn run_service() -> anyhow::Result<()> {
    crate::rpc::init_auth_key();
    crate::ops::memory::schedule_trim();
    let pipe_name = pipe_name();
    let result = tokio::select! {
        result = ipc::named_pipe::run(&pipe_name) => result,
        _ = SHUTDOWN.notified() => Ok(()),
    };
    crate::ops::core::stop_core();
    result
}
