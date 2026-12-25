# 下游分支清理记录（2026-12）

整理目标：清理本 fork 的下游分支内容，只保留订阅分享二维码分支 `feat/profile-share-qr`（`1d77f61d`）。删除范围仅限本地与 fork/ustc 远端分支，未改动上游代码，未 push 新分支。

## 保留

- 本地 / 唯一保留分支：`feat/profile-share-qr`（`1d77f61d`，feat(profiles): add QR code share dialog for subscription URLs）

## 已删除的本地分支

| 分支 | 提交 |
| --- | --- |
| `main` | `5ddc7f0f` |
| `backup/pre-rebase-20261212` | `4fb58e4d` |
| `chore/flutter-3.50.3-linux` | `bc93e0b5` |
| `ci/linux-arm64-nopatch` | `f90707b6` |
| `ci/linux-arm64-test` | `d4744712` |
| `feat/external-control-cli` | `354dd1eb` |

## 已删除的 fork 远端分支

| 分支 | 提交 |
| --- | --- |
| `dev` | `7d55c7c9` |
| `test` | `bd8dc274` |
| `main` | `554d0856` |
| `chore/flutter-3.50.1-linux` | `4fb58e4d` |
| `ci/linux-arm64-nopatch` | `f90707b6` |
| `ci/linux-arm64-test` | `d4744712` |
| `feat/external-control-cli` | `354dd1eb` |
| `feat/external-control-set` | `1bec076a` |
| `feat/external-controller-port` | `5c4b3895` |
| `fix/linux-arm64-cjk-font-fallback` | `1d5bcad5` |
| `integration/upstream-prs` | `2794896c` |
| `pr/external-control-cli` | `0cf6a884` |

## 已删除的 ustc 远端分支

| 分支 | 提交 |
| --- | --- |
| `chore/flutter-3.50.3-linux` | `bc93e0b5` |
| `feat/external-control-cli` | `c7b73569` |
| `feat/external-control-cli-rebased` | `2c30446f` |
| `feat/external-control-set` | `1b6b404f` |
| `feat/external-control-set-rebased` | `e817d73d` |
| `feat/external-controller-port` | `5c4b3895` |
| `integration/upstream-prs` | `2794896c` |
| `main` | `554d0856` |
| `pr-209` | `038e7b80` |
| `pr-313` | `d30a2fc0` |
| `pr-342` | `145a774e` |
| `pr-398` | `6637e6c1` |
| `pr-479` | `c269eb71` |
| `pr-565` | `3c04a1bd` |
| `pr-575` | `23e7483f` |
| `pr-576` | `9d68ff2c` |
| `pr-589` | `edfc51bc` |
| `pr-603` | `db8a3952` |
| `pr/external-control-cli` | `0cf6a884` |

## 主题与处理原因

### 1. arm64 / CJK 字体适配

- 分支：`fix/linux-arm64-cjk-font-fallback`（`1d5bcad5`）、`ci/linux-arm64-nopatch`（`f90707b6`）、`ci/linux-arm64-test`（`d4744712`）。
- 内容：为 arm64 Linux 构建补 `PlatformSystemCjk` 显式字体注册（`lib/utils/platform_font.dart`）与 arm64 CI。
- 不再保留：根因是旧版官方 Flutter linux-arm64 引擎未链接 `libfontconfig`（上游 flutter#90951），属上游引擎行为问题；较新的 Flutter SDK 已链接 `libfontconfig.so.1`，该 workaround 不应长期由 fork 维护。调查过程与验证结果归档于 `docs/archive/2026-12-arm64-cjk/`（`PLAN.md`、`REPORT.md`、`verify-home.png`）。

### 2. Flutter 版本适配

- 分支：`chore/flutter-3.50.1-linux`（`4fb58e4d`）、`chore/flutter-3.50.3-linux`（`bc93e0b5`）、`backup/pre-rebase-20261212`（`4fb58e4d`）。
- 内容：为固定 Flutter SDK 版本做的 Linux 构建适配与 rebase 前备份。
- 不再保留：版本适配依赖 Flutter 上游，随上游升级即失效，不属于本 fork 的目标能力；保留分支以 `origin/main` 为基线。

### 3. ExternalControl CLI

- 分支：`feat/external-control-cli`（本地 `354dd1eb` / fork `354dd1eb` / ustc `c7b73569`）、`feat/external-control-cli-rebased`（`2c30446f`）、`pr/external-control-cli`（`0cf6a884`）、`feat/external-control-set`（fork `1bec076a` / ustc `1b6b404f`）、`feat/external-control-set-rebased`（`e817d73d`）、`feat/external-controller-port`（`5c4b3895`）。
- 内容：新增 `lib/common/control_cli.dart` CLI 入口及 `readme/CONTROL_CLI.md` 文档的外部控制能力。
- 上游核查结论（已实测 `origin/main` = `7f43a629`）：上游**没有**加入我们的 ExternalControl CLI 能力；`origin/main` 只有 `lib/common/external_control.dart` 的 `exit`/`restart`/`show` 控制，`lib/common/control_cli.dart` 与 `readme/CONTROL_CLI.md` 均不存在。因此该能力无上游对应，且不在本 fork 保留范围，分支已全部删除。

### 4. 上游 PR 集成

- 分支：`integration/upstream-prs`（`2794896c`），以及 ustc 远端的 `pr-209`、`pr-313`、`pr-342`、`pr-398`、`pr-479`、`pr-565`、`pr-575`、`pr-576`、`pr-589`、`pr-603`。
- 内容：批量拉取/集成上游 PR 的试验分支。
- 不再保留：单点 PR 集成分支与上游演进强耦合，维护成本高且与本次保留的二维码分享功能无关；后续如需上游修复，直接从 `origin/main` 跟进。

### 5. 其它

- fork 远端 `dev`（`7d55c7c9`）、`test`（`bd8dc274`）及三处 `main` 旧指针（本地 `5ddc7f0f`、fork `554d0856`、ustc `554d0856`）：均为 fork 早期下游分支/旧基线，统一清理。

## 关联文档

- 文档索引：`docs/README.md`
- arm64 CJK 归档：`docs/archive/2026-12-arm64-cjk/`
