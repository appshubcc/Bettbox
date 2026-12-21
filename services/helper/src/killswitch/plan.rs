//! Platform-independent description of the Kill Switch WFP filter set.
//!
//! The plan is plain data: it carries no WFP handles and no raw pointers, so the
//! policy itself (ordering, fail-closed coverage, lockdown revocation) can be
//! unit-tested on every platform. `killswitch::windows` translates each
//! [`FilterSpec`] into an `FWPM_FILTER0` inside a single WFP transaction.

use std::fmt;
use std::net::{Ipv4Addr, Ipv6Addr};

/// WFP provider that owns every Bettbox Kill Switch object.
///
/// The key is part of the on-disk/kernel contract: persistent (strict mode)
/// objects are looked up and removed by it across helper restarts and upgrades,
/// so it must never change.
pub const PROVIDER_KEY: Guid = Guid::from_u128(0xc3ac9726_1bdb_4378_9a1f_3fc1f73f9c60);

/// Dedicated Kill Switch sublayer.
pub const SUBLAYER_KEY: Guid = Guid::from_u128(0x083f0305_066f_4990_a56c_8a662efd58b2);

/// Highest sublayer weight available to user-mode policy providers.
///
/// Weights `0x8000..=0xFFFF` are reserved for the built-in sublayers (Windows
/// Defender Firewall and friends). Evaluating right below them means a built-in
/// *permit* can never punch a hole through the Kill Switch, while a built-in
/// *block* still wins over our permits.
pub const SUBLAYER_WEIGHT: u16 = 0x7FFF;

/// Filter weights inside the Kill Switch sublayer (higher is evaluated first).
///
/// The tiers are strictly ordered so the outcome never depends on the
/// unspecified ordering of equal-weight filters:
///   GUI probe > loopback proxy guard > critical permits > DNS block > LAN
///   > reauthorization teardown > catch-all.
pub const WEIGHT_PERMIT_GUI_PROXY: u64 = 1200;
pub const WEIGHT_BLOCK_LOCAL_PROXY: u64 = 1100;
pub const WEIGHT_PERMIT_CRITICAL: u64 = 1000;
pub const WEIGHT_BLOCK_DNS: u64 = 900;
pub const WEIGHT_PERMIT_LAN: u64 = 800;
pub const WEIGHT_BLOCK_REAUTH: u64 = 700;
pub const WEIGHT_BLOCK_ALL: u64 = 100;

pub const PROTOCOL_TCP: u8 = 6;
pub const PROTOCOL_UDP: u8 = 17;

/// Upper bound for the loopback proxy-port guard in lockdown.
const MAX_PROXY_PORTS: usize = 32;

/// A GUID with the same memory layout as `windows::core::GUID`.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Guid {
    pub data1: u32,
    pub data2: u16,
    pub data3: u16,
    pub data4: [u8; 8],
}

impl Guid {
    pub const fn from_u128(value: u128) -> Self {
        Self {
            data1: (value >> 96) as u32,
            data2: (value >> 80) as u16,
            data3: (value >> 64) as u16,
            data4: (value as u64).to_be_bytes(),
        }
    }

    #[cfg(test)]
    pub const fn to_u128(self) -> u128 {
        ((self.data1 as u128) << 96)
            | ((self.data2 as u128) << 80)
            | ((self.data3 as u128) << 64)
            | u64::from_be_bytes(self.data4) as u128
    }
}

impl fmt::Display for Guid {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "{:08x}-{:04x}-{:04x}-{:02x}{:02x}-{:02x}{:02x}{:02x}{:02x}{:02x}{:02x}",
            self.data1,
            self.data2,
            self.data3,
            self.data4[0],
            self.data4[1],
            self.data4[2],
            self.data4[3],
            self.data4[4],
            self.data4[5],
            self.data4[6],
            self.data4[7],
        )
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Family {
    V4,
    V6,
}

/// The four ALE authorization layers the Kill Switch governs.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Layer {
    ConnectV4,
    ConnectV6,
    RecvAcceptV4,
    RecvAcceptV6,
}

impl Layer {
    pub const ALL: [Layer; 4] = [
        Layer::ConnectV4,
        Layer::ConnectV6,
        Layer::RecvAcceptV4,
        Layer::RecvAcceptV6,
    ];

    pub const fn family(self) -> Family {
        match self {
            Layer::ConnectV4 | Layer::RecvAcceptV4 => Family::V4,
            Layer::ConnectV6 | Layer::RecvAcceptV6 => Family::V6,
        }
    }

    pub const fn is_outbound(self) -> bool {
        matches!(self, Layer::ConnectV4 | Layer::ConnectV6)
    }

    pub const fn tag(self) -> &'static str {
        match self {
            Layer::ConnectV4 => "ale-auth-connect-v4",
            Layer::ConnectV6 => "ale-auth-connect-v6",
            Layer::RecvAcceptV4 => "ale-auth-recv-accept-v4",
            Layer::RecvAcceptV6 => "ale-auth-recv-accept-v6",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Action {
    Permit,
    Block,
}

/// An IPv4 network in network byte order, as stored in `FWP_V4_ADDR_AND_MASK`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Net4 {
    pub addr: [u8; 4],
    pub prefix: u8,
}

impl Net4 {
    pub fn new(addr: Ipv4Addr, prefix: u8) -> Self {
        let prefix = prefix.min(32);
        let mask = if prefix == 0 {
            0
        } else {
            u32::MAX << (32 - prefix)
        };
        let masked = u32::from_be_bytes(addr.octets()) & mask;
        Self {
            addr: masked.to_be_bytes(),
            prefix,
        }
    }
}

/// An IPv6 network, as stored in `FWP_V6_ADDR_AND_MASK`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Net6 {
    pub addr: [u8; 16],
    pub prefix: u8,
}

impl Net6 {
    pub fn new(addr: Ipv6Addr, prefix: u8) -> Self {
        let prefix = prefix.min(128);
        let mut octets = addr.octets();
        let full_bytes = (prefix / 8) as usize;
        let remaining_bits = prefix % 8;
        for (index, byte) in octets.iter_mut().enumerate() {
            if index < full_bytes {
                continue;
            }
            if index == full_bytes && remaining_bits > 0 {
                let mask = 0xFFu8 << (8 - remaining_bits);
                *byte &= mask;
            } else {
                *byte = 0;
            }
        }
        Self {
            addr: octets,
            prefix,
        }
    }
}

/// A single filter condition (all conditions of a filter are ANDed).
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Condition {
    /// `FWPM_CONDITION_ALE_APP_ID` — the `FwpmGetAppIdFromFileName0` blob.
    AppId(Vec<u8>),
    LocalAddr4(Net4),
    RemoteAddr4(Net4),
    LocalAddr6(Net6),
    RemoteAddr6(Net6),
    LocalPort(u16),
    RemotePort(u16),
    Protocol(u8),
    /// `FWPM_CONDITION_IP_LOCAL_INTERFACE` — the interface LUID.
    InterfaceLuid(u64),
    /// Matches only ALE reauthorizations (`FWP_CONDITION_FLAG_IS_REAUTHORIZE`).
    ///
    /// WFP re-evaluates existing ALE flows when a policy change adds or removes
    /// filters at their authorization layer; a block filter matching this flag
    /// tears those flows down unless a higher-weight permit still matches the
    /// current policy.
    Reauthorize,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FilterSpec {
    pub key: Guid,
    pub name: String,
    pub layer: Layer,
    pub action: Action,
    pub weight: u64,
    pub conditions: Vec<Condition>,
}

impl FilterSpec {
    #[cfg(test)]
    pub fn permits(&self) -> bool {
        self.action == Action::Permit
    }
}

/// Everything the plan needs that can only be resolved on Windows.
pub struct PlanInput<'a> {
    /// Verified application ID of `BettboxCore.exe`.
    pub core_app_id: &'a [u8],
    /// Application ID of the GUI, used for the lockdown health probe exemption.
    pub gui_app_id: Option<&'a [u8]>,
    /// LUID of the active TUN adapter, if it currently exists.
    pub tun_luid: Option<u64>,
    pub allow_lan: bool,
    pub lockdown: bool,
    /// Local proxy listener ports (mixed/socks/http/redir/tproxy).
    pub proxy_ports: &'a [u16],
}

const FNV_OFFSET_BASIS: u128 = 0x6c62272e_07bb0142_62b82175_6295c58d;
const FNV_PRIME: u128 = 0x00000000_01000000_00000000_0000013b;

fn fnv1a128(bytes: &[u8]) -> u128 {
    let mut hash = FNV_OFFSET_BASIS;
    for byte in bytes {
        hash ^= u128::from(*byte);
        hash = hash.wrapping_mul(FNV_PRIME);
    }
    hash
}

/// Deterministic filter key for a logical filter on a layer.
///
/// Deriving the key (instead of hand-maintaining a GUID table) keeps every
/// filter replaceable by key and makes accidental duplicates impossible.
pub fn filter_key(name: &str, layer: Layer) -> Guid {
    let mut seed = Vec::with_capacity(name.len() + 40);
    seed.extend_from_slice(b"bettbox.killswitch.filter:");
    seed.extend_from_slice(name.as_bytes());
    seed.push(b'@');
    seed.extend_from_slice(layer.tag().as_bytes());
    let hash = fnv1a128(&seed);
    // Stamp the RFC 4122 version/variant bits so the keys are well-formed UUIDs.
    let version_mask = 0xF000_u128 << 76;
    let variant_mask = 0xC0_u128 << 56;
    Guid::from_u128((hash & !version_mask & !variant_mask) | (0x4_u128 << 76) | (0x80_u128 << 56))
}

/// Deduplicated, non-zero, bounded proxy port list for the lockdown guard.
pub fn sanitize_proxy_ports(ports: &[u16]) -> Vec<u16> {
    let mut result: Vec<u16> = Vec::new();
    for &port in ports {
        if port == 0 || result.contains(&port) {
            continue;
        }
        result.push(port);
        if result.len() == MAX_PROXY_PORTS {
            break;
        }
    }
    result
}

const LOOPBACK_V4: (Ipv4Addr, u8) = (Ipv4Addr::new(127, 0, 0, 0), 8);

/// Loopback conditions for a layer.
///
/// The IPv6 layers also cover IPv4-mapped loopback (`::ffff:127.0.0.0/104`):
/// dual-stack runtimes (Go, Java, Node) reach `127.0.0.1` through an
/// `AF_INET6` socket, and WFP classifies that at the V6 layer.
fn loopback_conditions(family: Family) -> (Condition, Condition) {
    match family {
        Family::V4 => (
            Condition::LocalAddr4(Net4::new(LOOPBACK_V4.0, LOOPBACK_V4.1)),
            Condition::RemoteAddr4(Net4::new(LOOPBACK_V4.0, LOOPBACK_V4.1)),
        ),
        Family::V6 => (
            Condition::LocalAddr6(Net6::new(Ipv6Addr::LOCALHOST, 128)),
            Condition::RemoteAddr6(Net6::new(Ipv6Addr::LOCALHOST, 128)),
        ),
    }
}

/// IPv4-mapped loopback conditions for the IPv6 layers.
fn mapped_loopback_conditions() -> (Condition, Condition) {
    let mapped = Net6::new(LOOPBACK_V4.0.to_ipv6_mapped(), 96 + LOOPBACK_V4.1);
    (
        Condition::LocalAddr6(mapped),
        Condition::RemoteAddr6(mapped),
    )
}

/// Private ranges plus the local broadcast/multicast groups LAN discovery
/// needs. Each range gets its own filter, so each needs a unique name (and
/// therefore a unique filter key).
const LAN_V4: [(Ipv4Addr, u8); 6] = [
    (Ipv4Addr::new(10, 0, 0, 0), 8),
    (Ipv4Addr::new(172, 16, 0, 0), 12),
    (Ipv4Addr::new(192, 168, 0, 0), 16),
    (Ipv4Addr::new(169, 254, 0, 0), 16),
    // Local multicast and limited broadcast, needed for LAN discovery.
    (Ipv4Addr::new(224, 0, 0, 0), 4),
    (Ipv4Addr::BROADCAST, 32),
];

const LAN_V6: [(Ipv6Addr, u8); 3] = [
    (Ipv6Addr::new(0xfc00, 0, 0, 0, 0, 0, 0, 0), 7),
    (Ipv6Addr::new(0xfe80, 0, 0, 0, 0, 0, 0, 0), 10),
    // Local multicast (ff00::/8), needed for LAN discovery.
    (Ipv6Addr::new(0xff00, 0, 0, 0, 0, 0, 0, 0), 8),
];

fn lan_remote(family: Family) -> Vec<(String, Condition)> {
    let mut result: Vec<(String, Condition)> = Vec::new();
    match family {
        Family::V4 => {
            for (addr, prefix) in LAN_V4 {
                result.push((
                    format!("lan-{addr}-{prefix}"),
                    Condition::RemoteAddr4(Net4::new(addr, prefix)),
                ));
            }
        }
        Family::V6 => {
            for (addr, prefix) in LAN_V6 {
                result.push((
                    format!("lan-{addr}-{prefix}"),
                    Condition::RemoteAddr6(Net6::new(addr, prefix)),
                ));
            }
            // The same private ranges again, for dual-stack sockets that reach
            // IPv4 LAN hosts through IPv4-mapped IPv6 addresses.
            for (addr, prefix) in LAN_V4 {
                result.push((
                    format!("lan-v4mapped-{addr}-{prefix}"),
                    Condition::RemoteAddr6(Net6::new(addr.to_ipv6_mapped(), 96 + prefix)),
                ));
            }
        }
    }
    result
}

struct PlanBuilder<'a> {
    input: &'a PlanInput<'a>,
    filters: Vec<FilterSpec>,
}

impl PlanBuilder<'_> {
    fn push(
        &mut self,
        layer: Layer,
        name: &str,
        action: Action,
        weight: u64,
        conditions: Vec<Condition>,
    ) {
        self.filters.push(FilterSpec {
            key: filter_key(name, layer),
            name: format!("Bettbox Kill Switch: {name} ({})", layer.tag()),
            layer,
            action,
            weight,
            conditions,
        });
    }

    fn build(mut self) -> Vec<FilterSpec> {
        for layer in Layer::ALL {
            self.build_layer(layer);
        }
        self.filters
    }

    fn build_layer(&mut self, layer: Layer) {
        let family = layer.family();
        let outbound = layer.is_outbound();

        // ---- Permits that survive lockdown --------------------------------
        // Loopback keeps Flutter <-> core <-> helper IPC alive.
        let (local, remote) = loopback_conditions(family);
        self.push(
            layer,
            "loopback",
            Action::Permit,
            WEIGHT_PERMIT_CRITICAL,
            vec![local, remote],
        );
        if family == Family::V6 {
            let (local, remote) = mapped_loopback_conditions();
            self.push(
                layer,
                "loopback-v4mapped",
                Action::Permit,
                WEIGHT_PERMIT_CRITICAL,
                vec![local, remote],
            );
        }

        // DHCP / DHCPv6 so Windows can renew leases on network changes.
        let (client_port, server_port) = match family {
            Family::V4 => (68u16, 67u16),
            Family::V6 => (546u16, 547u16),
        };
        self.push(
            layer,
            "dhcp",
            Action::Permit,
            WEIGHT_PERMIT_CRITICAL,
            vec![
                Condition::Protocol(PROTOCOL_UDP),
                Condition::LocalPort(client_port),
                Condition::RemotePort(server_port),
            ],
        );

        // The verified core binary: reaches dynamic proxy nodes/subscriptions
        // without hardcoding server addresses.
        //
        // Lockdown deliberately drops this permit: an unrestricted core AppId
        // would also let DIRECT flows leave through the physical adapter. Only
        // loopback, DHCP and the GUI health probe survive lockdown.
        if self.input.lockdown {
            self.build_lockdown_layer(layer);
        } else {
            if outbound {
                self.push(
                    layer,
                    "core",
                    Action::Permit,
                    WEIGHT_PERMIT_CRITICAL,
                    vec![Condition::AppId(self.input.core_app_id.to_vec())],
                );
            }
            self.build_armed_layer(layer);
        }

        // ---- Established-flow teardown ------------------------------------
        // Adding/removing filters is an ALE policy change, which makes WFP
        // reauthorize every existing ALE flow on its next packet with
        // `FWP_CONDITION_FLAG_IS_REAUTHORIZE`; a blocked reauthorization tears
        // the flow down. This explicit reauth-block sits above the catch-all
        // and below every permit, so an already-open non-permitted TCP/UDP
        // flow cannot keep passing packets while loopback, DHCP, TUN, core and
        // LAN permits still reauthorize. A transport-layer block is
        // deliberately avoided: ALE_APP_ID only exists at ALE layers, so a
        // global transport block would also cut the verified core's upstream
        // sockets that carry the tunnel.
        self.push(
            layer,
            "reauth-block",
            Action::Block,
            WEIGHT_BLOCK_REAUTH,
            vec![Condition::Reauthorize],
        );

        // ---- Fail-closed catch-all ----------------------------------------
        self.push(
            layer,
            "block-all",
            Action::Block,
            WEIGHT_BLOCK_ALL,
            Vec::new(),
        );
    }

    fn build_armed_layer(&mut self, layer: Layer) {
        let family = layer.family();

        // Traffic bound to the active TUN adapter (both directions: packets the
        // core injects into the adapter are inbound from the OS point of view).
        if let Some(luid) = self.input.tun_luid {
            self.push(
                layer,
                "tun-interface",
                Action::Permit,
                WEIGHT_PERMIT_CRITICAL,
                vec![Condition::InterfaceLuid(luid)],
            );
        }

        // Plaintext DNS from anything that is not the core or the tunnel.
        for (name, protocol) in [("dns-udp", PROTOCOL_UDP), ("dns-tcp", PROTOCOL_TCP)] {
            self.push(
                layer,
                name,
                Action::Block,
                WEIGHT_BLOCK_DNS,
                vec![Condition::Protocol(protocol), Condition::RemotePort(53)],
            );
        }

        if self.input.allow_lan {
            for (name, condition) in lan_remote(family) {
                self.push(
                    layer,
                    &name,
                    Action::Permit,
                    WEIGHT_PERMIT_LAN,
                    vec![condition],
                );
            }
        }
    }

    fn build_lockdown_layer(&mut self, layer: Layer) {
        if !layer.is_outbound() {
            return;
        }
        let family = layer.family();

        // WFP rejects two conditions on the same field inside one filter
        // (`FWP_E_DUPLICATE_CONDITION`), so native and IPv4-mapped loopback
        // get separate filters instead of two FWPM_CONDITION_IP_REMOTE_ADDRESS
        // conditions on a single filter.
        let mut loopback_variants: Vec<(&str, Condition)> =
            vec![("", loopback_conditions(family).1)];
        if family == Family::V6 {
            loopback_variants.push(("-v4mapped", mapped_loopback_conditions().1));
        }

        for &port in sanitize_proxy_ports(self.input.proxy_ports).iter() {
            for (suffix, remote_loopback) in &loopback_variants {
                // Nothing but the GUI health probe may reach the local proxy
                // listeners, so the core cannot fall back to DIRECT for app
                // traffic.
                self.push(
                    layer,
                    &format!("lockdown-local-proxy-{port}{suffix}"),
                    Action::Block,
                    WEIGHT_BLOCK_LOCAL_PROXY,
                    vec![remote_loopback.clone(), Condition::RemotePort(port)],
                );
                if let Some(gui_app_id) = self.input.gui_app_id {
                    self.push(
                        layer,
                        &format!("lockdown-gui-probe-{port}{suffix}"),
                        Action::Permit,
                        WEIGHT_PERMIT_GUI_PROXY,
                        vec![
                            remote_loopback.clone(),
                            Condition::RemotePort(port),
                            Condition::AppId(gui_app_id.to_vec()),
                        ],
                    );
                }
            }
        }
    }
}

#[cfg(test)]
fn critical_weight(plan: &[FilterSpec], layer: Layer) -> u64 {
    plan.iter()
        .filter(|f| {
            f.layer == layer
                && f.permits()
                && !f.name.contains(": lan-")
                && !f.name.contains("lockdown-gui-probe")
        })
        .map(|f| f.weight)
        .min()
        .expect("critical permit per layer")
}

/// Build the complete filter set for the given state.
pub fn build(input: &PlanInput<'_>) -> Vec<FilterSpec> {
    PlanBuilder {
        input,
        filters: Vec::new(),
    }
    .build()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn input<'a>(core: &'a [u8], gui: Option<&'a [u8]>, ports: &'a [u16]) -> PlanInput<'a> {
        PlanInput {
            core_app_id: core,
            gui_app_id: gui,
            tun_luid: Some(0x1234),
            allow_lan: true,
            lockdown: false,
            proxy_ports: ports,
        }
    }

    fn find<'a>(plan: &'a [FilterSpec], layer: Layer, name: &str) -> Vec<&'a FilterSpec> {
        plan.iter()
            .filter(|f| f.layer == layer && f.name.contains(&format!(": {name} (")))
            .collect()
    }

    fn count(plan: &[FilterSpec], layer: Layer, marker: &str) -> usize {
        plan.iter()
            .filter(|f| f.layer == layer && f.name.contains(marker))
            .count()
    }

    fn weight_of(plan: &[FilterSpec], layer: Layer, name: &str) -> u64 {
        let found = find(plan, layer, name);
        assert_eq!(found.len(), 1, "{name} on {layer:?}");
        found[0].weight
    }

    #[test]
    fn guid_round_trips() {
        let value = 0xc3ac9726_1bdb_4378_9a1f_3fc1f73f9c60_u128;
        let guid = Guid::from_u128(value);
        assert_eq!(guid.to_u128(), value);
        assert_eq!(guid.to_string(), "c3ac9726-1bdb-4378-9a1f-3fc1f73f9c60");
    }

    #[test]
    fn every_layer_is_fail_closed() {
        let plan = build(&input(b"core", Some(b"gui"), &[7890]));
        for layer in Layer::ALL {
            let catch_all = find(&plan, layer, "block-all");
            assert_eq!(catch_all.len(), 1, "{layer:?}");
            assert!(catch_all[0].conditions.is_empty());
            assert!(!catch_all[0].permits());
        }
    }

    #[test]
    fn reauth_blocks_tear_down_existing_flows_below_every_permit() {
        let armed = build(&input(b"core", Some(b"gui"), &[7890]));
        let lockdown = build(&PlanInput {
            core_app_id: b"core",
            gui_app_id: Some(b"gui"),
            tun_luid: Some(0x99),
            allow_lan: true,
            lockdown: true,
            proxy_ports: &[7890],
        });
        for plan in [&armed, &lockdown] {
            for layer in Layer::ALL {
                let reauth = find(plan, layer, "reauth-block");
                assert_eq!(reauth.len(), 1, "{layer:?}");
                assert!(!reauth[0].permits(), "{layer:?}");
                assert_eq!(reauth[0].conditions, vec![Condition::Reauthorize]);
                assert_eq!(reauth[0].weight, WEIGHT_BLOCK_REAUTH, "{layer:?}");

                // Permitted traffic must survive reauthorization, so every
                // permit outranks the teardown filter; the catch-all stays
                // below it.
                for filter in plan.iter().filter(|f| f.layer == layer && f.permits()) {
                    assert!(
                        filter.weight > reauth[0].weight,
                        "{} ({:?}) is shadowed during reauthorization",
                        filter.name,
                        layer
                    );
                }
                let catch_all = find(plan, layer, "block-all")[0];
                assert!(reauth[0].weight > catch_all.weight, "{layer:?}");
            }
        }
    }

    #[test]
    fn filter_keys_are_unique_and_stable() {
        let core = b"core";
        let plan = build(&input(core, Some(b"gui"), &[7890, 7891]));
        let mut keys: Vec<Guid> = plan.iter().map(|f| f.key).collect();
        let total = keys.len();
        keys.sort_by_key(|k| k.to_u128());
        keys.dedup();
        assert_eq!(keys.len(), total, "duplicate filter keys in plan");

        let again = build(&input(core, Some(b"gui"), &[7890, 7891]));
        assert_eq!(plan, again);
        // Golden values: a change here silently orphans persistent filters.
        assert_eq!(
            filter_key("block-all", Layer::ConnectV4).to_string(),
            "b44cea64-f00d-e0b5-8415-22741325d295"
        );
        assert_eq!(
            filter_key("core", Layer::ConnectV4).to_string(),
            "c0b01ec3-2087-fd8d-85df-6f756460337f"
        );
    }

    #[test]
    fn filter_tiers_are_strictly_ordered() {
        // critical permits > DNS block > LAN permits > catch-all, so the DNS
        // block also covers LAN resolvers while the tunnel and the core win.
        let armed = build(&input(b"core", Some(b"gui"), &[7890]));
        for layer in Layer::ALL {
            let critical = critical_weight(&armed, layer);
            let dns = weight_of(&armed, layer, "dns-udp");
            let lan = armed
                .iter()
                .filter(|f| f.layer == layer && f.name.contains(": lan-"))
                .map(|f| f.weight)
                .min()
                .expect("lan permits");
            let catch_all = weight_of(&armed, layer, "block-all");
            assert!(critical > dns, "{layer:?}");
            assert!(dns > lan, "{layer:?}");
            assert!(lan > catch_all, "{layer:?}");
        }

        // In lockdown the loopback proxy guard must beat the loopback permit,
        // and the GUI probe exemption must beat the guard.
        let lockdown = build(&PlanInput {
            core_app_id: b"core",
            gui_app_id: Some(b"gui"),
            tun_luid: Some(1),
            allow_lan: true,
            lockdown: true,
            proxy_ports: &[7890],
        });
        for layer in [Layer::ConnectV4, Layer::ConnectV6] {
            let probes: Vec<_> = lockdown
                .iter()
                .filter(|f| f.layer == layer && f.name.contains(": lockdown-gui-probe-"))
                .collect();
            let guards: Vec<_> = lockdown
                .iter()
                .filter(|f| f.layer == layer && f.name.contains(": lockdown-local-proxy-"))
                .collect();
            assert!(!probes.is_empty(), "{layer:?}");
            assert!(!guards.is_empty(), "{layer:?}");
            for probe in &probes {
                for guard in &guards {
                    assert!(probe.weight > guard.weight, "{layer:?}");
                }
            }
            let loopback = weight_of(&lockdown, layer, "loopback");
            assert!(guards.iter().all(|guard| guard.weight > loopback), "{layer:?}");
        }
    }

    #[test]
    fn armed_plan_covers_loopback_dhcp_core_tun_dns_and_lan() {
        let plan = build(&input(b"core-app", Some(b"gui"), &[7890]));
        for layer in Layer::ALL {
            let loopback = find(&plan, layer, "loopback");
            assert_eq!(loopback.len(), 1);
            assert!(loopback[0].permits());

            let dhcp = find(&plan, layer, "dhcp");
            assert_eq!(dhcp.len(), 1);
            assert!(dhcp[0]
                .conditions
                .contains(&Condition::Protocol(PROTOCOL_UDP)));

            assert_eq!(find(&plan, layer, "tun-interface").len(), 1);
            assert_eq!(find(&plan, layer, "dns-udp").len(), 1);
            assert_eq!(find(&plan, layer, "dns-tcp").len(), 1);
            let expected_lan = match layer.family() {
                Family::V4 => 6,
                Family::V6 => 9,
            };
            assert_eq!(count(&plan, layer, ": lan-"), expected_lan, "{layer:?}");
        }
        for layer in [Layer::ConnectV4, Layer::ConnectV6] {
            let core = find(&plan, layer, "core");
            assert_eq!(core.len(), 1);
            assert_eq!(
                core[0].conditions,
                vec![Condition::AppId(b"core-app".to_vec())]
            );
        }
        for layer in [Layer::RecvAcceptV4, Layer::RecvAcceptV6] {
            assert!(find(&plan, layer, "core").is_empty());
        }
    }

    #[test]
    fn loopback_and_dhcp_ranges_are_exact() {
        let plan = build(&input(b"core", None, &[]));
        let v4 = find(&plan, Layer::ConnectV4, "loopback")[0];
        assert_eq!(
            v4.conditions,
            vec![
                Condition::LocalAddr4(Net4::new(Ipv4Addr::new(127, 0, 0, 0), 8)),
                Condition::RemoteAddr4(Net4::new(Ipv4Addr::new(127, 0, 0, 0), 8)),
            ]
        );
        let v6 = find(&plan, Layer::ConnectV6, "loopback")[0];
        assert_eq!(
            v6.conditions,
            vec![
                Condition::LocalAddr6(Net6::new(Ipv6Addr::LOCALHOST, 128)),
                Condition::RemoteAddr6(Net6::new(Ipv6Addr::LOCALHOST, 128)),
            ]
        );
        // Dual-stack sockets reach 127.0.0.1 as ::ffff:127.0.0.1 on the V6 layers.
        let mapped = find(&plan, Layer::ConnectV6, "loopback-v4mapped")[0];
        let expected = Net6::new(Ipv4Addr::new(127, 0, 0, 0).to_ipv6_mapped(), 104);
        assert_eq!(
            mapped.conditions,
            vec![
                Condition::LocalAddr6(expected),
                Condition::RemoteAddr6(expected),
            ]
        );
        assert_eq!(
            expected.addr[..12],
            [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xff, 0xff]
        );
        assert_eq!(expected.addr[12..], [127, 0, 0, 0]);
        assert!(find(&plan, Layer::ConnectV4, "loopback-v4mapped").is_empty());
        assert_eq!(
            find(&plan, Layer::ConnectV4, "dhcp")[0].conditions,
            vec![
                Condition::Protocol(PROTOCOL_UDP),
                Condition::LocalPort(68),
                Condition::RemotePort(67),
            ]
        );
        assert_eq!(
            find(&plan, Layer::ConnectV6, "dhcp")[0].conditions,
            vec![
                Condition::Protocol(PROTOCOL_UDP),
                Condition::LocalPort(546),
                Condition::RemotePort(547),
            ]
        );
    }

    #[test]
    fn lan_can_be_disabled_and_tun_may_be_absent() {
        let mut input = input(b"core", None, &[]);
        input.allow_lan = false;
        input.tun_luid = None;
        let plan = build(&input);
        for layer in Layer::ALL {
            assert_eq!(count(&plan, layer, ": lan-"), 0);
            assert!(find(&plan, layer, "tun-interface").is_empty());
            assert_eq!(find(&plan, layer, "block-all").len(), 1);
        }
    }

    #[test]
    fn lockdown_revokes_tun_lan_and_dns_exceptions() {
        let plan = build(&PlanInput {
            core_app_id: b"core",
            gui_app_id: Some(b"gui"),
            tun_luid: Some(0x99),
            allow_lan: true,
            lockdown: true,
            proxy_ports: &[7890],
        });
        for layer in Layer::ALL {
            assert!(find(&plan, layer, "tun-interface").is_empty(), "{layer:?}");
            assert_eq!(count(&plan, layer, ": lan-"), 0, "{layer:?}");
            assert!(find(&plan, layer, "dns-udp").is_empty(), "{layer:?}");
            assert_eq!(find(&plan, layer, "loopback").len(), 1);
            assert_eq!(find(&plan, layer, "dhcp").len(), 1);
            assert_eq!(find(&plan, layer, "block-all").len(), 1);
        }
        // The core's unrestricted permit is revoked so it cannot carry DIRECT
        // traffic out the physical adapter while locked down. The GUI probe
        // filters below stay exempted so health checks can still reach the
        // local proxy listeners.
        for layer in Layer::ALL {
            assert!(
                plan.iter().all(|f| f.layer != layer
                    || !f.conditions.contains(&Condition::AppId(b"core".to_vec()))),
                "core AppId permit survived lockdown on {layer:?}"
            );
        }

        for layer in [Layer::ConnectV4, Layer::ConnectV6] {
            let variants = if layer == Layer::ConnectV6 { 2 } else { 1 };
            let guards: Vec<_> = plan
                .iter()
                .filter(|f| f.layer == layer && f.name.contains(": lockdown-local-proxy-"))
                .collect();
            assert_eq!(guards.len(), variants, "{layer:?}");
            let probes: Vec<_> = plan
                .iter()
                .filter(|f| f.layer == layer && f.name.contains(": lockdown-gui-probe-"))
                .collect();
            assert_eq!(probes.len(), variants, "{layer:?}");

            let loopback_weight = find(&plan, layer, "loopback")[0].weight;
            for guard in &guards {
                assert!(!guard.permits());
                assert_eq!(guard.conditions.len(), 2, "{layer:?}");
                assert!(guard.conditions.contains(&Condition::RemotePort(7890)));
                assert!(guard.weight > loopback_weight, "{layer:?}");
            }
            for probe in &probes {
                assert!(probe.permits());
                assert_eq!(probe.conditions.len(), 3, "{layer:?}");
                assert!(probe.conditions.contains(&Condition::RemotePort(7890)));
                assert_eq!(
                    probe.conditions.last(),
                    Some(&Condition::AppId(b"gui".to_vec()))
                );
                assert!(probe.weight > guards[0].weight, "{layer:?}");
            }

            // Native and IPv4-mapped loopback are guarded by separate filters
            // (one condition per field per filter).
            if layer == Layer::ConnectV6 {
                let native = Condition::RemoteAddr6(Net6::new(Ipv6Addr::LOCALHOST, 128));
                let mapped = Condition::RemoteAddr6(Net6::new(
                    Ipv4Addr::new(127, 0, 0, 0).to_ipv6_mapped(),
                    104,
                ));
                assert!(guards.iter().any(|g| g.conditions.contains(&native)));
                assert!(guards.iter().any(|g| g.conditions.contains(&mapped)));
            }
        }
        for layer in [Layer::RecvAcceptV4, Layer::RecvAcceptV6] {
            assert!(plan
                .iter()
                .all(|f| f.layer != layer || !f.name.contains("lockdown-")));
        }
    }

    #[test]
    fn lockdown_removes_the_core_permit_but_keeps_the_gui_probe() {
        let plan = build(&PlanInput {
            core_app_id: b"core-app",
            gui_app_id: Some(b"gui-app"),
            tun_luid: Some(0x99),
            allow_lan: true,
            lockdown: true,
            proxy_ports: &[7890],
        });
        for layer in Layer::ALL {
            let core_permits = plan
                .iter()
                .filter(|f| {
                    f.layer == layer
                        && f.permits()
                        && f.conditions
                            .contains(&Condition::AppId(b"core-app".to_vec()))
                })
                .count();
            assert_eq!(
                core_permits, 0,
                "core AppId permit survived lockdown on {layer:?}"
            );

            // The GUI probe exemption is what lets the watchdog reach the
            // local proxy listener; it must stay on the outbound layers.
            let gui_permits = plan
                .iter()
                .filter(|f| {
                    f.layer == layer
                        && f.permits()
                        && f.name.contains(": lockdown-gui-probe-")
                        && f.conditions
                            .contains(&Condition::AppId(b"gui-app".to_vec()))
                })
                .count();
            let expected_gui = match layer {
                Layer::ConnectV4 => 1,
                Layer::ConnectV6 => 2,
                Layer::RecvAcceptV4 | Layer::RecvAcceptV6 => 0,
            };
            assert_eq!(gui_permits, expected_gui, "{layer:?}");

            // Loopback IPC and DHCP still survive lockdown.
            assert_eq!(find(&plan, layer, "loopback").len(), 1, "{layer:?}");
            assert_eq!(find(&plan, layer, "dhcp").len(), 1, "{layer:?}");
        }
    }

    #[test]
    fn lockdown_with_multiple_ports_has_unique_filter_keys() {
        let plan = build(&PlanInput {
            core_app_id: b"core",
            gui_app_id: Some(b"gui"),
            tun_luid: Some(1),
            allow_lan: false,
            lockdown: true,
            proxy_ports: &[7890, 7891, 7890, 0],
        });
        let mut keys: Vec<Guid> = plan.iter().map(|f| f.key).collect();
        let total = keys.len();
        keys.sort_by_key(|k| k.to_u128());
        keys.dedup();
        assert_eq!(keys.len(), total, "duplicate filter keys in lockdown plan");

        let mut names: Vec<&str> = plan.iter().map(|f| f.name.as_str()).collect();
        names.sort_unstable();
        names.dedup();
        assert_eq!(names.len(), total, "duplicate filter names in lockdown plan");

        for layer in [Layer::ConnectV4, Layer::ConnectV6] {
            let variants = if layer == Layer::ConnectV6 { 2 } else { 1 };
            for port in [7890u16, 7891] {
                let guards = plan
                    .iter()
                    .filter(|f| {
                        f.layer == layer
                            && f.name.contains(": lockdown-local-proxy-")
                            && f.conditions.contains(&Condition::RemotePort(port))
                    })
                    .count();
                let probes = plan
                    .iter()
                    .filter(|f| {
                        f.layer == layer
                            && f.name.contains(": lockdown-gui-probe-")
                            && f.conditions.contains(&Condition::RemotePort(port))
                    })
                    .count();
                assert_eq!(guards, variants, "{layer:?} port {port}");
                assert_eq!(probes, variants, "{layer:?} port {port}");
            }
        }
    }

    #[test]
    fn no_filter_repeats_a_condition_field() {
        fn field_tag(condition: &Condition) -> u8 {
            match condition {
                Condition::AppId(_) => 0,
                Condition::LocalAddr4(_) | Condition::LocalAddr6(_) => 1,
                Condition::RemoteAddr4(_) | Condition::RemoteAddr6(_) => 2,
                Condition::LocalPort(_) => 3,
                Condition::RemotePort(_) => 4,
                Condition::Protocol(_) => 5,
                Condition::InterfaceLuid(_) => 6,
                Condition::Reauthorize => 7,
            }
        }

        let armed = build(&input(b"core", Some(b"gui"), &[7890, 7891]));
        let lockdown = build(&PlanInput {
            core_app_id: b"core",
            gui_app_id: Some(b"gui"),
            tun_luid: Some(1),
            allow_lan: true,
            lockdown: true,
            proxy_ports: &[7890, 7891],
        });
        for plan in [&armed, &lockdown] {
            for filter in plan {
                let mut tags: Vec<u8> =
                    filter.conditions.iter().map(field_tag).collect();
                let total = tags.len();
                tags.sort_unstable();
                tags.dedup();
                assert_eq!(
                    tags.len(),
                    total,
                    "filter {} repeats a condition field",
                    filter.name
                );
            }
        }
    }

    #[test]
    fn lockdown_without_gui_or_ports_keeps_the_guard_closed() {
        let plan = build(&PlanInput {
            core_app_id: b"core",
            gui_app_id: None,
            tun_luid: None,
            allow_lan: false,
            lockdown: true,
            proxy_ports: &[],
        });
        for layer in Layer::ALL {
            assert!(find(&plan, layer, "lockdown-local-proxy").is_empty());
            assert!(find(&plan, layer, "lockdown-gui-probe").is_empty());
            assert!(plan
                .iter()
                .all(|f| f.layer != layer || !f.name.contains("lockdown-")));
            assert_eq!(find(&plan, layer, "block-all").len(), 1);
        }
    }

    #[test]
    fn networks_are_masked_to_their_prefix() {
        assert_eq!(
            Net4::new(Ipv4Addr::new(127, 1, 2, 3), 8).addr,
            [127, 0, 0, 0]
        );
        assert_eq!(Net4::new(Ipv4Addr::new(10, 1, 2, 3), 0).addr, [0, 0, 0, 0]);
        assert_eq!(
            Net4::new(Ipv4Addr::new(172, 31, 255, 255), 12).addr,
            [172, 16, 0, 0]
        );
        assert_eq!(Net4::new(Ipv4Addr::BROADCAST, 40).prefix, 32);

        let link_local = Net6::new(Ipv6Addr::new(0xfe80, 1, 2, 3, 4, 5, 6, 7), 10);
        assert_eq!(link_local.addr[0], 0xfe);
        assert_eq!(link_local.addr[1], 0x80);
        assert!(link_local.addr[2..].iter().all(|b| *b == 0));
        let ula = Net6::new(Ipv6Addr::new(0xfd00, 0, 0, 0, 0, 0, 0, 1), 7);
        assert_eq!(ula.addr[0], 0xfc);
        let host = Net6::new(Ipv6Addr::LOCALHOST, 128);
        assert_eq!(host.addr[15], 1);
    }

    #[test]
    fn proxy_ports_are_sanitized() {
        assert_eq!(
            sanitize_proxy_ports(&[7890, 0, 7890, 7891, 1080]),
            vec![7890, 7891, 1080]
        );
        let many: Vec<u16> = (1..=100).collect();
        assert_eq!(sanitize_proxy_ports(&many).len(), MAX_PROXY_PORTS);
    }
}
