<div align="center">

<h1>Bettbox</h1>

<p><strong>Another Better Network Toolbox</strong> — A lightweight, high-performance cross-platform Mihomo routing &amp; DNS debugging client</p>

<p>
  <a href="https://github.com/appshubcc/Bettbox/releases/latest"><img src="https://img.shields.io/github/v/release/appshubcc/Bettbox?style=flat-square&label=Release&labelColor=1f2328&color=238636" alt="Latest Release" /></a>
  <a href="https://github.com/MetaCubeX/mihomo/releases/latest"><img src="https://img.shields.io/github/v/release/MetaCubeX/mihomo?style=flat-square&label=Mihomo&labelColor=1f2328&color=6e40c9" alt="Mihomo Core" /></a>
  <a href="https://signpath.org/projects/bettbox/"><img src="https://img.shields.io/badge/Signing-SignPath-0969da?style=flat-square&labelColor=1f2328" alt="SignPath Code Signing" /></a>
  <a href="https://t.me/bettbox_chat"><img src="https://img.shields.io/badge/Telegram-Chat-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Chat" /></a>
  <a href="https://t.me/appshub_channel"><img src="https://img.shields.io/badge/Telegram-Channel-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Channel" /></a>
</p>

<p>
  <a href="#features">Features</a> &nbsp;·&nbsp;
  <a href="#download">Download</a> &nbsp;·&nbsp;
  <a href="#faq">FAQ</a> &nbsp;·&nbsp;
  <a href="#developer-guide">Developer Guide</a> &nbsp;·&nbsp;
  <a href="#support-and-recommendations">Support</a> &nbsp;·&nbsp;
  <a href="#acknowledgments">Acknowledgments</a>
</p>

<p>
  <sub>
    <a href="../README.md">简体中文</a> &nbsp;/&nbsp;
    <strong>English</strong> &nbsp;/&nbsp;
    <a href="README_ru.md">Русский</a> &nbsp;/&nbsp;
    <a href="README_fa.md">فارسی</a> &nbsp;/&nbsp;
    <a href="README_ja.md">日本語</a> &nbsp;/&nbsp;
    <a href="README_ko.md">한국어</a>
  </sub>
</p>

<br />

<img src="../snapshots/home.jpg" alt="Bettbox Desktop and Mobile Preview" width="100%" />

</div>

<br />

<a id="features"></a>
## Features

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>Stable Performance &amp; Out of the Box</strong></p>
      <ul>
        <li>Exclusive preconfigured desktop permission handling, rock-solid TUN stability, and managed routing mode — ready right after installation</li>
        <li>Deeply optimized memory and power usage: efficient single-process architecture, Doze optimization, and smart auto-start/stop on mobile, with low resident footprint on desktop</li>
        <li>Config parsing and validation go straight to the core without blocking the UI, paired with edge-case network resilience and dual validation for long-term stability</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>Multi-Device Sync &amp; Deep Customization</strong></p>
      <ul>
        <li>Encrypted WebDAV backup &amp; multi-device sync, subscription merging, and visual parameter &amp; rule editing with instant effect</li>
        <li>Dynamically composable modular dashboard widgets, with cross-platform tray proxy-group controls and global hotkeys</li>
        <li>Material 3 dynamic color, pure-black mode, custom wallpapers, custom app icons/titles, and a variety of speed-test animations</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <p><strong>All-in-One Tools &amp; Script Extensions</strong></p>
      <ul>
        <li>First to build in exclusive rule lookup, speedtest, DNS trace, route diagnostics, STUN/NAT check, iPerf3, and more</li>
        <li>Rust-powered high-performance <code>Code_forge</code> editor and high-performance script engine for handling large configuration files smoothly</li>
        <li>First to support external JavaScript override scripts automatically <a href="#script-ui">binding to visual UI toggles</a>, balancing advanced customization with everyday use</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>Platform Ecosystem &amp; Verifiable Security</strong></p>
      <ul>
        <li>Native desktop ARM64 support, dedicated <code>Compatible</code> builds for legacy CPUs, and full Android TV adaptation with QR code import</li>
        <li>Tracks upstream Mihomo core with Age-encrypted profile support; minimal permissions on every platform, zero ads, and zero background data collection</li>
        <li>Publicly auditable GitHub CI/CD automated builds reviewed by <a href="https://signpath.org/projects/bettbox/">SignPath</a>, with digitally signed Windows builds</li>
      </ul>
    </td>
  </tr>
</table>

<br />

<a id="download"></a>
## Download

Download the latest release package for your platform from **[GitHub Releases](https://github.com/appshubcc/Bettbox/releases/latest)**:

| Platform | Minimum Requirement | Architectures / Variants | Notes |
| :--- | :--- | :--- | :--- |
| **Windows** | Windows 8.1+ | `x64` / `arm64` | SignPath OV code-signed, built-in elevation handling |
| **macOS** | macOS 12.0+ | `Apple Silicon` / `Intel` | `.dmg` installer |
| **Linux** | Kernel 5.4+ | `x64` / `arm64` | Standard and legacy CPU `Compatible` builds |
| **Android** | Android 7.0+ | `ARMv8` / `ARMv7` / `x86_64` / `Universal` | `ARMv8` recommended for modern devices |
| **Android TV** | Android 7.0+ | `ARMv8` / `ARMv7` (32-bit) | Full TV remote navigation support |
| **HarmonyOS NEXT** | — | Android APK | Runs stably via [Droiton](https://harmonyos.cool/android-app) |

**Arch Linux (Community AUR)**

```bash
# Standard build (maintained by lyj404: https://github.com/lyj404/bettbox-aur)
yay -S bettbox-bin              # or paru -S bettbox-bin

# AMD64-v1 Compatible build (maintained by VillagerTom: https://github.com/VillagerTom)
yay -S bettbox-compatible-bin   # or paru -S bettbox-compatible-bin
```

<br />

<a id="faq"></a>
## FAQ

<details>
<summary><strong>Legacy Hardware Compatible Builds &amp; Android Environment</strong></summary>
<br />

- **Android**: Requires Android 7.0+ — make sure sufficient background permissions are granted to prevent OS termination
- **Legacy Desktop CPUs**: Choose the corresponding `Compatible` build if your CPU lacks newer instruction sets
- **Security & Privacy**: Fully open-source and transparent, automatically built via CI/CD, audited and signed via SignPath Foundation, with zero data collection

</details>

<details>
<summary><strong>Desktop Permissions &amp; TUN Virtual Interface</strong></summary>
<br />

- **Windows**: The installer handles administrator privileges automatically for everyday use
- **macOS / Linux**: Enter your system password when prompted to authorize the TUN virtual interface
- **Troubleshooting**: Ensure no other proxy client is occupying conflicting ports, and attach Debug logs when opening an issue

</details>

<details>
<summary><strong>macOS First-Launch Gatekeeper Warning</strong></summary>
<br />

Download the `.dmg` matching your architecture (Intel / Apple Silicon) and drag Bettbox into the `Applications` folder

As [an Apple Developer commercial certificate has not been purchased yet](https://support.apple.com/en-us/102445), use either method on first launch:

1. **Recommended**: Open `Finder → Applications`, **right-click Bettbox → Open**, then confirm **Open** in the dialog
2. **Alternative**: If blocked, go to `System Settings → Privacy & Security`, locate Bettbox, and click **Open Anyway**

Enter your password when prompted the first time you enable TUN mode to allow creating the virtual network interface

</details>

<details>
<summary><strong>Subscription Import Failures &amp; Troubleshooting</strong></summary>
<br />

- If import fails, try resetting your subscription link in your provider's dashboard first
- If the issue persists, verify node syntax with your provider; if it is a client bug, feel free to open a well-documented Issue

</details>

<br />

<a id="developer-guide"></a>
## Developer Guide

<details>
<summary><strong>Build from Source (Windows Example)</strong></summary>
<br />

- **OS**: Windows 10 or later
- **Prerequisites**: `Git`, `Visual Studio`, `Flutter 3.47.x`, `Golang`, `Inno Setup`, `Rust`

```bash
# Fetch dependencies
flutter pub get

# Build Core only
dart .\setup.dart windows --arch amd64 --out core

# Build full app (append --compatible for legacy CPU support)
dart .\setup.dart windows --arch amd64 --out app --compatible
```

Build artifacts are output to the `dist/` directory

</details>

<a id="script-ui"></a>
<details>
<summary><strong>Custom Override Script UI Integration</strong></summary>
<br />

Bettbox lets external JavaScript override scripts bind directly to built-in UI toggles. Taking AIsouler's [MyClash](https://github.com/AIsouler/MyClash) as an example, add this declaration at the top of your script:

```js
const Compatible_With_Bettbox = { ruleOptionsEnable: true };
```

If your toggles include both policy groups and other options, declare policy group keys via `policyGroupOptions`; undeclared toggles are automatically grouped into the "Other Settings" submenu (all toggles appear flat if omitted or unmatched):

```js
const Compatible_With_Bettbox = {
  ruleOptionsEnable: true,
  // Must match the exact keys defined in ruleOptionsEnable
  policyGroupOptions: ['🚀 节点选择', '🛑 广告拦截'],
};
```

For merged subscriptions, the script runs once per member. Use the following to tell them apart:

- `main(config, profileName)`: the second argument is the name of the current subscription, or its node prefix if you customized one
- `BettboxContext`: a global variable listing every member of the merged subscription, available both when toggles are read and when the script runs. The list is empty for regular subscriptions, and older versions do not define the variable, so check for it first

This example creates one toggle per member and updates as members are added or removed:

```js
const ruleOptionsEnable = { 'Hong Kong': true };

if (typeof BettboxContext !== 'undefined') {
  // prefix is set only if you customized the node prefix; prefix || name equals profileName
  for (const { prefix, name } of BettboxContext.members) {
    ruleOptionsEnable[`Airport ${prefix || name}`] = true;
  }
}

function main(config, profileName) {
  if (ruleOptionsEnable[`Airport ${profileName}`]) {
    // Build the policy groups for this member here
  }
  return config;
}
```

</details>

<br />

<a id="support-and-recommendations"></a>
## Support &amp; Recommendations

### Recommended Services

<table>
  <tbody>
    <tr>
      <td width="170" align="center" valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX">
          <img src="https://raw.githubusercontent.com/sub-store-org/Sub-Store/master/assets/banners/MaruCode.jpg" alt="MaruCode" width="150" />
        </a>
      </td>
      <td valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX"><strong>MaruCode</strong></a> — Self-hosted API pool, pay-as-you-go with no top-up gimmicks. <strong>3K+ community group offering Codex (6.2 Astra Sol), Claude (Fable 5.2 Opus5.5), GPT Image 2.6, and more</strong> with WebSocket support and transparent pricing (Codex 0.04x, Claude 0.25x). <a href="https://api.muteki.site/register?aff=BETTBOX">Sign up</a>
      </td>
    </tr>
  </tbody>
</table>

| Category | Provider | Highlights / Perks |
| :--- | :--- | :--- |
| **IEPL** | [BBXY](https://www.bbxy01.net/v2/register?code=bettbox68) | 32% off promo code: `bettbox68` ([Details](https://t.me/appshub_channel/381)) |
| **Overseas Relay** | [Baoyun](https://xn--9kqw13a.com) | From ¥4 / 200GB · Quarterly ¥19 / 500GB · One-time data packs |
| **Overseas Relay** | [Jiuyun](https://xn--sjque.com) | From ¥6 / 150GB · ¥9 / 300GB · Quarterly ¥18 / 200GB |
| **Budget Direct** | [Liangxinyun](https://xn--9kqz23b19z.com/#/register?code=VTnrQYAj) · [Chuixueyun](https://xn--9kqs1lo79d.com/#/register?code=skKMTab7) · [Yifen](https://xn--4gqx1hgtfdmt.com/#/register?code=AuCiXprV) | Starts from ¥2 / 100GB, great as a backup |

> [!NOTE]
> The links above are based on personal usage or Telegram community discussions and are affiliate links (the developer may receive a small commission). No warranty or guarantee is implied — please evaluate and choose at your own discretion

### Sponsor Development

If Bettbox has been helpful to you, consider supporting ongoing development via the referral links above or cryptocurrency:

| Network | Address |
| :--- | :--- |
| **BNB Chain (BEP-20) / ETH (ERC-20) / Polygon** | `0xF8B1B39431013359D83F38a4e403087624618E67` |
| **TRON (TRC-20)** | `TCkTtZfF2WrciZLaJj3e1aqrh3zdTnCkDa` |
| **Bitcoin** | `bc1qu950cl6035qvllmzk6cfw3l30j2lg3cq9n6g6h` |

<br />

<a id="acknowledgments"></a>
## Acknowledgments

<table>
  <tr>
    <td valign="middle"><img alt="SignPath" src="https://signpath.org/assets/favicon-50x50.png" width="32" /></td>
    <td valign="middle">Free code signing on Windows provided by <a href="https://signpath.io">SignPath.io</a>, certificate by <a href="https://signpath.org/">SignPath Foundation</a>.</td>
  </tr>
</table>

- **[FlClash](https://github.com/chen08209/FlClash)**: Bettbox originated from the excellent FlClash project — sincere tribute to the original author's pioneering work
- **[Mihomo](https://github.com/MetaCubeX/mihomo)**: Powerful and flexible proxy core
- **[Contributors](https://github.com/appshubcc/Bettbox/graphs/contributors)**: Thanks to everyone who contributes code, reports issues, and helps build the community

Special thanks to these inspiring open-source projects: [Zashboard](https://github.com/Zephyruso/zashboard), [CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid), [Sparkle](https://github.com/xishang0128/sparkle), [SFA](https://github.com/SagerNet/sing-box-for-android), [HUSI](https://github.com/xchacha20-poly1305/husi), [V2rayN](https://github.com/2dust/v2rayN), [Bett-rules](https://github.com/appshubcc/bett-rules)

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

## License

This project is licensed under the [GPL-3.0 License](../LICENSE)
