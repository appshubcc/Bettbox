# 文档索引

本目录只保留两类文档：

- `DOWNSTREAM_CLEANUP.md`：2026-12 下游分支清理记录（保留的分支、已删除的本地/远端分支、上游核查结论）。
- `archive/2026-12-arm64-cjk/`：已删除下游分支的历史归档，原文保留、不再维护。

## 归档：`archive/2026-12-arm64-cjk/`

来自以下已删除的下游分支（见 `DOWNSTREAM_CLEANUP.md`）：

- `fix/linux-arm64-cjk-font-fallback`（1d5bcad5）
- `ci/linux-arm64-nopatch`（f90707b6）、`ci/linux-arm64-test`（d4744712）
- `feat/external-control-cli`（354dd1eb）及其 fork/ustc 侧等价分支

归档文件：

| 文件 | 说明 |
| --- | --- |
| `PLAN.md` | arm64 Linux 中文字体调查与构建计划（2026-12-12 / 2026-12-18 派单） |
| `REPORT.md` | arm64 无中文根因与 CJK 补丁 1.20.4 构建、安装、验证报告 |
| `verify-home.png` | 真机渲染验证截图（1280x800，中文显示正常） |

### 为何不再维护

- 字体/arm64 适配依赖 Flutter 上游引擎行为：官方 linux-arm64 引擎（旧版）未链接 `libfontconfig`，导致系统 CJK 字体回退失效；较新的 Flutter SDK 已在其 `libflutter_linux_gtk.so` 中 `NEEDED libfontconfig.so.1`。
- 该补丁（`lib/utils/platform_font.dart` 的 `PlatformSystemCjk` 显式注册）是为绕开旧引擎缺失而做的下游 workaround，只在 arm64 Linux 生效；随 Flutter 上游/官方发行渠道演进，不应长期作为 fork 维护负担。
- 上游（`origin/main` = `7f43a629`）不含 `lib/common/control_cli.dart` 与 `readme/CONTROL_CLI.md`，也没有 ExternalControl CLI 能力；本 fork 已确认不需要继续维护该能力。

归档内容仅作历史参考，其中的路径、版本号与结论均保持当时原文，不代表当前分支状态。
