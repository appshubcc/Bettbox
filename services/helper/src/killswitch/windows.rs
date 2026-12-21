//! Windows Filtering Platform backend of the Kill Switch.
//!
//! All WFP work happens on one engine session guarded by a process-wide mutex,
//! and every mutation runs inside an explicit transaction, so the filter set
//! seen by the kernel is always either the previous policy or the complete new
//! one — never a mixture.
//!
//! Raw-pointer invariants kept throughout this module:
//! * every pointer handed to WFP (display names, condition values, weights)
//!   points into storage owned by the calling frame and outlives the call;
//! * every buffer allocated by WFP (`FwpmGetAppIdFromFileName0`, `FwpmFilterEnum0`)
//!   is released with `FwpmFreeMemory0` before returning;
//! * every handle (engine, enumerator) is closed on every path, including
//!   early returns, via RAII guards.

use std::ffi::c_void;
use std::ptr;

use anyhow::{anyhow, bail, Context, Result};
use once_cell::sync::Lazy;
use std::sync::Mutex;

use windows::core::{PCWSTR, PWSTR};
use windows::Win32::Foundation::HANDLE;
use windows::Win32::NetworkManagement::IpHelper::{
    ConvertInterfaceNameToLuidW, GetAdaptersAddresses, GAA_FLAG_SKIP_ANYCAST,
    GAA_FLAG_SKIP_DNS_SERVER, GAA_FLAG_SKIP_MULTICAST, GAA_FLAG_SKIP_UNICAST,
    GET_ADAPTERS_ADDRESSES_FLAGS, IP_ADAPTER_ADDRESSES_LH,
};
use windows::Win32::NetworkManagement::Ndis::NET_LUID_LH;
use windows::Win32::NetworkManagement::WindowsFilteringPlatform::{
    FwpmEngineClose0, FwpmEngineOpen0, FwpmFilterAdd0, FwpmFilterCreateEnumHandle0,
    FwpmFilterDeleteByKey0, FwpmFilterDestroyEnumHandle0, FwpmFilterEnum0, FwpmFreeMemory0,
    FwpmGetAppIdFromFileName0, FwpmProviderAdd0, FwpmProviderDeleteByKey0, FwpmSubLayerAdd0,
    FwpmSubLayerDeleteByKey0, FwpmTransactionAbort0, FwpmTransactionBegin0,
    FwpmTransactionCommit0, FWPM_ACTION0, FWPM_ACTION0_0, FWPM_DISPLAY_DATA0, FWPM_FILTER0,
    FWPM_FILTER_CONDITION0, FWPM_FILTER_FLAG_NONE, FWPM_FILTER_FLAG_PERSISTENT,
    FWPM_LAYER_ALE_AUTH_CONNECT_V4, FWPM_LAYER_ALE_AUTH_CONNECT_V6,
    FWPM_LAYER_ALE_AUTH_RECV_ACCEPT_V4, FWPM_LAYER_ALE_AUTH_RECV_ACCEPT_V6, FWPM_PROVIDER0,
    FWPM_PROVIDER_FLAG_PERSISTENT, FWPM_SESSION0, FWPM_SESSION_FLAG_DYNAMIC, FWPM_SUBLAYER0,
    FWPM_SUBLAYER_FLAG_PERSISTENT, FWP_ACTION_BLOCK, FWP_ACTION_PERMIT, FWP_BYTE_BLOB,
    FWP_BYTE_BLOB_TYPE, FWP_CONDITION_VALUE0, FWP_CONDITION_VALUE0_0, FWP_DATA_TYPE,
    FWP_MATCH_EQUAL, FWP_MATCH_FLAGS_ALL_SET, FWP_MATCH_TYPE, FWP_UINT16, FWP_UINT32, FWP_UINT64,
    FWP_UINT8, FWP_V4_ADDR_AND_MASK, FWP_V4_ADDR_MASK, FWP_V6_ADDR_AND_MASK, FWP_V6_ADDR_MASK,
    FWP_VALUE0, FWP_VALUE0_0,
};
use windows::Win32::Networking::WinSock::AF_UNSPEC;
use windows::Win32::Security::PSECURITY_DESCRIPTOR;

use super::plan::{self, Action, Condition, FilterSpec, Guid, Layer};
use super::{AppliedConfig, TunInterface};

type WGuid = windows::core::GUID;

/// Null security descriptor: the default DACL of the calling process applies.
const NULL_SECURITY_DESCRIPTOR: PSECURITY_DESCRIPTOR = PSECURITY_DESCRIPTOR(ptr::null_mut());

const GUI_FILE_NAME: &str = "Bettbox.exe";

/// `RPC_C_AUTHN_DEFAULT`.
const RPC_C_AUTHN_DEFAULT: u32 = 0xFFFF_FFFF;
/// How long a transaction waits for the BFE transaction lock before failing.
const TXN_WAIT_TIMEOUT_MS: u32 = 10_000;
const ENUM_BATCH: u32 = 64;
const MAX_ENUM_ROUNDS: usize = 4096;
const ADAPTER_BUFFER_SIZE: u32 = 32 * 1024;
const MAX_ADAPTER_BUFFER_SIZE: u32 = 4 * 1024 * 1024;
const ERROR_BUFFER_OVERFLOW: u32 = 234;

const ERROR_ACCESS_DENIED: u32 = 5;
const ERROR_INVALID_PARAMETER: u32 = 87;
const ERROR_SERVICE_DISABLED: u32 = 1058;

const FWP_E_FILTER_NOT_FOUND: u32 = 0x8032_0003;
const FWP_E_PROVIDER_NOT_FOUND: u32 = 0x8032_0005;
const FWP_E_SUBLAYER_NOT_FOUND: u32 = 0x8032_0007;
const FWP_E_IN_USE: u32 = 0x8032_000A;
const FWP_E_DYNAMIC_SESSION_IN_PROGRESS: u32 = 0x8032_000B;
const FWP_E_WRONG_SESSION: u32 = 0x8032_000C;

fn describe(code: u32) -> &'static str {
    match code {
        0 => "ERROR_SUCCESS",
        ERROR_ACCESS_DENIED => "access denied (run the helper as administrator)",
        ERROR_INVALID_PARAMETER => "invalid parameter",
        ERROR_SERVICE_DISABLED => "the Base Filtering Engine service is disabled",
        0x8032_0001 => "FWP_E_CALLOUT_NOT_FOUND",
        0x8032_0002 => "FWP_E_CONDITION_NOT_FOUND",
        0x8032_0003 => "FWP_E_FILTER_NOT_FOUND",
        0x8032_0004 => "FWP_E_LAYER_NOT_FOUND",
        0x8032_0005 => "FWP_E_PROVIDER_NOT_FOUND",
        0x8032_0006 => "FWP_E_PROVIDER_CONTEXT_NOT_FOUND",
        0x8032_0007 => "FWP_E_SUBLAYER_NOT_FOUND",
        0x8032_0008 => "FWP_E_NOT_FOUND",
        0x8032_0009 => "FWP_E_ALREADY_EXISTS",
        0x8032_000A => "FWP_E_IN_USE",
        0x8032_000B => "FWP_E_DYNAMIC_SESSION_IN_PROGRESS",
        0x8032_000C => "FWP_E_WRONG_SESSION",
        0x8032_000D => "FWP_E_NO_TXN_IN_PROGRESS",
        0x8032_000E => "FWP_E_TXN_IN_PROGRESS",
        0x8032_000F => "FWP_E_TXN_ABORTED",
        0x8032_0010 => "FWP_E_SESSION_ABORTED",
        0x8032_0011 => "FWP_E_INCOMPATIBLE_TXN",
        0x8032_0012 => "FWP_E_TIMEOUT",
        0x8032_0013 => "FWP_E_NET_EVENTS_DISABLED",
        0x8032_0014 => "FWP_E_INCOMPATIBLE_LAYER",
        0x8032_0015 => "FWP_E_KM_CLIENTS_ONLY",
        0x8032_0016 => "FWP_E_LIFETIME_MISMATCH",
        0x8032_0017 => "FWP_E_BUILTIN_OBJECT",
        0x8032_0018 => "FWP_E_TOO_MANY_CALLOUTS",
        0x8032_0019 => "FWP_E_NOTIFICATION_DROPPED",
        0x8032_001A => "FWP_E_TRAFFIC_MISMATCH",
        0x8032_001B => "FWP_E_INCOMPATIBLE_SA_STATE",
        0x8032_001C => "FWP_E_NULL_POINTER",
        0x8032_001D => "FWP_E_INVALID_ENUMERATOR",
        0x8032_001E => "FWP_E_INVALID_FLAGS",
        0x8032_001F => "FWP_E_INVALID_NET_MASK",
        0x8032_0020 => "FWP_E_INVALID_RANGE",
        0x8032_0021 => "FWP_E_INVALID_INTERVAL",
        0x8032_0022 => "FWP_E_ZERO_LENGTH_ARRAY",
        0x8032_0023 => "FWP_E_NULL_DISPLAY_NAME",
        0x8032_0024 => "FWP_E_INVALID_ACTION_TYPE",
        0x8032_0025 => "FWP_E_INVALID_WEIGHT",
        0x8032_0026 => "FWP_E_MATCH_TYPE_MISMATCH",
        0x8032_0027 => "FWP_E_TYPE_MISMATCH",
        0x8032_0028 => "FWP_E_OUT_OF_BOUNDS",
        0x8032_0029 => "FWP_E_RESERVED",
        0x8032_002A => "FWP_E_DUPLICATE_CONDITION",
        0x8032_002B => "FWP_E_DUPLICATE_KEYMOD",
        0x8032_002C => "FWP_E_ACTION_INCOMPATIBLE_WITH_LAYER",
        0x8032_002D => "FWP_E_ACTION_INCOMPATIBLE_WITH_SUBLAYER",
        0x8032_002E => "FWP_E_CONTEXT_INCOMPATIBLE_WITH_LAYER",
        0x8032_002F => "FWP_E_CONTEXT_INCOMPATIBLE_WITH_CALLOUT",
        0x8032_0030 => "FWP_E_INCOMPATIBLE_AUTH_METHOD",
        0x8032_0031 => "FWP_E_INCOMPATIBLE_DH_GROUP",
        0x8032_0032 => "FWP_E_EM_NOT_SUPPORTED",
        0x8032_0033 => "FWP_E_NEVER_MATCH",
        0x8032_0034 => "FWP_E_PROVIDER_CONTEXT_MISMATCH",
        0x8032_0035 => "FWP_E_INVALID_PARAMETER",
        0x8032_0036 => "FWP_E_TOO_MANY_SUBLAYERS",
        0x8032_0037 => "FWP_E_CALLOUT_NOTIFICATION_FAILED",
        0x8032_0038 => "FWP_E_INVALID_AUTH_TRANSFORM",
        0x8032_0039 => "FWP_E_INVALID_CIPHER_TRANSFORM",
        0x8007_053A => "ERROR_INVALID_SECURITY_DESCR (HRESULT)",
        1338 => "ERROR_INVALID_SECURITY_DESCR",
        1722 => "RPC_S_SERVER_UNAVAILABLE",
        1726 => "RPC_S_CALL_FAILED",
        _ => "unknown error",
    }
}

fn check(status: u32, operation: &str) -> Result<()> {
    if status == 0 {
        Ok(())
    } else {
        Err(anyhow!(
            "{operation} failed: {} (0x{status:08X})",
            describe(status)
        ))
    }
}

fn wide(value: &str) -> Vec<u16> {
    value.encode_utf16().chain(std::iter::once(0)).collect()
}

fn to_wguid(guid: Guid) -> WGuid {
    WGuid {
        data1: guid.data1,
        data2: guid.data2,
        data3: guid.data3,
        data4: guid.data4,
    }
}

fn layer_guid(layer: Layer) -> WGuid {
    match layer {
        Layer::ConnectV4 => FWPM_LAYER_ALE_AUTH_CONNECT_V4,
        Layer::ConnectV6 => FWPM_LAYER_ALE_AUTH_CONNECT_V6,
        Layer::RecvAcceptV4 => FWPM_LAYER_ALE_AUTH_RECV_ACCEPT_V4,
        Layer::RecvAcceptV6 => FWPM_LAYER_ALE_AUTH_RECV_ACCEPT_V6,
    }
}

pub(super) fn is_supported() -> bool {
    true
}

/// An open WFP engine session.
///
/// Standard mode opens the session with `FWPM_SESSION_FLAG_DYNAMIC`, so the
/// kernel purges every object the moment the handle closes — including when
/// the helper crashes or is killed. Strict mode opens a regular session and
/// registers persistent objects that outlive the process.
struct Session {
    handle: HANDLE,
    strict: bool,
}

impl Session {
    fn open(strict: bool) -> Result<Self> {
        let mut name = wide("Bettbox Kill Switch");
        let session = FWPM_SESSION0 {
            displayData: FWPM_DISPLAY_DATA0 {
                name: PWSTR(name.as_mut_ptr()),
                description: PWSTR::null(),
            },
            flags: if strict { 0 } else { FWPM_SESSION_FLAG_DYNAMIC },
            txnWaitTimeoutInMSec: TXN_WAIT_TIMEOUT_MS,
            ..Default::default()
        };

        let mut handle = HANDLE(0);
        let status = unsafe {
            FwpmEngineOpen0(
                PCWSTR::null(),
                RPC_C_AUTHN_DEFAULT,
                None,
                Some(&session),
                &mut handle,
            )
        };
        check(status, "FwpmEngineOpen0")?;
        if handle.0 == 0 {
            bail!("FwpmEngineOpen0 returned a null engine handle");
        }
        Ok(Self { handle, strict })
    }
}

impl Drop for Session {
    fn drop(&mut self) {
        unsafe {
            let _ = FwpmEngineClose0(self.handle);
        }
    }
}

static SESSION: Lazy<Mutex<Option<Session>>> = Lazy::new(|| Mutex::new(None));

fn lock_session() -> std::sync::MutexGuard<'static, Option<Session>> {
    SESSION.lock().unwrap_or_else(|e| e.into_inner())
}

/// Explicit WFP transaction; rolls back on any early return.
struct Transaction {
    engine: HANDLE,
    finished: bool,
}

impl Transaction {
    fn begin(engine: HANDLE) -> Result<Self> {
        check(
            unsafe { FwpmTransactionBegin0(engine, 0) },
            "FwpmTransactionBegin0",
        )?;
        Ok(Self {
            engine,
            finished: false,
        })
    }

    fn commit(mut self) -> Result<()> {
        let status = unsafe { FwpmTransactionCommit0(self.engine) };
        check(status, "FwpmTransactionCommit0")?;
        self.finished = true;
        Ok(())
    }
}

impl Drop for Transaction {
    fn drop(&mut self) {
        if !self.finished {
            unsafe {
                let _ = FwpmTransactionAbort0(self.engine);
            }
        }
    }
}

/// Enumerator handle that is always destroyed.
struct FilterEnumerator {
    engine: HANDLE,
    handle: HANDLE,
}

impl Drop for FilterEnumerator {
    fn drop(&mut self) {
        unsafe {
            let _ = FwpmFilterDestroyEnumHandle0(self.engine, self.handle);
        }
    }
}

/// Keys of every filter installed in the Kill Switch sublayer.
///
/// The enumeration is deliberately unfiltered: a template with a null
/// `layerKey` is rejected with `FWP_E_LAYER_NOT_FOUND`, and a provider-scoped
/// template cannot be used before `apply` has created the provider. The
/// sublayer GUID is private to Bettbox, so matching it client-side is exact.
fn list_filter_keys(engine: HANDLE) -> Result<Vec<Guid>> {
    let mut enum_handle = HANDLE(0);
    check(
        unsafe { FwpmFilterCreateEnumHandle0(engine, None, &mut enum_handle) },
        "FwpmFilterCreateEnumHandle0",
    )?;
    let enumerator = FilterEnumerator {
        engine,
        handle: enum_handle,
    };

    let sublayer = to_wguid(plan::SUBLAYER_KEY);
    let mut keys = Vec::new();
    for _ in 0..MAX_ENUM_ROUNDS {
        let mut entries: *mut *mut FWPM_FILTER0 = ptr::null_mut();
        let mut returned: u32 = 0;
        let status = unsafe {
            FwpmFilterEnum0(
                engine,
                enumerator.handle,
                ENUM_BATCH,
                &mut entries,
                &mut returned,
            )
        };
        if status != 0 {
            // Defensive: never leak an output buffer even on an error path.
            if !entries.is_null() {
                let mut block = entries as *mut c_void;
                unsafe { FwpmFreeMemory0(&mut block) };
            }
            check(status, "FwpmFilterEnum0")?;
        }

        let count = returned as usize;
        if count > 0 && !entries.is_null() {
            for index in 0..count {
                let filter = unsafe { *entries.add(index) };
                if filter.is_null() {
                    continue;
                }
                let filter = unsafe { &*filter };
                if filter.subLayerKey == sublayer {
                    keys.push(Guid {
                        data1: filter.filterKey.data1,
                        data2: filter.filterKey.data2,
                        data3: filter.filterKey.data3,
                        data4: filter.filterKey.data4,
                    });
                }
            }
        }

        // The array and every filter it points to come from one allocation.
        // Free it even if the round produced no entries but still returned a buffer.
        if !entries.is_null() {
            let mut block = entries as *mut c_void;
            unsafe { FwpmFreeMemory0(&mut block) };
        }

        if count == 0 || entries.is_null() {
            break;
        }
    }
    Ok(keys)
}

/// Result of deleting every Bettbox WFP object.
#[derive(Default)]
struct PurgeReport {
    removed: u32,
    warnings: Vec<String>,
}

/// Delete every Bettbox filter, then the sublayer and the provider.
///
/// In `strict` mode (used by `apply`) any deletion failure other than
/// "not found" is an error, because the caller is about to recreate objects
/// with the same keys. In `tolerant` mode (used by reset/disable) objects that
/// belong to another live session are reported as warnings and skipped.
fn purge(engine: HANDLE, tolerant: bool) -> Result<PurgeReport> {
    let mut report = PurgeReport::default();
    let foreign_status = |status: u32| {
        matches!(
            status,
            FWP_E_IN_USE | FWP_E_WRONG_SESSION | FWP_E_DYNAMIC_SESSION_IN_PROGRESS
        )
    };

    for key in list_filter_keys(engine)? {
        let key = to_wguid(key);
        let status = unsafe { FwpmFilterDeleteByKey0(engine, &key) };
        if status == 0 {
            report.removed += 1;
        } else if status == FWP_E_FILTER_NOT_FOUND {
            // Already gone; enumeration is a snapshot.
        } else if tolerant && foreign_status(status) {
            report.warnings.push(format!(
                "FwpmFilterDeleteByKey0: {} (0x{status:08X})",
                describe(status)
            ));
        } else {
            check(status, "FwpmFilterDeleteByKey0")?;
        }
    }

    let sublayer = to_wguid(plan::SUBLAYER_KEY);
    let status = unsafe { FwpmSubLayerDeleteByKey0(engine, &sublayer) };
    if status != 0 && status != FWP_E_SUBLAYER_NOT_FOUND {
        if tolerant && foreign_status(status) {
            report.warnings.push(format!(
                "FwpmSubLayerDeleteByKey0: {} (0x{status:08X})",
                describe(status)
            ));
        } else {
            check(status, "FwpmSubLayerDeleteByKey0")?;
        }
    }

    let provider = to_wguid(plan::PROVIDER_KEY);
    let status = unsafe { FwpmProviderDeleteByKey0(engine, &provider) };
    if status != 0 && status != FWP_E_PROVIDER_NOT_FOUND {
        if tolerant && foreign_status(status) {
            report.warnings.push(format!(
                "FwpmProviderDeleteByKey0: {} (0x{status:08X})",
                describe(status)
            ));
        } else {
            check(status, "FwpmProviderDeleteByKey0")?;
        }
    }

    Ok(report)
}

fn purge_in_transaction(engine: HANDLE, tolerant: bool) -> Result<PurgeReport> {
    let transaction = Transaction::begin(engine)?;
    let report = purge(engine, tolerant)?;
    transaction.commit()?;
    Ok(report)
}

fn add_provider(engine: HANDLE, persistent: bool) -> Result<()> {
    let mut name = wide("Bettbox Kill Switch");
    let mut description = wide("Fail-closed traffic guard for the Bettbox VPN tunnel");
    let provider = FWPM_PROVIDER0 {
        providerKey: to_wguid(plan::PROVIDER_KEY),
        displayData: FWPM_DISPLAY_DATA0 {
            name: PWSTR(name.as_mut_ptr()),
            description: PWSTR(description.as_mut_ptr()),
        },
        flags: if persistent {
            FWPM_PROVIDER_FLAG_PERSISTENT
        } else {
            0
        },
        providerData: FWP_BYTE_BLOB::default(),
        serviceName: PWSTR::null(),
    };
    check(
        unsafe { FwpmProviderAdd0(engine, &provider, NULL_SECURITY_DESCRIPTOR) },
        "FwpmProviderAdd0",
    )
}

fn add_sublayer(engine: HANDLE, persistent: bool) -> Result<()> {
    let mut name = wide("Bettbox Kill Switch");
    let mut description = wide("Blocks all traffic that does not go through the Bettbox tunnel");
    let mut provider_key = to_wguid(plan::PROVIDER_KEY);
    let sublayer = FWPM_SUBLAYER0 {
        subLayerKey: to_wguid(plan::SUBLAYER_KEY),
        displayData: FWPM_DISPLAY_DATA0 {
            name: PWSTR(name.as_mut_ptr()),
            description: PWSTR(description.as_mut_ptr()),
        },
        flags: if persistent {
            FWPM_SUBLAYER_FLAG_PERSISTENT
        } else {
            0
        },
        providerKey: &mut provider_key,
        providerData: FWP_BYTE_BLOB::default(),
        weight: plan::SUBLAYER_WEIGHT,
    };
    check(
        unsafe { FwpmSubLayerAdd0(engine, &sublayer, NULL_SECURITY_DESCRIPTOR) },
        "FwpmSubLayerAdd0",
    )
}

/// Heap storage the raw condition values point at.
///
/// The boxes keep their addresses stable while the owning vectors grow, and
/// they stay alive until `FwpmFilterAdd0` has copied every value. The fields
/// are never read back — they exist purely to own the memory.
#[allow(dead_code)]
struct ConditionStorage {
    v4: Vec<Box<FWP_V4_ADDR_AND_MASK>>,
    v6: Vec<Box<FWP_V6_ADDR_AND_MASK>>,
    u64s: Vec<Box<u64>>,
    blobs: Vec<Box<FWP_BYTE_BLOB>>,
    blob_data: Vec<Box<[u8]>>,
}

impl ConditionStorage {
    fn new() -> Self {
        Self {
            v4: Vec::new(),
            v6: Vec::new(),
            u64s: Vec::new(),
            blobs: Vec::new(),
            blob_data: Vec::new(),
        }
    }

    #[cfg(test)]
    fn len(&self) -> usize {
        self.v4.len() + self.v6.len() + self.u64s.len() + self.blobs.len()
    }
}

fn condition_match_type(condition: &Condition) -> FWP_MATCH_TYPE {
    match condition {
        Condition::Reauthorize => FWP_MATCH_FLAGS_ALL_SET,
        _ => FWP_MATCH_EQUAL,
    }
}

fn condition_value(
    condition: &Condition,
    storage: &mut ConditionStorage,
) -> (WGuid, FWP_DATA_TYPE, FWP_CONDITION_VALUE0_0) {
    use windows::Win32::NetworkManagement::WindowsFilteringPlatform::{
        FWPM_CONDITION_ALE_APP_ID, FWPM_CONDITION_FLAGS, FWPM_CONDITION_IP_LOCAL_ADDRESS,
        FWPM_CONDITION_IP_LOCAL_INTERFACE, FWPM_CONDITION_IP_LOCAL_PORT,
        FWPM_CONDITION_IP_PROTOCOL, FWPM_CONDITION_IP_REMOTE_ADDRESS,
        FWPM_CONDITION_IP_REMOTE_PORT, FWP_CONDITION_FLAG_IS_REAUTHORIZE,
    };

    match condition {
        Condition::AppId(data) => {
            let mut bytes: Box<[u8]> = data.clone().into_boxed_slice();
            let mut blob = Box::new(FWP_BYTE_BLOB {
                size: bytes.len() as u32,
                data: bytes.as_mut_ptr(),
            });
            let blob_ptr: *mut FWP_BYTE_BLOB = blob.as_mut();
            storage.blobs.push(blob);
            storage.blob_data.push(bytes);
            (
                FWPM_CONDITION_ALE_APP_ID,
                FWP_BYTE_BLOB_TYPE,
                FWP_CONDITION_VALUE0_0 { byteBlob: blob_ptr },
            )
        }
        Condition::LocalAddr4(net) => {
            let mut value = Box::new(FWP_V4_ADDR_AND_MASK {
                addr: u32::from_be_bytes(net.addr),
                mask: u32::from_be_bytes(mask4(net.prefix)),
            });
            let value_ptr: *mut FWP_V4_ADDR_AND_MASK = value.as_mut();
            storage.v4.push(value);
            (
                FWPM_CONDITION_IP_LOCAL_ADDRESS,
                FWP_V4_ADDR_MASK,
                FWP_CONDITION_VALUE0_0 {
                    v4AddrMask: value_ptr,
                },
            )
        }
        Condition::RemoteAddr4(net) => {
            let mut value = Box::new(FWP_V4_ADDR_AND_MASK {
                addr: u32::from_be_bytes(net.addr),
                mask: u32::from_be_bytes(mask4(net.prefix)),
            });
            let value_ptr: *mut FWP_V4_ADDR_AND_MASK = value.as_mut();
            storage.v4.push(value);
            (
                FWPM_CONDITION_IP_REMOTE_ADDRESS,
                FWP_V4_ADDR_MASK,
                FWP_CONDITION_VALUE0_0 {
                    v4AddrMask: value_ptr,
                },
            )
        }
        Condition::LocalAddr6(net) => {
            let mut value = Box::new(FWP_V6_ADDR_AND_MASK {
                addr: net.addr,
                prefixLength: net.prefix,
            });
            let value_ptr: *mut FWP_V6_ADDR_AND_MASK = value.as_mut();
            storage.v6.push(value);
            (
                FWPM_CONDITION_IP_LOCAL_ADDRESS,
                FWP_V6_ADDR_MASK,
                FWP_CONDITION_VALUE0_0 {
                    v6AddrMask: value_ptr,
                },
            )
        }
        Condition::RemoteAddr6(net) => {
            let mut value = Box::new(FWP_V6_ADDR_AND_MASK {
                addr: net.addr,
                prefixLength: net.prefix,
            });
            let value_ptr: *mut FWP_V6_ADDR_AND_MASK = value.as_mut();
            storage.v6.push(value);
            (
                FWPM_CONDITION_IP_REMOTE_ADDRESS,
                FWP_V6_ADDR_MASK,
                FWP_CONDITION_VALUE0_0 {
                    v6AddrMask: value_ptr,
                },
            )
        }
        Condition::LocalPort(port) => (
            FWPM_CONDITION_IP_LOCAL_PORT,
            FWP_UINT16,
            FWP_CONDITION_VALUE0_0 { uint16: *port },
        ),
        Condition::RemotePort(port) => (
            FWPM_CONDITION_IP_REMOTE_PORT,
            FWP_UINT16,
            FWP_CONDITION_VALUE0_0 { uint16: *port },
        ),
        Condition::Protocol(protocol) => (
            FWPM_CONDITION_IP_PROTOCOL,
            FWP_UINT8,
            FWP_CONDITION_VALUE0_0 { uint8: *protocol },
        ),
        Condition::InterfaceLuid(luid) => {
            let mut value = Box::new(*luid);
            let value_ptr: *mut u64 = value.as_mut();
            storage.u64s.push(value);
            (
                FWPM_CONDITION_IP_LOCAL_INTERFACE,
                FWP_UINT64,
                FWP_CONDITION_VALUE0_0 { uint64: value_ptr },
            )
        }
        Condition::Reauthorize => (
            FWPM_CONDITION_FLAGS,
            FWP_UINT32,
            FWP_CONDITION_VALUE0_0 {
                uint32: FWP_CONDITION_FLAG_IS_REAUTHORIZE,
            },
        ),
    }
}

fn mask4(prefix: u8) -> [u8; 4] {
    let prefix = prefix.min(32);
    let mask = if prefix == 0 {
        0
    } else {
        u32::MAX << (32 - prefix)
    };
    mask.to_be_bytes()
}

fn add_filter(engine: HANDLE, spec: &FilterSpec, persistent: bool) -> Result<()> {
    let mut storage = ConditionStorage::new();
    let mut conditions: Vec<FWPM_FILTER_CONDITION0> = Vec::with_capacity(spec.conditions.len());
    for condition in &spec.conditions {
        let (field, data_type, value) = condition_value(condition, &mut storage);
        conditions.push(FWPM_FILTER_CONDITION0 {
            fieldKey: field,
            matchType: condition_match_type(condition),
            conditionValue: FWP_CONDITION_VALUE0 {
                r#type: data_type,
                Anonymous: value,
            },
        });
    }

    let mut name = wide(&spec.name);
    let mut provider_key = to_wguid(plan::PROVIDER_KEY);
    let mut weight = spec.weight;
    let filter = FWPM_FILTER0 {
        filterKey: to_wguid(spec.key),
        displayData: FWPM_DISPLAY_DATA0 {
            name: PWSTR(name.as_mut_ptr()),
            description: PWSTR::null(),
        },
        flags: if persistent {
            FWPM_FILTER_FLAG_PERSISTENT
        } else {
            FWPM_FILTER_FLAG_NONE
        },
        providerKey: &mut provider_key,
        layerKey: layer_guid(spec.layer),
        subLayerKey: to_wguid(plan::SUBLAYER_KEY),
        weight: FWP_VALUE0 {
            r#type: FWP_UINT64,
            Anonymous: FWP_VALUE0_0 {
                uint64: &mut weight,
            },
        },
        numFilterConditions: conditions.len() as u32,
        filterCondition: if conditions.is_empty() {
            ptr::null_mut()
        } else {
            conditions.as_mut_ptr()
        },
        action: FWPM_ACTION0 {
            r#type: match spec.action {
                Action::Permit => FWP_ACTION_PERMIT,
                Action::Block => FWP_ACTION_BLOCK,
            },
            Anonymous: FWPM_ACTION0_0 {
                filterType: WGuid::zeroed(),
            },
        },
        ..Default::default()
    };

    let status = unsafe { FwpmFilterAdd0(engine, &filter, NULL_SECURITY_DESCRIPTOR, None) };
    check(status, &format!("FwpmFilterAdd0({})", spec.name))?;
    Ok(())
}

fn log_warnings(warnings: &[String]) {
    for warning in warnings {
        crate::ops::logs::log_message(format!("Kill Switch: {warning}"));
    }
}

/// Delete all Bettbox objects through a throwaway non-dynamic session.
///
/// Used when no session is open (CLI reset, status queries) and to clear
/// persistent leftovers from an earlier strict run before a dynamic session
/// is used.
fn purge_with_cleanup_session(tolerant: bool) -> Result<PurgeReport> {
    let cleanup = Session::open(true)?;
    purge_in_transaction(cleanup.handle, tolerant)
}

/// Replace the installed policy with `plan` in a single transaction.
///
/// Session objects must be deleted through the session that owns them:
/// dynamic sessions cannot delete persistent/static objects
/// (`FWP_E_DYNAMIC_SESSION_IN_PROGRESS`), and an object created by a
/// different dynamic session cannot be deleted (`FWP_E_WRONG_SESSION`).
/// Therefore a mode switch purges the old session before closing it, and a
/// fresh standard session first clears persistent leftovers through a
/// temporary non-dynamic session.
pub(super) fn apply(config: &AppliedConfig, plan: &[FilterSpec]) -> Result<u32> {
    let persistent = config.strict_mode;
    let mut guard = lock_session();

    let switching = guard
        .as_ref()
        .map(|session| session.strict != persistent)
        .unwrap_or(false);
    if switching {
        let old_engine = match guard.as_ref() {
            Some(session) => session.handle,
            None => return Err(anyhow!("Kill Switch session disappeared during mode switch")),
        };
        let report = purge_in_transaction(old_engine, false)
            .context("failed to remove the previous Kill Switch session")?;
        log_warnings(&report.warnings);
        // Close the old session only after its objects have been deleted.
        *guard = None;
    }

    if guard.is_none() && !persistent {
        // Standard mode uses a dynamic session, which cannot delete
        // persistent objects left behind by a previous strict run (service
        // crash or restart). Clear them first with a non-dynamic session.
        let report = purge_with_cleanup_session(false)
            .context("failed to remove persistent Kill Switch leftovers")?;
        log_warnings(&report.warnings);
    }

    if guard.is_none() {
        *guard = Some(Session::open(persistent)?);
    }
    let engine = guard
        .as_ref()
        .map(|session| session.handle)
        .ok_or_else(|| anyhow!("Kill Switch session is not open"))?;

    let transaction = Transaction::begin(engine)?;
    let report = purge(engine, false)?;
    log_warnings(&report.warnings);
    add_provider(engine, persistent)?;
    add_sublayer(engine, persistent)?;
    for spec in plan {
        add_filter(engine, spec, persistent)?;
    }
    transaction.commit()?;
    Ok(plan.len() as u32)
}

/// Remove every Bettbox WFP object and close the active session.
pub(super) fn remove_all() -> Result<u32> {
    let current = {
        let mut guard = lock_session();
        guard.take()
    };

    let had_current = current.is_some();
    let mut current_was_dynamic = false;
    let mut removed = 0u32;
    let mut warnings = Vec::new();

    if let Some(session) = current {
        current_was_dynamic = !session.strict;
        let engine = session.handle;
        let result = purge_in_transaction(engine, true);
        // Closing the session also purges any remaining dynamic objects it owns.
        drop(session);
        let report = result?;
        removed += report.removed;
        warnings.extend(report.warnings);
    }

    // No session was open (CLI reset, or strict shutdown leftovers), or a
    // dynamic session was closed (its own objects are purged by the kernel,
    // but persistent/static leftovers from a strict run, if any, must be
    // removed through a non-dynamic session).
    if !had_current || current_was_dynamic {
        let report = purge_with_cleanup_session(true)?;
        removed += report.removed;
        warnings.extend(report.warnings);
    }

    log_warnings(&warnings);
    Ok(removed)
}

/// Number of Kill Switch filters currently installed in the kernel.
pub(super) fn count_filters() -> Result<u32> {
    let guard = lock_session();
    if let Some(session) = guard.as_ref() {
        return Ok(list_filter_keys(session.handle)?.len() as u32);
    }
    let session = Session::open(true)?;
    Ok(list_filter_keys(session.handle)?.len() as u32)
}

pub(super) fn close_session() {
    let mut guard = lock_session();
    *guard = None;
}

pub(super) fn verify_core_binary(path: &str) -> Result<()> {
    crate::ops::core::verify_core_binary(path).map_err(|error| anyhow!(error))
}

pub(super) fn verify_gui_binary(path: &str) -> Result<()> {
    crate::ops::core::validate_absolute_path(path).map_err(|error| anyhow!(error))?;

    let file = std::path::Path::new(path);
    let name = file
        .file_name()
        .and_then(|name| name.to_str())
        .unwrap_or_default();
    if !name.eq_ignore_ascii_case(GUI_FILE_NAME) {
        bail!("GUI binary must be named {GUI_FILE_NAME}");
    }
    if !file.is_file() {
        bail!("GUI binary does not exist: {path}");
    }
    if !crate::ops::core::is_dev_mode() {
        let helper = std::env::current_exe().context("failed to locate the helper binary")?;
        let same_dir = match (file.parent(), helper.parent()) {
            (Some(gui_dir), Some(helper_dir)) => gui_dir
                .as_os_str()
                .eq_ignore_ascii_case(helper_dir.as_os_str()),
            _ => false,
        };
        if !same_dir {
            bail!("GUI binary must be located next to the helper service");
        }
    }
    Ok(())
}

/// Application ID blob for an executable, as the filter engine sees it.
pub(super) fn resolve_app_id(path: &str) -> Result<Vec<u8>> {
    let path = wide(path);
    let mut blob: *mut FWP_BYTE_BLOB = ptr::null_mut();
    let status = unsafe { FwpmGetAppIdFromFileName0(PCWSTR(path.as_ptr()), &mut blob) };
    if status != 0 {
        if !blob.is_null() {
            let mut block = blob as *mut c_void;
            unsafe { FwpmFreeMemory0(&mut block) };
        }
        check(status, "FwpmGetAppIdFromFileName0")?;
    }
    if blob.is_null() {
        bail!("FwpmGetAppIdFromFileName0 returned a null application ID");
    }

    let data = unsafe {
        let blob_ref = &*blob;
        if blob_ref.size == 0 || blob_ref.data.is_null() {
            Vec::new()
        } else {
            std::slice::from_raw_parts(blob_ref.data, blob_ref.size as usize).to_vec()
        }
    };

    let mut block = blob as *mut c_void;
    unsafe { FwpmFreeMemory0(&mut block) };

    if data.is_empty() {
        bail!("FwpmGetAppIdFromFileName0 returned an empty application ID");
    }
    Ok(data)
}

fn adapter_luid(name: &str) -> Option<u64> {
    let flags = GET_ADAPTERS_ADDRESSES_FLAGS(
        GAA_FLAG_SKIP_UNICAST.0
            | GAA_FLAG_SKIP_ANYCAST.0
            | GAA_FLAG_SKIP_MULTICAST.0
            | GAA_FLAG_SKIP_DNS_SERVER.0,
    );
    let family = u32::from(AF_UNSPEC.0);

    // u64 storage guarantees the alignment `IP_ADAPTER_ADDRESSES_LH` needs.
    let mut buffer: Vec<u64> = vec![0; (ADAPTER_BUFFER_SIZE as usize) / 8 + 1];
    let status = loop {
        let mut size = (buffer.len() * 8) as u32;
        let status = unsafe {
            GetAdaptersAddresses(
                family,
                flags,
                None,
                Some(buffer.as_mut_ptr() as *mut IP_ADAPTER_ADDRESSES_LH),
                &mut size,
            )
        };
        if status != ERROR_BUFFER_OVERFLOW {
            break status;
        }
        // Too many adapters for the initial guess: grow once to the exact size.
        let words = (size as usize) / 8 + 1;
        if words <= buffer.len() || words > MAX_ADAPTER_BUFFER_SIZE as usize / 8 {
            return None;
        }
        buffer.resize(words, 0);
    };
    if status != 0 {
        return None;
    }

    let mut adapter = buffer.as_mut_ptr() as *mut IP_ADAPTER_ADDRESSES_LH;
    while !adapter.is_null() {
        let current = unsafe { &*adapter };
        let friendly = unsafe { current.FriendlyName.display().to_string() };
        let description = unsafe { current.Description.display().to_string() };
        let adapter_name = unsafe { current.AdapterName.display().to_string() };
        if friendly.eq_ignore_ascii_case(name)
            || description.eq_ignore_ascii_case(name)
            || adapter_name.eq_ignore_ascii_case(name)
        {
            return Some(unsafe { current.Luid.Value });
        }
        adapter = current.Next;
    }
    None
}

/// Resolve the TUN adapter reference to an interface LUID.
///
/// `Ok(None)` means "the adapter does not exist right now" (the core has not
/// created it yet, or it was torn down): the caller keeps the guard closed for
/// tunnel traffic until `update_tun` succeeds.
pub(super) fn resolve_tun_luid(tun: &TunInterface) -> Result<Option<u64>> {
    match tun {
        TunInterface::Luid(luid) => Ok(Some(*luid)),
        TunInterface::Name(name) => {
            let name = name.trim();
            if name.is_empty() {
                return Ok(None);
            }
            let wide_name = wide(name);
            let mut luid = NET_LUID_LH::default();
            let converted =
                unsafe { ConvertInterfaceNameToLuidW(PCWSTR(wide_name.as_ptr()), &mut luid) };
            if converted.is_ok() {
                let value = unsafe { luid.Value };
                if value != 0 {
                    return Ok(Some(value));
                }
            }
            // The alias lookup can fail for adapters whose friendly name is not
            // registered yet; fall back to a full adapter enumeration.
            Ok(adapter_luid(name))
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::killswitch::plan::{Net4, Net6};
    use std::net::{Ipv4Addr, Ipv6Addr};
    use windows::Win32::NetworkManagement::WindowsFilteringPlatform::{
        FWPM_CONDITION_ALE_APP_ID, FWPM_CONDITION_FLAGS, FWPM_CONDITION_IP_LOCAL_ADDRESS,
        FWPM_CONDITION_IP_LOCAL_INTERFACE, FWPM_CONDITION_IP_LOCAL_PORT,
        FWPM_CONDITION_IP_PROTOCOL, FWPM_CONDITION_IP_REMOTE_ADDRESS,
        FWPM_CONDITION_IP_REMOTE_PORT, FWP_CONDITION_FLAG_IS_REAUTHORIZE,
    };

    #[test]
    fn ipv4_masks_are_network_order_bytes() {
        // Intermediate byte array fed to `u32::from_be_bytes` (host-order UINT32).
        assert_eq!(mask4(8), [255, 0, 0, 0]);
        assert_eq!(mask4(12), [255, 240, 0, 0]);
        assert_eq!(mask4(32), [255, 255, 255, 255]);
        assert_eq!(mask4(0), [0, 0, 0, 0]);
        assert_eq!(mask4(200), [255, 255, 255, 255]);
        assert_eq!(u32::from_be_bytes(mask4(8)), 0xFF00_0000);
        assert_eq!(u32::from_be_bytes(mask4(12)), 0xFFF0_0000);
    }

    #[test]
    fn ipv4_addresses_and_masks_are_host_order_u32s() {
        // FWP_V4_ADDR_AND_MASK is documented as host-order UINT32 values.
        let mut storage = ConditionStorage::new();
        let (field, data_type, value) = condition_value(
            &Condition::LocalAddr4(Net4::new(Ipv4Addr::new(127, 1, 2, 3), 8)),
            &mut storage,
        );
        assert_eq!(field, FWPM_CONDITION_IP_LOCAL_ADDRESS);
        assert_eq!(data_type, FWP_V4_ADDR_MASK);
        let v4 = unsafe { &*value.v4AddrMask };
        assert_eq!(v4.addr, 0x7F00_0000);
        assert_eq!(v4.mask, 0xFF00_0000);

        let (field, data_type, value) = condition_value(
            &Condition::RemoteAddr4(Net4::new(Ipv4Addr::new(192, 168, 1, 2), 16)),
            &mut storage,
        );
        assert_eq!(field, FWPM_CONDITION_IP_REMOTE_ADDRESS);
        assert_eq!(data_type, FWP_V4_ADDR_MASK);
        let v4 = unsafe { &*value.v4AddrMask };
        assert_eq!(v4.addr, 0xC0A8_0000);
        assert_eq!(v4.mask, 0xFFFF_0000);
    }

    #[test]
    fn condition_values_use_the_expected_data_types() {
        let mut storage = ConditionStorage::new();

        let app_id = b"\\device\\harddiskvolume1\\core.exe".to_vec();
        let (field, data_type, value) =
            condition_value(&Condition::AppId(app_id.clone()), &mut storage);
        assert_eq!(field, FWPM_CONDITION_ALE_APP_ID);
        assert_eq!(data_type, FWP_BYTE_BLOB_TYPE);
        let blob = unsafe { &*value.byteBlob };
        assert_eq!(blob.size as usize, app_id.len());
        let bytes = unsafe { std::slice::from_raw_parts(blob.data, blob.size as usize) };
        assert_eq!(bytes, app_id.as_slice());
        assert_eq!(storage.len(), 1);

        let (field, data_type, value) = condition_value(
            &Condition::RemoteAddr6(Net6::new(Ipv6Addr::LOCALHOST, 128)),
            &mut storage,
        );
        assert_eq!(field, FWPM_CONDITION_IP_REMOTE_ADDRESS);
        assert_eq!(data_type, FWP_V6_ADDR_MASK);
        let v6 = unsafe { &*value.v6AddrMask };
        assert_eq!(v6.addr, Ipv6Addr::LOCALHOST.octets());
        assert_eq!(v6.prefixLength, 128);
        assert_eq!(storage.len(), 2);

        let (field, data_type, value) =
            condition_value(&Condition::RemotePort(53), &mut storage);
        assert_eq!(field, FWPM_CONDITION_IP_REMOTE_PORT);
        assert_eq!(data_type, FWP_UINT16);
        assert_eq!(unsafe { value.uint16 }, 53);
        assert_eq!(storage.len(), 2, "inline values need no heap storage");

        let (field, data_type, value) =
            condition_value(&Condition::LocalPort(7890), &mut storage);
        assert_eq!(field, FWPM_CONDITION_IP_LOCAL_PORT);
        assert_eq!(data_type, FWP_UINT16);
        assert_eq!(unsafe { value.uint16 }, 7890);
        assert_eq!(storage.len(), 2);

        let (field, data_type, value) =
            condition_value(&Condition::Protocol(17), &mut storage);
        assert_eq!(field, FWPM_CONDITION_IP_PROTOCOL);
        assert_eq!(data_type, FWP_UINT8);
        assert_eq!(unsafe { value.uint8 }, 17);
        assert_eq!(storage.len(), 2);

        let (field, data_type, value) =
            condition_value(&Condition::InterfaceLuid(0xABCD), &mut storage);
        assert_eq!(field, FWPM_CONDITION_IP_LOCAL_INTERFACE);
        assert_eq!(data_type, FWP_UINT64);
        assert_eq!(unsafe { *value.uint64 }, 0xABCD);
        assert_eq!(storage.len(), 3);

        // Pointer-carrying conditions keep their storage alive in `storage`:
        // AppId blob, IPv6 addr/mask and interface LUID.
        assert_eq!(storage.len(), 3);

        let (field, data_type, value) =
            condition_value(&Condition::Reauthorize, &mut storage);
        assert_eq!(field, FWPM_CONDITION_FLAGS);
        assert_eq!(data_type, FWP_UINT32);
        assert_eq!(unsafe { value.uint32 }, FWP_CONDITION_FLAG_IS_REAUTHORIZE);
        assert_eq!(storage.len(), 3, "inline flags need no heap storage");
    }

    #[test]
    fn match_type_is_equality_except_reauthorization_flags() {
        assert_eq!(FWP_MATCH_EQUAL, FWP_MATCH_TYPE(0));
        assert_eq!(
            condition_match_type(&Condition::RemotePort(53)),
            FWP_MATCH_EQUAL
        );
        assert_eq!(
            condition_match_type(&Condition::Reauthorize),
            FWP_MATCH_FLAGS_ALL_SET
        );
    }

    #[test]
    fn describe_covers_every_wfp_error_code() {
        for code in 0x8032_0001..=0x8032_0039 {
            let text = describe(code);
            assert_ne!(text, "unknown error", "0x{code:08X}");
            assert!(text.starts_with("FWP_E_"), "0x{code:08X}: {text}");
        }
        assert_eq!(describe(0x8032_001F), "FWP_E_INVALID_NET_MASK");
        assert_eq!(describe(0x8032_002A), "FWP_E_DUPLICATE_CONDITION");
        assert_eq!(describe(0), "ERROR_SUCCESS");
        assert!(describe(ERROR_ACCESS_DENIED).contains("access denied"));
        assert_eq!(describe(ERROR_SERVICE_DISABLED).contains("disabled"), true);
    }
}
