<div align="center">

<h1>Bettbox</h1>

<p><strong>Another Better Network Toolbox</strong> — 轻量高效的跨平台 Mihomo 网络分流与 DNS 调试工具</p>

<p>
  <a href="https://github.com/appshubcc/Bettbox/releases/latest"><img src="https://img.shields.io/github/v/release/appshubcc/Bettbox?style=flat-square&label=Release&labelColor=1f2328&color=238636" alt="Latest Release" /></a>
  <a href="https://github.com/MetaCubeX/mihomo/releases/latest"><img src="https://img.shields.io/github/v/release/MetaCubeX/mihomo?style=flat-square&label=Mihomo&labelColor=1f2328&color=6e40c9" alt="Mihomo Core" /></a>
  <a href="https://signpath.org/projects/bettbox/"><img src="https://img.shields.io/badge/Signing-SignPath-0969da?style=flat-square&labelColor=1f2328" alt="SignPath Code Signing" /></a>
  <a href="https://t.me/bettbox_chat"><img src="https://img.shields.io/badge/Telegram-Chat-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Chat" /></a>
  <a href="https://t.me/appshub_channel"><img src="https://img.shields.io/badge/Telegram-Channel-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Channel" /></a>
</p>

<p>
  <a href="#核心特性">核心特性</a> &nbsp;·&nbsp;
  <a href="#安装与下载">安装与下载</a> &nbsp;·&nbsp;
  <a href="#常见问题">常见问题</a> &nbsp;·&nbsp;
  <a href="#开发者指南">开发者指南</a> &nbsp;·&nbsp;
  <a href="#支持与推荐">支持与推荐</a> &nbsp;·&nbsp;
  <a href="#致谢">致谢</a>
</p>

<p>
  <sub>
    <strong>简体中文</strong> &nbsp;/&nbsp;
    <a href="readme/README_en.md">English</a> &nbsp;/&nbsp;
    <a href="readme/README_ru.md">Русский</a> &nbsp;/&nbsp;
    <a href="readme/README_fa.md">فارسی</a> &nbsp;/&nbsp;
    <a href="readme/README_ja.md">日本語</a> &nbsp;/&nbsp;
    <a href="readme/README_ko.md">한국어</a>
  </sub>
</p>

<br />

<img src="snapshots/home.jpg" alt="Bettbox 桌面端与移动端界面预览" width="100%" />

</div>

<br />

## 核心特性

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>性能稳定，开箱即用</strong></p>
      <ul>
        <li>完善的独家桌面端预置权限处理、TUN 稳定性与托管分流模式，安装后即可投入使用</li>
        <li>深度优化内存与功耗：移动端高效单进程架构、Doze 休眠与智能自动启停，桌面端常驻低占用</li>
        <li>配置解析与校验直通内核，不阻塞界面，配合极端网络边界容错与双重校验，适合长期稳定运行</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>多端同步，高度定制</strong></p>
      <ul>
        <li>支持 WebDAV 多端加密备份同步、订阅合并与可视化参数规则编辑，改动即时生效</li>
        <li>动态组合变化的模块化首页 Widget，搭配全平台桌面托盘代理组控制与全局快捷键</li>
        <li>支持 Material 3 动态取色、纯黑模式、自定义壁纸/图标/标题，以及多种测速动效</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <p><strong>全能工具与脚本扩展</strong></p>
      <ul>
        <li>首个内置独家规则查询、网络测速、DNS 追踪、路由诊断、STUN/NAT 检测、iPerf3 等</li>
        <li>集成 Rust 驱动的高性能 <code>Code_forge</code> 编辑器与高性能脚本引擎，流畅处理大型配置文件</li>
        <li>首个支持外置 JavaScript 覆写脚本自动<a href="#script-ui">联动 UI 图形化开关</a>，兼顾高阶定制与日常易用</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>平台生态与安全溯源</strong></p>
      <ul>
        <li>桌面端原生支持 ARM64，同时维护旧硬件 <code>Compatible</code> 兼容版；Android TV 完整大屏适配支持扫码导入配置</li>
        <li>内核紧跟 Mihomo 主线，支持 Age 加密配置保护；全平台仅申请最小权限，无广告、同时保持零后台数据收集</li>
        <li>GitHub CI/CD 全自动构建公开可审计，当前已通过 <a href="https://signpath.org/projects/bettbox/">SignPath</a> 开源安全审核，Windows 端提供数字签名认证</li>
      </ul>
    </td>
  </tr>
</table>

<br />

## 安装与下载

前往 **[GitHub Releases](https://github.com/appshubcc/Bettbox/releases/latest)** 下载对应平台的最新安装包：

| 平台 | 最低系统要求 | 支持架构 / 版本 | 说明 |
| :--- | :--- | :--- | :--- |
| **Windows** | Windows 8.1+ | `x64` / `arm64` | SignPath OV 代码签名，安装包内置权限处理 |
| **macOS** | macOS 12.0+ | `Apple Silicon` / `Intel` | `.dmg` 镜像安装 |
| **Linux** | Kernel 5.4+ | `x64` / `arm64` | 提供标准版与旧 CPU `Compatible` 兼容版 |
| **Android** | Android 7.0+ | `ARMv8` / `ARMv7` / `x86_64` / `Universal` | 现代设备优先选择 `ARMv8` |
| **Android TV** | Android 7.0+ | `ARMv8` / `ARMv7` (32 位) | 完整大屏遥控适配 |
| **HarmonyOS NEXT** | — | Android 安装包 | 配合 [卓易通](https://harmonyos.cool/android-app) 稳定运行 |

**Arch Linux（社区维护 AUR）**

```bash
# 标准版（由 lyj404 维护：https://github.com/lyj404/bettbox-aur）
yay -S bettbox-bin              # 或 paru -S bettbox-bin

# AMD64-v1 兼容版（由 VillagerTom 维护：https://github.com/VillagerTom）
yay -S bettbox-compatible-bin   # 或 paru -S bettbox-compatible-bin
```

<br />

## 常见问题

<details>
<summary><strong>旧硬件兼容版本与 Android 运行环境说明</strong></summary>
<br />

- **Android**：系统需满足 Android 7.0+，请检查是否已授予充足的后台运行权限，避免被系统后台策略回收
- **桌面端旧硬件**：若设备 CPU 较旧或不支持较新指令集，请按架构选择对应的 `Compatible` 兼容版本
- **安全与隐私**：Bettbox 全流程开源透明，CI/CD 自动构建并由 SignPath 开源基金会审核签名，不收集任何用户数据

</details>

<details>
<summary><strong>桌面端权限与 TUN 虚拟网卡授权</strong></summary>
<br />

- **Windows**：安装包已内置管理员权限处理，日常使用无需反复手动授权
- **macOS / Linux**：开启 TUN 虚拟网卡时，请在系统弹窗中输入正确的系统密码以完成授权
- **排障建议**：如遇异常报错，请先确认后台无其他代理软件占用冲突端口，并在提交反馈时附带 Debug 日志

</details>

<details>
<summary><strong>macOS 首次安装提示无法打开怎么办？</strong></summary>
<br />

根据芯片架构（Intel / Apple Silicon）下载 `.dmg` 安装包，将 Bettbox 拖入 `应用程序 (Applications)` 文件夹

由于[当前暂未购买 Apple 商业开发者证书](https://support.apple.com/en-us/102445)，首次启动请按以下任一方式解除系统拦截：

1. **推荐**：在「访达 → 应用程序」中**右键点击 Bettbox → 打开**，在系统确认弹窗中再次点击「打开」
2. **备选**：若已被阻止，前往「系统设置 → 隐私与安全性」，找到 Bettbox 并点击「仍要打开」

首次开启 TUN 模式时，按系统提示输入密码允许创建虚拟网络接口即可

</details>

<details>
<summary><strong>订阅导入失败或节点异常如何排查？</strong></summary>
<br />

- 若导入失败，请优先在服务商后台重置订阅链接后重新尝试
- 若持续异常，请先向节点服务商核对配置格式；确认属于客户端问题后，欢迎随时提交高质量 Issue

</details>

<br />

## 开发者指南

<details>
<summary><strong>从源码构建（以 Windows 为例）</strong></summary>
<br />

- **系统要求**：Windows 10 及以上
- **依赖环境**：`Git`、`Visual Studio`、`Flutter 3.47.x`、`Golang`、`Inno Setup`、`Rust`

```bash
# 获取依赖
flutter pub get

# 仅构建 Core 内核
dart .\setup.dart windows --arch amd64 --out core

# 构建应用（追加 --compatible 可生成兼容版）
dart .\setup.dart windows --arch amd64 --out app --compatible
```

构建完成后，最终产物位于 `dist/` 目录

</details>

<a id="script-ui"></a>
<details>
<summary><strong>自定义覆写脚本 UI 适配</strong></summary>
<br />

Bettbox 支持外置 JavaScript 覆写脚本与内置图形化开关联动。以 AIsouler 的 [MyClash 脚本/配置分享](https://github.com/AIsouler/MyClash) 为例，在脚本首行添加以下声明即可启用：

```js
const Compatible_With_Bettbox = { ruleOptionsEnable: true };
```

若开关同时包含策略组与其他功能开关，可通过 `policyGroupOptions` 声明策略组开关名称；未声明的开关将自动归纳至「其他设置」二级菜单（未声明 `policyGroupOptions` 或名称不匹配时，所有开关将平铺展示）：

```js
const Compatible_With_Bettbox = {
  ruleOptionsEnable: true,
  // 声明属于策略组的开关名称，需与 ruleOptionsEnable 中的键完全一致
  policyGroupOptions: ['🚀 节点选择', '🛑 广告拦截'],
};
```

合并订阅时，脚本会对每个成员分别执行一次，可通过以下信息区分机场：

- `main(config, profileName)`：第二个参数为当前订阅的名称；成员自定义过节点前缀时，传入的是前缀
- `BettboxContext`：全局变量，包含合并订阅的全部成员，读取开关与执行脚本时均可使用；普通订阅的成员列表为空，旧版本没有此变量，使用前请先判断

以下示例为每个机场生成一个开关，增删成员后自动更新：

```js
const ruleOptionsEnable = { 香港: true };

if (typeof BettboxContext !== 'undefined') {
  // prefix 仅在自定义过节点前缀时有值，prefix || name 与 profileName 一致
  for (const { prefix, name } of BettboxContext.members) {
    ruleOptionsEnable[`机场 ${prefix || name}`] = true;
  }
}

function main(config, profileName) {
  if (ruleOptionsEnable[`机场 ${profileName}`]) {
    // 在此生成该机场的策略组
  }
  return config;
}
```

</details>

<br />

## 支持与推荐

### 推荐服务

<table>
  <tbody>
    <tr>
      <td width="170" align="center" valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX">
          <img src="https://raw.githubusercontent.com/sub-store-org/Sub-Store/master/assets/banners/MaruCode.jpg" alt="MaruCode" width="150" />
        </a>
      </td>
      <td valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX"><strong>MaruCode</strong></a> 是一家偶尔做做慈善的小破站 API，自营号池，不搞充值营销套路，随用随冲，<strong>站内大群 3K 人，主要提供 Codex(6.2 Astra Sol)、Claude(Fable 5.2 Opus5.5)、GPT Image 2.6 等主流模型</strong>，支持 WebSocket 协议，明码标价（Codex 0.04x, Claude 0.25x），<a href="https://api.muteki.site/register?aff=BETTBOX">新用户注册</a>
      </td>
    </tr>
  </tbody>
</table>

| 线路类型 | 推荐服务 | 亮点 / 专属福利 |
| :--- | :--- | :--- |
| **IEPL 专线** | [百变小樱](https://www.bbxy01.net/v2/register?code=bettbox68) | 专享 68 折优惠码：`bettbox68`（[相关介绍](https://t.me/appshub_channel/381)） |
| **海外中转** | [宝云](https://xn--9kqw13a.com) | 4 元 200G 起 · 季付 19 元 500G · 多档一次性流量包 |
| **海外中转** | [九云](https://xn--sjque.com) | 6 元 150G 起 · 9 元 300G 起 · 季付 18 元 200G |
| **低价直连** | [良心云](https://xn--9kqz23b19z.com/#/register?code=VTnrQYAj) · [吹雪云](https://xn--9kqs1lo79d.com/#/register?code=skKMTab7) · [一分](https://xn--4gqx1hgtfdmt.com/#/register?code=AuCiXprV) | 起步价最低 2 元 100G，比较适合备用 |

> [!NOTE]
> 以上链接基本为自用或 Telegram 群组讨论推荐，此处仅作 AFF 展示（通过链接购买第三方服务时，开发者可获得少量佣金支持），不代表对其服务作出承诺或保证，请自行甄别并合理选择

### 赞助开发

如果这个项目对您有所帮助，可以通过上方推荐链接或以下加密货币地址支持持续维护：

| 网络 | 地址 |
| :--- | :--- |
| **BNB Chain (BEP-20) / ETH (ERC-20) / Polygon** | `0xF8B1B39431013359D83F38a4e403087624618E67` |
| **TRON (TRC-20)** | `TCkTtZfF2WrciZLaJj3e1aqrh3zdTnCkDa` |
| **Bitcoin** | `bc1qu950cl6035qvllmzk6cfw3l30j2lg3cq9n6g6h` |

<br />

## 致谢

<table>
  <tr>
    <td valign="middle"><img alt="SignPath" src="https://signpath.org/assets/favicon-50x50.png" width="32" /></td>
    <td valign="middle">Free code signing on Windows provided by <a href="https://signpath.io">SignPath.io</a>, certificate by <a href="https://signpath.org/">SignPath Foundation</a>.</td>
  </tr>
</table>

- **[FlClash](https://github.com/chen08209/FlClash)**：项目起源于优秀的开源项目 FlClash，向原作者的开创性探索与贡献致敬
- **[Mihomo](https://github.com/MetaCubeX/mihomo)**：强大灵活的核心驱动
- **[Contributors](https://github.com/appshubcc/Bettbox/graphs/contributors)**：感谢所有为 Bettbox 贡献代码、反馈问题与参与社区建设的兄弟们

同时感谢以下开源项目的启发与参考：[Zashboard](https://github.com/Zephyruso/zashboard)、[CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid)、[Sparkle](https://github.com/xishang0128/sparkle)、[SFA](https://github.com/SagerNet/sing-box-for-android)、[HUSI](https://github.com/xchacha20-poly1305/husi)、[V2rayN](https://github.com/2dust/v2rayN)、[Bett-rules](https://github.com/appshubcc/bett-rules)

<br />

## Star History

<p align="center">
  <a href="https://www.star-history.com/?repos=appshubcc%2FBettbox&type=timeline&legend=top-left">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=appshubcc/Bettbox&type=date&theme=dark&legend=top-left" />
      <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=appshubcc/Bettbox&type=date&legend=top-left" />
      <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=appshubcc/Bettbox&type=date&legend=top-left" />
    </picture>
  </a>
</p>

## 开源协议

本项目采用 [GPL-3.0 License](LICENSE) 开源协议
