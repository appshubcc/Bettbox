# Private test harnesses (Linux / Android code paths)

These files are not part of the build. Each `*_test.go` mirrors the package
directory it belongs to; copy it into that directory, run, then delete it.

| Harness | Package | What it covers |
| --- | --- | --- |
| `core/Clash.Meta/common/net/packet/patch_harness_linux_test.go` | `common/net/packet` | K28 batch send/receive integrity, fallback state (`TestHarnessK28Fault`, driven by `scripts/k28fault.sh` under strace fault injection), concurrent sessions + fd leak, benchmarks |
| `core/Clash.Meta/tunnel/patch_udp_batch_stress_test.go` | `tunnel` | packetSender churn: every packet dropped exactly once, no goroutine leak |
| `core/Clash.Meta/adapter/outbound/patch_netns_harness_test.go` | `adapter/outbound` | SS / SS2022 / SOCKS5 / Trojan / UoT UDP batch paths end to end across netns (`scripts/e2e-*.sh`) |
| `core/Clash.Meta/common/net/patch_relay_netns_harness_test.go` | `common/net` | K18 relay across netns: splice and adaptive paths, half-close, RST, zero window (`scripts/relay-run.sh`) |
| `core/toolbox/netns_harness_test.go` | `core/toolbox` | traceroute over a 3-hop router chain, ICMP ping with `ping_group_range` allowed / denied (`scripts/trace-topo.sh`) |
| `core/platform/procfs_harness_test.go` | `core/platform` | `QuerySocketUidFromProcFs` for UDP / TCP sockets owned by another uid, lookups racing socket close, `PurgeNativeMemory` |
| `tools/udpimpair` | standalone | user-space UDP relay that drops, duplicates, delays and reorders (the test kernel has no `sch_netem`) |

Scripts assume root, `iproute2`, `nftables`, `strace`, `ethtool`, `qemu-user-static`,
test binaries under `/home/user/bin` and the repository at `/home/claude/bettbox`.

Examples:

```
scripts/k28bin.sh 386 with_gvisor /home/user/bin/pkt-386.test
scripts/k28fault.sh /home/user/bin/pkt-386.test udp4 mixed

scripts/e2e-topo.sh && scripts/e2e-build.sh
scripts/e2e-matrix.sh /home/user/bin/outbound-e2e.test std
scripts/relay-run.sh /home/user/bin/relay-std.test splice
scripts/relay-run.sh /home/user/bin/relay-std.test plain RELAY_PLAIN=1

scripts/trace-topo.sh
ip netns exec h env TRACE_TARGET=10.3.0.2 TRACE_EXPECT=10.1.0.2,10.2.0.2,10.3.0.2 ./toolbox.test -test.run TestHarnessTraceroute
```

Minimal reproductions:

- `core/platform/procfs_harness_test.go` `TestHarnessProcfsUID`: fails on the
  parent of commit "Match wildcard UDP sockets in procfs" (UDP socket bound to
  `0.0.0.0` returns uid -1).
- `core/Clash.Meta/tunnel/patch_udp_batch_stress_test.go` run together with
  `TestPacketSenderSendBatchGroupingAndAccounting` under `-race`, `GOMAXPROCS=8`,
  `-count=5`: reproduced `bytes=600 uploaded=460` before commit
  "Wait for batch drain in test".

Script arguments:

| Script | Arguments |
| --- | --- |
| `baseline.sh` | `<race 0/1> <bettbox / upstream / host>`; runs lite and standard, each with and without `cmfa` |
| `k28bin.sh` | `<goarch> <tags> <output>` |
| `k28fault.sh` | `<test binary> <udp4> <train / mixed> [prefix]` |
| `e2e-topo.sh` | none; builds `cli(10.10.0.1) - mid(10.10.0.2, 10.20.0.1) - srv(10.20.0.2)` |
| `e2e-run.sh` | `<test binary> <label> [extra env]` |
| `relay-run.sh` | `<test binary> <label> [RELAY_PLAIN=1]` |
| `trace-topo.sh` | none; builds `h(10.1.0.1) - r1 - r2 - d(10.3.0.2)` |
