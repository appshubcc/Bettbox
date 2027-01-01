<div align="center">

<h1>Bettbox</h1>

<p><strong>Another Better Network Toolbox</strong> — 가볍고 고성능인 크로스 플랫폼 Mihomo 네트워크 라우팅 및 DNS 디버깅 도구</p>

<p>
  <a href="https://github.com/appshubcc/Bettbox/releases/latest"><img src="https://img.shields.io/github/v/release/appshubcc/Bettbox?style=flat-square&label=Release&labelColor=1f2328&color=238636" alt="Latest Release" /></a>
  <a href="https://github.com/MetaCubeX/mihomo/releases/latest"><img src="https://img.shields.io/github/v/release/MetaCubeX/mihomo?style=flat-square&label=Mihomo&labelColor=1f2328&color=6e40c9" alt="Mihomo Core" /></a>
  <a href="https://signpath.org/projects/bettbox/"><img src="https://img.shields.io/badge/Signing-SignPath-0969da?style=flat-square&labelColor=1f2328" alt="SignPath Code Signing" /></a>
  <a href="https://t.me/bettbox_chat"><img src="https://img.shields.io/badge/Telegram-Chat-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Chat" /></a>
  <a href="https://t.me/appshub_channel"><img src="https://img.shields.io/badge/Telegram-Channel-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Channel" /></a>
</p>

<p>
  <a href="#features">주요 기능</a> &nbsp;·&nbsp;
  <a href="#download">다운로드</a> &nbsp;·&nbsp;
  <a href="#faq">자주 묻는 질문</a> &nbsp;·&nbsp;
  <a href="#developer-guide">개발자 가이드</a> &nbsp;·&nbsp;
  <a href="#support-and-recommendations">후원 및 추천</a> &nbsp;·&nbsp;
  <a href="#acknowledgments">감사의 글</a>
</p>

<p>
  <sub>
    <a href="../README.md">简体中文</a> &nbsp;/&nbsp;
    <a href="README_en.md">English</a> &nbsp;/&nbsp;
    <a href="README_ru.md">Русский</a> &nbsp;/&nbsp;
    <a href="README_fa.md">فارسی</a> &nbsp;/&nbsp;
    <a href="README_ja.md">日本語</a> &nbsp;/&nbsp;
    <strong>한국어</strong>
  </sub>
</p>

<br />

<img src="../snapshots/home.jpg" alt="Bettbox 데스크톱 및 모바일 미리보기" width="100%" />

</div>

<br />

<a id="features"></a>
## 주요 기능

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>안정적인 성능과 즉시 사용 경험</strong></p>
      <ul>
        <li>완성도 높은 독자 데스크톱 사전 권한 처리, TUN 안정성 및 관리형 라우팅 모드로 설치 직후 바로 사용 가능</li>
        <li>메모리와 전력 소비를 깊이 최적화: 모바일은 고효율 단일 프로세스 아키텍처, Doze 절전 및 스마트 자동 시작/중지 지원, 데스크톱은 낮은 상주 점유율 유지</li>
        <li>설정 파싱과 검증을 코어에 직접 연동해 UI를 차단하지 않으며, 극한 네트워크 경계 내결함성과 이중 검증으로 장기 안정 실행 보장</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>다중 기기 동기화 및 폭넓은 커스터마이징</strong></p>
      <ul>
        <li>WebDAV 다중 기기 암호화 백업 동기화, 구독 병합 및 시각적 파라미터·규칙 편집을 지원하며 변경 사항 즉시 반영</li>
        <li>자유롭게 조합되는 모듈형 홈 위젯, 전 플랫폼 데스크톱 트레이 프록시 그룹 제어 및 전역 단축키</li>
        <li>Material 3 다이나믹 컬러, 퓨어 블랙 모드, 커스텀 배경화면/아이콘/제목, 다양한 속도 테스트 애니메이션 지원</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <p><strong>올인원 도구 및 스크립트 확장</strong></p>
      <ul>
        <li>최초의 독자 규칙 조회를 내장하고 속도 측정, DNS 추적, 경로 진단, STUN/NAT 확인, iPerf3 등을 제공</li>
        <li>Rust 기반 고성능 <code>Code_forge</code> 편집기와 고성능 스크립트 엔진 통합으로 대용량 설정 파일도 매끄럽게 처리</li>
        <li>최초로 외부 JavaScript 오버라이드 스크립트의 <a href="#script-ui">그래픽 UI 스위치 자동 연동</a>을 지원해 고급 커스터마이징과 일상 사용을 모두 충족</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>플랫폼 생태계 및 검증된 보안</strong></p>
      <ul>
        <li>데스크톱 네이티브 ARM64 지원, 구형 CPU용 <code>Compatible</code> 호환 빌드 유지, Android TV 대화면 및 QR 코드 가져오기 완벽 지원</li>
        <li>Mihomo 업스트림 코어 추적 및 Age 암호화 설정 보호 지원; 모든 플랫폼에서 최소 권한 요청, 광고 없음, 백그라운드 데이터 수집 없음</li>
        <li>공개 감사 가능한 GitHub CI/CD 자동 빌드, <a href="https://signpath.org/projects/bettbox/">SignPath</a> 오픈소스 보안 심사 통과, Windows 디지털 서명 인증 제공</li>
      </ul>
    </td>
  </tr>
</table>

<br />

<a id="download"></a>
## 설치 및 다운로드

**[GitHub Releases](https://github.com/appshubcc/Bettbox/releases/latest)** 에서 사용 중인 플랫폼에 맞는 최신 설치 패키지를 다운로드하세요:

| 플랫폼 | 최소 시스템 요구사항 | 지원 아키텍처 / 버전 | 비고 |
| :--- | :--- | :--- | :--- |
| **Windows** | Windows 8.1+ | `x64` / `arm64` | SignPath OV 코드 서명, 설치 프로그램 권한 자동 처리 |
| **macOS** | macOS 12.0+ | `Apple Silicon` / `Intel` | `.dmg` 디스크 이미지 설치 |
| **Linux** | Kernel 5.4+ | `x64` / `arm64` | 표준 빌드 및 구형 CPU용 `Compatible` 호환 빌드 |
| **Android** | Android 7.0+ | `ARMv8` / `ARMv7` / `x86_64` / `Universal` | 최신 기기는 `ARMv8` 권장 |
| **Android TV** | Android 7.0+ | `ARMv8` / `ARMv7` (32비트) | TV 리모컨 내비게이션 완벽 지원 |
| **HarmonyOS NEXT** | — | Android APK | [Droiton](https://harmonyos.cool/android-app) 을 통해 안정적으로 실행 |

**Arch Linux (커뮤니티 유지 AUR)**

```bash
# 표준 버전 (관리자: lyj404 / https://github.com/lyj404/bettbox-aur)
yay -S bettbox-bin              # 또는 paru -S bettbox-bin

# AMD64-v1 호환 버전 (관리자: VillagerTom / https://github.com/VillagerTom)
yay -S bettbox-compatible-bin   # 또는 paru -S bettbox-compatible-bin
```

<br />

<a id="faq"></a>
## 자주 묻는 질문

<details>
<summary><strong>구형 하드웨어 호환 버전 및 Android 실행 환경 안내</strong></summary>
<br />

- **Android**: Android 7.0 이상이 필요하며, 시스템에 의해 종료되지 않도록 충분한 백그라운드 실행 권한을 허용해 주세요
- **구형 데스크톱 CPU**: 최신 명령어 세트를 지원하지 않는 구형 CPU는 해당 아키텍처의 `Compatible` 호환 버전을 선택하세요
- **보안 및 개인정보**: 전체 과정이 오픈소스로 투명하게 공개되며 CI/CD 자동 빌드 및 SignPath Foundation 심사·서명을 거쳤고, 사용자 데이터를 전혀 수집하지 않습니다

</details>

<details>
<summary><strong>데스크톱 권한 및 TUN 가상 네트워크 인터페이스</strong></summary>
<br />

- **Windows**: 설치 프로그램이 관리자 권한을 자동 처리하므로 일상 사용 시 별도 재인증이 필요 없습니다
- **macOS / Linux**: TUN 가상 인터페이스를 활성화할 때 시스템 팝업에 암호를 입력해 권한을 승인해 주세요
- **문제 해결**: 오류가 발생하면 다른 프록시 프로그램과의 포트 충돌 여부를 먼저 확인하고, Debug 로그를 첨부해 Issue를 등록해 주세요

</details>

<details>
<summary><strong>macOS 최초 실행 시 보안 차단 해결 방법</strong></summary>
<br />

칩 아키텍처(Intel / Apple Silicon)에 맞는 `.dmg` 파일을 다운로드해 Bettbox를 `응용 프로그램 (Applications)` 폴더로 드래그하세요

[현재 Apple 상업용 개발자 인증서를 구매하지 않았기 때문에](https://support.apple.com/en-us/102445), 최초 실행 시 아래 방법 중 하나를 사용해 주세요:

1. **권장**: `Finder → 응용 프로그램`에서 **Bettbox를 우클릭 → 열기** 선택 후 팝업에서 다시 「열기」 클릭
2. **대안**: 차단된 경우 `시스템 설정 → 개인정보 보호 및 보안`에서 Bettbox를 찾아 「확인 없이 열기」 클릭

최초 TUN 활성화 시 시스템 암호를 입력해 가상 네트워크 생성을 허용해 주세요

</details>

<details>
<summary><strong>구독 가져오기 실패 및 노드 오류 점검</strong></summary>
<br />

- 가져오기에 실패하면 먼저 서비스 제공자 대시보드에서 구독 링크를 재설정한 뒤 다시 시도해 주세요
- 문제가 계속되면 제공자에게 노드 형식을 확인하고, 클라이언트 문제인 경우 언제든 Issue를 남겨 주세요

</details>

<br />

<a id="developer-guide"></a>
## 개발자 가이드

<details>
<summary><strong>소스에서 빌드하기 (Windows 기준)</strong></summary>
<br />

- **OS**: Windows 10 이상
- **필수 환경**: `Git`, `Visual Studio`, `Flutter 3.47.x`, `Golang`, `Inno Setup`, `Rust`

```bash
# 의존성 설치
flutter pub get

# Core만 빌드
dart .\setup.dart windows --arch amd64 --out core

# 전체 앱 빌드 (--compatible 추가 시 호환 버전 생성)
dart .\setup.dart windows --arch amd64 --out app --compatible
```

빌드 완료 후 결과물은 `dist/` 디렉터리에 생성됩니다

</details>

<a id="script-ui"></a>
<details>
<summary><strong>사용자 지정 오버라이드 스크립트 UI 연동</strong></summary>
<br />

Bettbox는 외부 JavaScript 오버라이드 스크립트를 내장 UI 스위치와 직접 연동할 수 있습니다. AIsouler의 [MyClash](https://github.com/AIsouler/MyClash)를 예로 들면 스크립트 첫 줄에 아래 선언을 추가하면 활성화됩니다:

```js
const Compatible_With_Bettbox = { ruleOptionsEnable: true };
```

정책 그룹 스위치와 기타 기능 스위치가 함께 있는 경우 `policyGroupOptions`로 정책 그룹 키를 선언할 수 있으며, 선언되지 않은 항목은 자동으로 「기타 설정」 하위 메뉴로 분류됩니다 (미선언 또는 불일치 시 모든 스위치가 평면 표시됨):

```js
const Compatible_With_Bettbox = {
  ruleOptionsEnable: true,
  // ruleOptionsEnable에 정의된 키 이름과 정확히 일치해야 합니다
  policyGroupOptions: ['🚀 节点选择', '🛑 广告拦截'],
};
```

병합 구독에서는 스크립트가 구성원마다 한 번씩 실행됩니다. 다음 정보로 구성원을 구분할 수 있습니다:

- `main(config, profileName)`: 두 번째 인수는 현재 구독의 이름이며, 노드 접두사를 직접 변경한 구성원은 접두사가 전달됩니다
- `BettboxContext`: 병합 구독의 모든 구성원을 담은 전역 변수로, 스위치를 읽을 때와 스크립트를 실행할 때 모두 사용할 수 있습니다. 일반 구독에서는 구성원 목록이 비어 있고 이전 버전에는 이 변수가 없으므로 먼저 확인하세요

다음 예시는 구성원마다 스위치를 하나씩 만들고 구성원을 추가하거나 삭제하면 자동으로 갱신됩니다:

```js
const ruleOptionsEnable = { 홍콩: true };

if (typeof BettboxContext !== 'undefined') {
  // prefix는 노드 접두사를 직접 변경한 경우에만 값이 있으며, prefix || name은 profileName과 같습니다
  for (const { prefix, name } of BettboxContext.members) {
    ruleOptionsEnable[`Airport ${prefix || name}`] = true;
  }
}

function main(config, profileName) {
  if (ruleOptionsEnable[`Airport ${profileName}`]) {
    // 여기에서 이 구성원의 정책 그룹을 생성합니다
  }
  return config;
}
```

</details>

<br />

<a id="support-and-recommendations"></a>
## 후원 및 추천

### 추천 서비스

<table>
  <tbody>
    <tr>
      <td width="170" align="center" valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX">
          <img src="https://raw.githubusercontent.com/sub-store-org/Sub-Store/master/assets/banners/MaruCode.jpg" alt="MaruCode" width="150" />
        </a>
      </td>
      <td valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX"><strong>MaruCode</strong></a> — 자체 운영 계정 풀, 충전 마케팅 없이 사용한 만큼 결제하는 API 서비스. <strong>3,000명 규모 커뮤니티 운영, Codex (6.2 Astra Sol), Claude (Fable 5.2 Opus5.5), GPT Image 2.6 등 주요 모델 제공</strong>, WebSocket 지원 및 투명한 요금제(Codex 0.04x, Claude 0.25x). <a href="https://api.muteki.site/register?aff=BETTBOX">신규 가입</a>
      </td>
    </tr>
  </tbody>
</table>

| 회선 유형 | 추천 서비스 | 특징 / 혜택 |
| :--- | :--- | :--- |
| **IEPL 전용선** | [BBXY](https://www.bbxy01.net/v2/register?code=bettbox68) | 전용 32% 할인 코드: `bettbox68` ([상세 안내](https://t.me/appshub_channel/381)) |
| **해외 중계** | [Baoyun](https://xn--9kqw13a.com) | ¥4 / 200GB부터 · 분기 ¥19 / 500GB · 일회성 트래픽 팩 지원 |
| **해외 중계** | [Jiuyun](https://xn--sjque.com) | ¥6 / 150GB부터 · ¥9 / 300GB부터 · 분기 ¥18 / 200GB |
| **저가 직결** | [Liangxinyun](https://xn--9kqz23b19z.com/#/register?code=VTnrQYAj) · [Chuixueyun](https://xn--9kqs1lo79d.com/#/register?code=skKMTab7) · [Yifen](https://xn--4gqx1hgtfdmt.com/#/register?code=AuCiXprV) | 최저 ¥2 / 100GB부터, 예비용으로 적합 |

> [!NOTE]
> 위 링크는 개인 사용 경험 또는 Telegram 커뮤니티 논의를 바탕으로 한 제휴(AFF) 링크이며(구매 시 개발자에게 소정의 수수료가 지급될 수 있음), 제3자 서비스에 대한 보증을 의미하지 않으므로 직접 검토 후 선택해 주세요

### 개발 후원

이 프로젝트가 도움이 되셨다면 위 추천 링크 또는 아래 암호화폐 주소로 지속적인 개발을 후원해 주실 수 있습니다:

| 네트워크 | 주소 |
| :--- | :--- |
| **BNB Chain (BEP-20) / ETH (ERC-20) / Polygon** | `0xF8B1B39431013359D83F38a4e403087624618E67` |
| **TRON (TRC-20)** | `TCkTtZfF2WrciZLaJj3e1aqrh3zdTnCkDa` |
| **Bitcoin** | `bc1qu950cl6035qvllmzk6cfw3l30j2lg3cq9n6g6h` |

<br />

<a id="acknowledgments"></a>
## 감사의 글

<table>
  <tr>
    <td valign="middle"><img alt="SignPath" src="https://signpath.org/assets/favicon-50x50.png" width="32" /></td>
    <td valign="middle">Free code signing on Windows provided by <a href="https://signpath.io">SignPath.io</a>, certificate by <a href="https://signpath.org/">SignPath Foundation</a>.</td>
  </tr>
</table>

- **[FlClash](https://github.com/chen08209/FlClash)**: 이 프로젝트는 훌륭한 오픈소스 프로젝트 FlClash에서 출발했으며, 원작자의 선구적인 기여에 깊은 경의를 표합니다
- **[Mihomo](https://github.com/MetaCubeX/mihomo)**: 강력하고 유연한 프록시 코어
- **[Contributors](https://github.com/appshubcc/Bettbox/graphs/contributors)**: 코드 기여, 버그 제보, 커뮤니티 발전에 함께해 주신 모든 분들께 감사드립니다

또한 다음 오픈소스 프로젝트들의 영감과 참고에 감사드립니다: [Zashboard](https://github.com/Zephyruso/zashboard), [CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid), [Sparkle](https://github.com/xishang0128/sparkle), [SFA](https://github.com/SagerNet/sing-box-for-android), [HUSI](https://github.com/xchacha20-poly1305/husi), [V2rayN](https://github.com/2dust/v2rayN), [Bett-rules](https://github.com/appshubcc/bett-rules)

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

## 라이선스

이 프로젝트는 [GPL-3.0 License](../LICENSE) 라이선스를 따릅니다
