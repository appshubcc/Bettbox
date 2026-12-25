# REPORT: Bettbox arm64 无中文根因与 CJK 补丁 1.20.4 构建安装

日期：2026-12-18　机器：elden（aarch64 / Debian forky/sid / phosh）

## 结论（数字）

- **旧包装的 `libapp.so` 不含字体补丁**：`strings /usr/share/Bettbox/lib/libapp.so | grep -c PlatformSystemCjk = 0`（旧 deb 同为 0）。
- **旧包引擎缺 fontconfig**：旧 `libflutter_linux_gtk.so` 的 `readelf -d` 输出中**没有** `libfontconfig.so.1`。
- **新构建闸门通过**：安装后 `strings /usr/share/Bettbox/lib/libapp.so | grep -c PlatformSystemCjk = 1`。
- **真机渲染验证通过**：运行日志显示实际命中系统字体 `[font] registered /usr/share/fonts/truetype/droid/DroidSansFallbackFull.ttf as PlatformSystemCjk`，虚拟屏截图中文正常（非空白）。
- 单测：`test/utils/platform_font_test.dart` **5/5 通过**。

## 根因（实测证据）

1. 旧包自带 `HarmonyOS_Sans_SC_Regular.ttf`（`/usr/share/Bettbox/data/flutter_assets/assets/fonts/`，1.3 MB 子集），但该字体只在设置项 `useHarmonyFont=true` 时使用，源码默认 `useHarmonyFont=false`（`lib/models/generated/config.g.dart:749`）。
2. 旧包引擎（2026-12-09 构建）的 `libflutter_linux_gtk.so` 未链接 `libfontconfig.so.1`，平台字体回退拿不到系统 CJK 字体；叠加旧 `libapp.so` 未编入 fork 补丁，默认字体走引擎系统回退 ⇒ 中文整段空白。
3. 本机新 Flutter SDK 为 **3.50.2**（framework `7ba05ddf9b`，engine `243fd89367`）；其 `linux-arm64-release/libflutter_linux_gtk.so` 的 `readelf -d` **已有** `NEEDED libfontconfig.so.1`。即便如此，本包仍编入 fork 的 `PlatformSystemCjk` 显式注册补丁，不依赖引擎修复，且通过闸门。

## Fork 补丁状态（本地 `~/build/bettbox-1.20.4`，tag v1.20.4）

接线完整、无需再补：
- `lib/utils/platform_font.dart`：arm64 Linux 启动时从 `/usr/share/fonts` / `/usr/local/share/fonts` 选系统 CJK 字体（首选 `DroidSansFallbackFull.ttf`），用 `FontLoader` 注册为 `PlatformSystemCjk`；失败退回随包 `HarmonyOS_Sans`；非 arm64 Linux 返回 null。
- `lib/main.dart`：启动 `Future.wait` 中调用 `PlatformFontFallback.ensureLoaded()`。
- `lib/application.dart`：`themeProps.useHarmonyFont ? bundledFamily : defaultFontFamily`。
- `test/utils/platform_font_test.dart`：5 个用例全部通过。
- 未改动 PC 侧仓。

## 构建信息

- 源码：`/home/xuqianhui1001/build/bettbox-1.20.4`（commit `5ddc7f0f` v1.20.4）
- Flutter：`/home/xuqianhui1001/build/flutter-3.50.2`（3.50.2 / Dart 3.14.2）
- 版本：`1.20.4+2026120901`，Architecture: arm64
- 产出：`/home/xuqianhui1001/build/bettbox-1.20.4/dist/Bettbox-1.20.4-linux.deb`（32 MB）
  - sha256 `3894de21d4c2b66ad038e7ea5d90b2b686193d0e4e29e8393205424b41247e36`
- 构建命令：
  `PATH=~/build/flutter-3.50.2/bin:~/.pub-cache/bin:$PATH flutter_distributor package --skip-clean --platform linux --targets deb --flutter-build-args=verbose --build-target-platform linux-arm64 --build-dart-define=APP_ENV=pre`
- 复用已有 `libclash/linux/BettboxCore`（41 MB，Dec 12 构建）与 `assets/data/*`；因 pub 缓存有 10 个 0 字节损坏包目录，已移至 `/tmp/corrupt-pubcache-20261218/` 后重新拉取并重新激活 flutter_distributor 0.3.7。

## 安装与验证

- 安装：`sudo -n dpkg -i /home/xuqianhui1001/build/bettbox-1.20.4/dist/Bettbox-1.20.4-linux.deb`，`dpkg -l` 显示 `1.20.4+2026120901 arm64`，RC=0。
- 闸门：`strings /usr/share/Bettbox/lib/libapp.so | grep -c PlatformSystemCjk` → **1**（另有 `HarmonyOS_Sans` 2 处）。
- 引擎依赖核对：`readelf -d /usr/share/Bettbox/lib/libflutter_linux_gtk.so | grep fontconfig` → `libfontconfig.so.1`。
- 真机渲染：本机 `command -v vscreen` 为空且 `~/bin/vscreen` 不存在（无可用的 vscreen 入口），按规则允许的一次性 `xvfb-run -a`（配 `dbus-run-session`、独立 `XDG_CONFIG_HOME/XDG_DATA_HOME/XDG_CACHE_HOME`、`GDK_BACKEND=x11`、`WAYLAND_DISPLAY=`、`LIBGL_ALWAYS_SOFTWARE=1`，不触碰 :0 与现有 Bettbox 进程 3242）启动 `/usr/share/Bettbox/Bettbox`。
  - 运行日志：`[font] registered /usr/share/fonts/truetype/droid/DroidSansFallbackFull.ttf as PlatformSystemCjk`
  - 截图：`/home/xuqianhui1001/.pi/plans/bettbox-cjk-arm64/verify-home.png`（1280x800，标题栏 “Bettbox”、首页“首页”“网络速度”“系统代理”“免责声明”等中文完整显示）
  - 验证进程已随 xvfb-run 退出，未杀非本任务进程。

## 回滚

旧包保留在 `/home/xuqianhui1001/下载/Bettbox-1.20.4-linux-arm64.deb`（sha256 `59f7a8d5dd475ad969f1c7fcd149711babc33c5226eb97ad38ed25131fa1ce04`，`PlatformSystemCjk=0`）。回滚：

```bash
sudo -n dpkg -i /home/xuqianhui1001/下载/Bettbox-1.20.4-linux-arm64.deb
```

回滚后核对 `strings /usr/share/Bettbox/lib/libapp.so | grep -c PlatformSystemCjk` 应为 0。
