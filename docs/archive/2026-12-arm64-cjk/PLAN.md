# PLAN: Bettbox arm64 Linux 中文字体（官方最新版 + fork 字体补丁）

## 背景（2026-12-12 实测）
- 本机 elden（aarch64 / phosh）装的是 `bettbox 1.20.3+2026120101 arm64`，`strings libapp.so | grep -c PlatformSystemCjk` = **0** ⇒ **没编进 fork 的字体补丁**。
- 官方 `appshubcc/Bettbox` 最新 release = **v1.20.4**（2026-12-09），Linux 资产只有 **amd64**（16 个资产里无 arm64）⇒ arm64 包只能自建。
- 根因（PC fork 的 commit 1d5bcad5 已论证）：官方 Flutter **linux-arm64 引擎没链接 libfontconfig**，引擎拿不到 CJK 回退 ⇒ 中文整段空白（上游 flutter#90951）。
- PC `~xiaquhui/Bettbox` 已有分支 `fix/linux-arm64-cjk-font-fallback`（1d5bcad5）与 `chore/flutter-3.50.1-linux`；补丁 = `lib/utils/platform_font.dart`（FontLoader 注册系统 CJK 字体，asset 通道，不经 fontconfig）+ `lib/main.dart` / `lib/application.dart` 接线 + 单测。

## 落点
- 源码 `~/build/bettbox-1.20.4`（`git clone --depth 1 --branch v1.20.4`，已就位，4.1s）
- 构建机 = elden 本机（gtk3-dev 3.24.52 / ninja / clang / cmake 齐备；Go 需装）
- Flutter：`/opt/flutter-sdks/3.50.2`（root 属主不可写 ⇒ 拷一份到 `~/build/flutter-3.50.2`；PC 验证过 3.50.1 + 该补丁）

## 步骤
1. 拷 Flutter SDK 到可写位置；装 Go（apt golang-go）。
2. 从 PC 取补丁：`lib/utils/platform_font.dart`、`lib/main.dart`、`lib/application.dart` 的 diff、`test/utils/platform_font_test.dart`；按 1.20.4 现状手工 rebase（官方 v1.20.3→v1.20.4 无 font/cjk 相关提交）。
3. `flutter pub get` → `dart run build_runner build` → `dart setup.dart linux --arch arm64`（产出 deb 在 dist/）。
4. 装包 `dpkg -i dist/*.deb`，**闸门**：`strings libapp.so | grep -c PlatformSystemCjk` > 0。
5. 真机验证中文渲染：`vscreen exec <profile> --` 起 App + 截图（禁在 :0 建可见窗口），肉眼确认中文非空白。
6. 记录：字体优先级（Droid Sans Fallback → 文泉驿 → Noto SC → 随包 HarmonyOS 子集）与本机实际命中项。

## 已知风险
- umpc 1.20.4 的 `setup.dart` 会顺带构建 mihomo 核心（core/ 是 Go），所以 Go 版本要 ≥1.25（CI 用 1.25.x）。
- 若 `pub get` / build_runner 受 ustcnet 内容性不可达影响，用代理（127.0.0.1:7890 现已可用）。

## 2026-12-18 派单（peer session cwd=~/build/bettbox-1.20.4）

最新实测（2026-12-18 00:2x）：
- 已安装包 `bettbox 1.20.4+2026120901 arm64`，`strings /usr/share/Bettbox/lib/libapp.so | grep -c PlatformSystemCjk` = **0** ⇒ 当前装的是没带字体补丁的包（中文字仍缺）。
- 本地源码树 `~/build/bettbox-1.20.4`（v1.20.4）工作区已有改动：`M lib/application.dart lib/main.dart pubspec.lock` + untracked `lib/utils/platform_font.dart test/utils/`；尚未构建产出 deb（`dist/` 不存在）。
- Flutter SDK 可写副本在 `~/build/flutter-3.50.2`；构建日志 `~/build/bettbox-build.log`。

任务：核清「为什么没中文」（官方 arm64 引擎无 fontconfig / 打包字体 / fork 补丁是否在包内），把本地补丁补全并构建 arm64 deb，安装后过闸门 `strings libapp.so | grep -c PlatformSystemCjk > 0`，用 vscreen 截图确认中文渲染。产出报告写回本目录 `REPORT.md`（含根因、版本、闸门读数、安装方式、回滚）。不要动 PC 侧 fork。
