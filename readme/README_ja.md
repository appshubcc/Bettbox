<div align="center">

<h1>Bettbox</h1>

<p><strong>Another Better Network Toolbox</strong> — 軽量かつ高性能なクロスプラットフォーム Mihomo ルーティング＆DNS デバッグツール</p>

<p>
  <a href="https://github.com/appshubcc/Bettbox/releases/latest"><img src="https://img.shields.io/github/v/release/appshubcc/Bettbox?style=flat-square&label=Release&labelColor=1f2328&color=238636" alt="Latest Release" /></a>
  <a href="https://github.com/MetaCubeX/mihomo/releases/latest"><img src="https://img.shields.io/github/v/release/MetaCubeX/mihomo?style=flat-square&label=Mihomo&labelColor=1f2328&color=6e40c9" alt="Mihomo Core" /></a>
  <a href="https://signpath.org/projects/bettbox/"><img src="https://img.shields.io/badge/Signing-SignPath-0969da?style=flat-square&labelColor=1f2328" alt="SignPath Code Signing" /></a>
  <a href="https://t.me/bettbox_chat"><img src="https://img.shields.io/badge/Telegram-Chat-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Chat" /></a>
  <a href="https://t.me/appshub_channel"><img src="https://img.shields.io/badge/Telegram-Channel-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Channel" /></a>
</p>

<p>
  <a href="#features">主な機能</a> &nbsp;·&nbsp;
  <a href="#download">ダウンロード</a> &nbsp;·&nbsp;
  <a href="#faq">よくある質問</a> &nbsp;·&nbsp;
  <a href="#developer-guide">開発者ガイド</a> &nbsp;·&nbsp;
  <a href="#support-and-recommendations">サポート・おすすめ</a> &nbsp;·&nbsp;
  <a href="#acknowledgments">謝辞</a>
</p>

<p>
  <sub>
    <a href="../README.md">简体中文</a> &nbsp;/&nbsp;
    <a href="README_en.md">English</a> &nbsp;/&nbsp;
    <a href="README_ru.md">Русский</a> &nbsp;/&nbsp;
    <a href="README_fa.md">فارسی</a> &nbsp;/&nbsp;
    <strong>日本語</strong> &nbsp;/&nbsp;
    <a href="README_ko.md">한국어</a>
  </sub>
</p>

<br />

<img src="../snapshots/home.jpg" alt="Bettbox デスクトップ・モバイルプレビュー" width="100%" />

</div>

<br />

<a id="features"></a>
## 主な機能

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>安定したパフォーマンス・すぐに使える</strong></p>
      <ul>
        <li>充実した独自のデスクトップ権限事前処理、TUN 安定性、マネージドルーティングモードを搭載し、インストール直後から利用可能</li>
        <li>メモリと消費電力を徹底最適化：モバイルは高効率なシングルプロセス構成、Doze 休止、スマート自動起動/停止に対応し、デスクトップは低負荷で常駐</li>
        <li>設定の解析と検証をコアへ直結して UI をブロックせず、過酷なネットワーク境界での耐障害性と二重検証により長期安定稼働を実現</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>マルチデバイス同期＆高度なカスタマイズ</strong></p>
      <ul>
        <li>WebDAV 暗号化バックアップ＆マルチデバイス同期、サブスクリプション統合、パラメータ・ルールのビジュアル編集に対応し即座に反映</li>
        <li>自由に組み替えられるモジュラー式ホームウィジェット、全プラットフォームのタスクトレイからのプロキシグループ操作、グローバルショートカット</li>
        <li>Material 3 ダイナミックカラー、ピュアブラック、カスタム壁紙/アイコン/タイトル、多彩な速度測定アニメーション</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <p><strong>オールインワンツール＆スクリプト拡張</strong></p>
      <ul>
        <li>初の独自ルール検索を内蔵し、速度測定、DNS トレース、経路診断、STUN/NAT 判定、iPerf3 などを搭載</li>
        <li>Rust 製の高速 <code>Code_forge</code> エディタと高性能スクリプトエンジンを統合し、大規模な設定ファイルも軽快に処理</li>
        <li>外部 JavaScript 上書きスクリプトの<a href="#script-ui">グラフィカル UI スイッチ自動連携</a>に初対応し、高度なカスタマイズと日常の使いやすさを両立</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>プラットフォーム＆検証可能な安全性</strong></p>
      <ul>
        <li>デスクトップ ARM64 ネイティブ対応、旧 CPU 向け <code>Compatible</code> 互換版を継続提供、Android TV 大画面＆QR インポート完全対応</li>
        <li>Mihomo 上流コアに追従し Age 暗号化プロファイルをサポート；全プラットフォームで最小権限、広告なし、バックグラウンドでのデータ収集ゼロ</li>
        <li>公開監査可能な GitHub CI/CD 自動ビルド、現在 <a href="https://signpath.org/projects/bettbox/">SignPath</a> オープンソースセキュリティ審査通過済み、Windows 版はデジタル署名認証を提供</li>
      </ul>
    </td>
  </tr>
</table>

<br />

<a id="download"></a>
## ダウンロードとインストール

**[GitHub Releases](https://github.com/appshubcc/Bettbox/releases/latest)** からお使いのプラットフォーム向け最新パッケージをダウンロードしてください：

| プラットフォーム | 最小要件 | アーキテクチャ / ビルド | 備考 |
| :--- | :--- | :--- | :--- |
| **Windows** | Windows 8.1+ | `x64` / `arm64` | SignPath OV コード署名、権限設定内蔵インストーラ |
| **macOS** | macOS 12.0+ | `Apple Silicon` / `Intel` | `.dmg` インストーラ |
| **Linux** | Kernel 5.4+ | `x64` / `arm64` | 標準版および旧 CPU 向け `Compatible` 互換版 |
| **Android** | Android 7.0+ | `ARMv8` / `ARMv7` / `x86_64` / `Universal` | 現行端末は `ARMv8` を推奨 |
| **Android TV** | Android 7.0+ | `ARMv8` / `ARMv7` (32-bit) | TV リモコン操作に完全対応 |
| **HarmonyOS NEXT** | — | Android APK | [Droiton](https://harmonyos.cool/android-app) 経由で安定動作 |

**Arch Linux（コミュニティ保守 AUR）**

```bash
# 標準版（メンテナ: lyj404 / https://github.com/lyj404/bettbox-aur）
yay -S bettbox-bin              # または paru -S bettbox-bin

# AMD64-v1 互換版（メンテナ: VillagerTom / https://github.com/VillagerTom）
yay -S bettbox-compatible-bin   # または paru -S bettbox-compatible-bin
```

<br />

<a id="faq"></a>
## よくある質問

<details>
<summary><strong>旧ハードウェア互換版と Android 動作環境</strong></summary>
<br />

- **Android**：Android 7.0 以上が必要です。バックグラウンドでの終了を防ぐため、十分なバックグラウンド実行権限を付与してください
- **旧型デスクトップ PC**：CPU が新しい命令セットに対応していない場合は、対応する `Compatible` 互換版を選択してください
- **セキュリティとプライバシー**：完全オープンソース・透明な CI/CD 自動ビルド、SignPath Foundation による監査・署名済み、データ収集は一切ありません

</details>

<details>
<summary><strong>デスクトップ権限と TUN 仮想ネットワークインターフェース</strong></summary>
<br />

- **Windows**：インストーラが管理者権限を自動処理するため、日常利用での再認証は不要です
- **macOS / Linux**：TUN モード有効化時にシステムダイアログでパスワードを入力して権限を付与してください
- **トラブルシューティング**：エラー時は他プロキシソフトとのポート競合を確認のうえ、Debug ログを添えて Issue をご報告ください

</details>

<details>
<summary><strong>macOS 初回起動時のセキュリティ警告について</strong></summary>
<br />

お使いのチップ（Intel / Apple Silicon）に合った `.dmg` をダウンロードし、Bettbox を `アプリケーション (Applications)` フォルダへドラッグしてください

[Apple 商用開発者証明書を未取得のため](https://support.apple.com/en-us/102445)、初回起動時は以下のいずれかの方法で開いてください：

1. **推奨**：`Finder → アプリケーション` で **Bettbox を右クリック → 開く** を選び、確認ダイアログで再度「開く」をクリック
2. **代替**：ブロックされた場合は `システム設定 → プライバシーとセキュリティ` から Bettbox の「このまま開く」をクリック

初回 TUN 有効化時はシステムパスワードを入力して仮想ネットワーク作成を許可してください

</details>

<details>
<summary><strong>サブスクリプション読み込み失敗時の確認</strong></summary>
<br />

- 読み込みに失敗する場合は、まずプロバイダの管理画面でサブスクリプション URL をリセットして再試行してください
- 改善しない場合はプロバイダ側でノード書式を確認し、クライアント側の不具合であれば Issue よりご報告ください

</details>

<br />

<a id="developer-guide"></a>
## 開発者ガイド

<details>
<summary><strong>ソースからのビルド（Windows の例）</strong></summary>
<br />

- **OS**：Windows 10 以降
- **必要環境**：`Git`、`Visual Studio`、`Flutter 3.47.x`、`Golang`、`Inno Setup`、`Rust`

```bash
# 依存関係の取得
flutter pub get

# Core のみビルド
dart .\setup.dart windows --arch amd64 --out core

# アプリ本体をビルド（--compatible で互換版を生成可能）
dart .\setup.dart windows --arch amd64 --out app --compatible
```

ビルド完了後、成果物は `dist/` ディレクトリに出力されます

</details>

<a id="script-ui"></a>
<details>
<summary><strong>カスタム上書きスクリプトの UI 連携</strong></summary>
<br />

Bettbox は外部 JavaScript 上書きスクリプトと内蔵 UI スイッチの連携に対応しています。AIsouler 氏の [MyClash](https://github.com/AIsouler/MyClash) を例に、スクリプト先頭へ以下を追記するだけで有効になります：

```js
const Compatible_With_Bettbox = { ruleOptionsEnable: true };
```

ポリシーグループとその他の機能スイッチを分けたい場合は `policyGroupOptions` にグループ名を指定します。未指定のスイッチは自動的に「その他の設定」サブメニューへ分類されます（未指定または不一致の場合はフラット表示）：

```js
const Compatible_With_Bettbox = {
  ruleOptionsEnable: true,
  // ruleOptionsEnable 内のキー名と完全一致させる必要があります
  policyGroupOptions: ['🚀 节点选择', '🛑 广告拦截'],
};
```

統合サブスクリプションでは、スクリプトがメンバーごとに 1 回ずつ実行されます。以下の情報でメンバーを区別できます：

- `main(config, profileName)`：第 2 引数は現在のサブスクリプション名です。ノードの接頭辞を変更したメンバーでは、その接頭辞が渡されます
- `BettboxContext`：統合サブスクリプションの全メンバーを含むグローバル変数で、スイッチの読み取り時とスクリプトの実行時の両方で使えます。通常のサブスクリプションではメンバー一覧が空になり、旧バージョンには存在しないため、使用前に確認してください

次の例ではメンバーごとにスイッチを 1 つ生成し、メンバーの追加や削除に合わせて自動更新します：

```js
const ruleOptionsEnable = { 香港: true };

if (typeof BettboxContext !== 'undefined') {
  // prefix はノードの接頭辞を変更した場合のみ値を持ち、prefix || name は profileName と一致します
  for (const { prefix, name } of BettboxContext.members) {
    ruleOptionsEnable[`Airport ${prefix || name}`] = true;
  }
}

function main(config, profileName) {
  if (ruleOptionsEnable[`Airport ${profileName}`]) {
    // ここでこのメンバーのポリシーグループを生成します
  }
  return config;
}
```

</details>

<br />

<a id="support-and-recommendations"></a>
## サポート・おすすめ

### おすすめサービス

<table>
  <tbody>
    <tr>
      <td width="170" align="center" valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX">
          <img src="https://raw.githubusercontent.com/sub-store-org/Sub-Store/master/assets/banners/MaruCode.jpg" alt="MaruCode" width="150" />
        </a>
      </td>
      <td valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX"><strong>MaruCode</strong></a> — 自社運用アカウントプール・従量課金制の API サービス。<strong>3,000 名規模のコミュニティを擁し、Codex (6.2 Astra Sol)、Claude (Fable 5.2 Opus5.5)、GPT Image 2.6 など主要モデルを提供</strong>。WebSocket 対応・明朗価格（Codex 0.04x / Claude 0.25x）。<a href="https://api.muteki.site/register?aff=BETTBOX">新規登録</a>
      </td>
    </tr>
  </tbody>
</table>

| 回線タイプ | サービス | 特徴・特典 |
| :--- | :--- | :--- |
| **IEPL 専用線** | [BBXY](https://www.bbxy01.net/v2/register?code=bettbox68) | 32% オフ専用クーポン：`bettbox68`（[詳細](https://t.me/appshub_channel/381)） |
| **海外中継** | [Baoyun](https://xn--9kqw13a.com) | ¥4 / 200GB〜 · 四半期 ¥19 / 500GB · 買い切りプランあり |
| **海外中継** | [Jiuyun](https://xn--sjque.com) | ¥6 / 150GB〜 · ¥9 / 300GB〜 · 四半期 ¥18 / 200GB |
| **格安直結** | [Liangxinyun](https://xn--9kqz23b19z.com/#/register?code=VTnrQYAj) · [Chuixueyun](https://xn--9kqs1lo79d.com/#/register?code=skKMTab7) · [Yifen](https://xn--4gqx1hgtfdmt.com/#/register?code=AuCiXprV) | 最安 ¥2 / 100GB〜、予備回線に最適 |

> [!NOTE]
> 上記リンクは個人利用または Telegram コミュニティでの紹介に基づくアフィリエイトリンクです（購入時に開発者へ少額の報酬が入る場合があります）。サービスの保証を意味するものではありませんので、ご自身の判断でご利用ください

### 開発スポンサー

本プロジェクトがお役に立ちましたら、上記リンクまたは以下の暗号資産アドレスよりご支援いただけます：

| ネットワーク | アドレス |
| :--- | :--- |
| **BNB Chain (BEP-20) / ETH (ERC-20) / Polygon** | `0xF8B1B39431013359D83F38a4e403087624618E67` |
| **TRON (TRC-20)** | `TCkTtZfF2WrciZLaJj3e1aqrh3zdTnCkDa` |
| **Bitcoin** | `bc1qu950cl6035qvllmzk6cfw3l30j2lg3cq9n6g6h` |

<br />

<a id="acknowledgments"></a>
## 謝辞

<table>
  <tr>
    <td valign="middle"><img alt="SignPath" src="https://signpath.org/assets/favicon-50x50.png" width="32" /></td>
    <td valign="middle">Free code signing on Windows provided by <a href="https://signpath.io">SignPath.io</a>, certificate by <a href="https://signpath.org/">SignPath Foundation</a>.</td>
  </tr>
</table>

- **[FlClash](https://github.com/chen08209/FlClash)**：本プロジェクトは優れたオープンソースプロジェクト FlClash を原点としています。原作者の先駆的な取り組みに深く敬意を表します
- **[Mihomo](https://github.com/MetaCubeX/mihomo)**：強力で柔軟なプロキシコア
- **[Contributors](https://github.com/appshubcc/Bettbox/graphs/contributors)**：コード貢献、不具合報告、コミュニティ運営に協力いただいたすべての皆さまに感謝します

以下のオープンソースプロジェクトからの着想と参考に感謝します：[Zashboard](https://github.com/Zephyruso/zashboard)、[CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid)、[Sparkle](https://github.com/xishang0128/sparkle)、[SFA](https://github.com/SagerNet/sing-box-for-android)、[HUSI](https://github.com/xchacha20-poly1305/husi)、[V2rayN](https://github.com/2dust/v2rayN)、[Bett-rules](https://github.com/appshubcc/bett-rules)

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

## ライセンス

本プロジェクトは [GPL-3.0 License](../LICENSE) の下で公開されています
