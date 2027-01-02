<div align="center">

<h1>Bettbox</h1>

<p><strong>Another Better Network Toolbox</strong> — лёгкий и высокопроизводительный кроссплатформенный инструмент маршрутизации и отладки DNS на базе Mihomo</p>

<p>
  <a href="https://github.com/appshubcc/Bettbox/releases/latest"><img src="https://img.shields.io/github/v/release/appshubcc/Bettbox?style=flat-square&label=Release&labelColor=1f2328&color=238636" alt="Latest Release" /></a>
  <a href="https://github.com/MetaCubeX/mihomo/releases/latest"><img src="https://img.shields.io/github/v/release/MetaCubeX/mihomo?style=flat-square&label=Mihomo&labelColor=1f2328&color=6e40c9" alt="Mihomo Core" /></a>
  <a href="https://signpath.org/projects/bettbox/"><img src="https://img.shields.io/badge/Signing-SignPath-0969da?style=flat-square&labelColor=1f2328" alt="SignPath Code Signing" /></a>
  <a href="https://t.me/bettbox_chat"><img src="https://img.shields.io/badge/Telegram-Chat-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Chat" /></a>
  <a href="https://t.me/appshub_channel"><img src="https://img.shields.io/badge/Telegram-Channel-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Channel" /></a>
</p>

<p>
  <a href="#features">Возможности</a> &nbsp;·&nbsp;
  <a href="#download">Скачать</a> &nbsp;·&nbsp;
  <a href="#faq">FAQ</a> &nbsp;·&nbsp;
  <a href="#developer-guide">Для разработчиков</a> &nbsp;·&nbsp;
  <a href="#support-and-recommendations">Поддержка</a> &nbsp;·&nbsp;
  <a href="#acknowledgments">Благодарности</a>
</p>

<p>
  <sub>
    <a href="../README.md">简体中文</a> &nbsp;/&nbsp;
    <a href="README_en.md">English</a> &nbsp;/&nbsp;
    <strong>Русский</strong> &nbsp;/&nbsp;
    <a href="README_fa.md">فارسی</a> &nbsp;/&nbsp;
    <a href="README_ja.md">日本語</a> &nbsp;/&nbsp;
    <a href="README_ko.md">한국어</a>
  </sub>
</p>

<br />

<img src="../snapshots/home.jpg" alt="Интерфейс Bettbox на ПК и мобильных устройствах" width="100%" />

</div>

<br />

<a id="features"></a>
## Основные возможности

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>Стабильная производительность и готовность из коробки</strong></p>
      <ul>
        <li>Эксклюзивная предустановленная настройка прав на ПК, высокая стабильность TUN и управляемый режим маршрутизации — готово к работе сразу после установки</li>
        <li>Глубокая оптимизация памяти и энергопотребления: эффективная однопроцессная архитектура на мобильных, режим Doze и умный автозапуск/остановка; низкое фоновое потребление на ПК</li>
        <li>Парсинг и проверка конфигураций напрямую в ядре без блокировки интерфейса; устойчивость к экстремальным сетевым условиям и двойная проверка для долгой стабильной работы</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>Синхронизация и гибкая настройка</strong></p>
      <ul>
        <li>Зашифрованное резервное копирование и синхронизация между устройствами через WebDAV, объединение подписок и визуальное редактирование параметров и правил с мгновенным применением</li>
        <li>Динамически компонуемые модульные виджеты главной страницы, управление группами прокси из системного трея на всех платформах и глобальные горячие клавиши</li>
        <li>Динамические цвета Material 3, чисто-чёрная тема, пользовательские обои, иконки и заголовки, а также множество анимаций теста скорости</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <p><strong>Универсальные инструменты и скрипты</strong></p>
      <ul>
        <li>Впервые встроенный эксклюзивный поиск правил, спидтест, трассировка DNS, диагностика маршрутов, проверка STUN/NAT, iPerf3 и многое другое</li>
        <li>Высокопроизводительный редактор <code>Code_forge</code> и высокопроизводительный движок скриптов на Rust для плавной работы с крупными конфигурациями</li>
        <li>Впервые реализована автоматическая <a href="#script-ui">привязка внешних JavaScript-скриптов переопределения к графическим переключателям UI</a> — баланс продвинутой настройки и повседневного удобства</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <p><strong>Экосистема платформ и проверяемая безопасность</strong></p>
      <ul>
        <li>Нативная поддержка ARM64 на ПК, сборки <code>Compatible</code> для старых процессоров, полная адаптация под Android TV с импортом по QR-коду</li>
        <li>Актуальная ветка ядра Mihomo, поддержка Age-шифрования конфигураций; минимальные разрешения на всех платформах, без рекламы и без фонового сбора данных</li>
        <li>Открытые проверяемые автоматические сборки GitHub CI/CD, аудит безопасности <a href="https://signpath.org/projects/bettbox/">SignPath</a> и цифровая подпись для Windows</li>
      </ul>
    </td>
  </tr>
</table>

<br />

<a id="download"></a>
## Установка и загрузка

Скачайте актуальный установочный пакет для вашей платформы на странице **[GitHub Releases](https://github.com/appshubcc/Bettbox/releases/latest)**:

| Платформа | Минимальные требования | Архитектуры / Версии | Примечание |
| :--- | :--- | :--- | :--- |
| **Windows** | Windows 8.1+ | `x64` / `arm64` | OV-подпись SignPath, встроенная настройка прав |
| **macOS** | macOS 12.0+ | `Apple Silicon` / `Intel` | Установочный образ `.dmg` |
| **Linux** | Kernel 5.4+ | `x64` / `arm64` | Стандартная сборка и `Compatible` для старых CPU |
| **Android** | Android 7.0+ | `ARMv8` / `ARMv7` / `x86_64` / `Universal` | Для современных устройств рекомендуется `ARMv8` |
| **Android TV** | Android 7.0+ | `ARMv8` / `ARMv7` (32-bit) | Полная адаптация под пульт и большой экран |
| **HarmonyOS NEXT** | — | Android APK | Стабильно работает через [Droiton](https://harmonyos.cool/android-app) |

**Arch Linux (AUR от сообщества)**

```bash
# Стандартная версия (мейнтейнер lyj404: https://github.com/lyj404/bettbox-aur)
yay -S bettbox-bin              # или paru -S bettbox-bin

# Версия AMD64-v1 Compatible (мейнтейнер VillagerTom: https://github.com/VillagerTom)
yay -S bettbox-compatible-bin   # или paru -S bettbox-compatible-bin
```

<br />

<a id="faq"></a>
## Часто задаваемые вопросы

<details>
<summary><strong>Сборки для старого оборудования и требования Android</strong></summary>
<br />

- **Android**: требуется Android 7.0+ — убедитесь, что приложению выданы необходимые права на работу в фоне
- **Старые ПК**: если процессор не поддерживает современные наборы инструкций, выберите соответствующую сборку `Compatible`
- **Безопасность и приватность**: исходный код полностью открыт, сборки выполняются автоматически в CI/CD, проверены и подписаны SignPath Foundation, телеметрия отсутствует

</details>

<details>
<summary><strong>Права на ПК и виртуальный интерфейс TUN</strong></summary>
<br />

- **Windows**: установщик автоматически настраивает права администратора — повторная авторизация при обычной работе не требуется
- **macOS / Linux**: при включении режима TUN введите системный пароль в диалоговом окне для выдачи прав
- **Диагностика**: при ошибках убедитесь, что другие прокси-клиенты не занимают те же порты, и приложите Debug-логи при создании Issue

</details>

<details>
<summary><strong>Предупреждение безопасности при первом запуске на macOS</strong></summary>
<br />

Скачайте `.dmg` для вашей архитектуры (Intel / Apple Silicon) и перетащите Bettbox в папку `Программы (Applications)`

Поскольку [коммерческий сертификат Apple Developer пока не приобретён](https://support.apple.com/en-us/102445), для первого запуска используйте один из способов:

1. **Рекомендуется**: откройте `Finder → Программы`, нажмите **правой кнопкой мыши по Bettbox → Открыть** и подтвердите запуск в окне
2. **Альтернатива**: при блокировке перейдите в `Системные настройки → Конфиденциальность и безопасность`, найдите Bettbox и нажмите **Открыть всё равно**

При первом включении TUN введите пароль системы для создания виртуального сетевого интерфейса

</details>

<details>
<summary><strong>Ошибки импорта подписки и диагностика узлов</strong></summary>
<br />

- При сбое импорта сначала попробуйте сбросить ссылку подписки в личном кабинете провайдера
- Если проблема сохраняется, проверьте формат конфигурации у провайдера; если это ошибка клиента — смело открывайте Issue

</details>

<br />

<a id="developer-guide"></a>
## Для разработчиков

<details>
<summary><strong>Сборка из исходного кода (на примере Windows)</strong></summary>
<br />

- **ОС**: Windows 10 и выше
- **Зависимости**: `Git`, `Visual Studio`, `Flutter 3.47.x`, `Golang`, `Inno Setup`, `Rust`

```bash
# Установка зависимостей
flutter pub get

# Сборка только ядра Core
dart .\setup.dart windows --arch amd64 --out core

# Полная сборка приложения (--compatible для старых CPU)
dart .\setup.dart windows --arch amd64 --out app --compatible
```

Готовые артефакты сборки сохраняются в каталоге `dist/`

</details>

<a id="script-ui"></a>
<details>
<summary><strong>Интеграция пользовательских скриптов переопределения с UI</strong></summary>
<br />

Bettbox позволяет автоматически связывать внешние JavaScript-скрипты с графическими переключателями. На примере [MyClash](https://github.com/AIsouler/MyClash) от AIsouler добавьте в первую строку скрипта:

```js
const Compatible_With_Bettbox = { ruleOptionsEnable: true };
```

Если скрипт содержит переключатели как для политик/групп, так и для прочих опций, укажите имена групп в `policyGroupOptions`; остальные переключатели будут автоматически вынесены в подменю «Другие настройки» (если поле не задано или имена не совпадают, все переключатели отображаются общим списком):

```js
const Compatible_With_Bettbox = {
  ruleOptionsEnable: true,
  // Имена должны точно совпадать с ключами в ruleOptionsEnable
  policyGroupOptions: ['🚀 节点选择', '🛑 广告拦截'],
};
```

Для объединённой подписки скрипт выполняется отдельно для каждого участника. Различать их помогают:

- `main(config, profileName)`: второй аргумент — название текущей подписки или префикс узлов, если вы его изменили
- `BettboxContext`: глобальная переменная со всеми участниками объединённой подписки; доступна и при чтении переключателей, и при выполнении скрипта. Для обычной подписки список пуст, а в старых версиях переменной нет, поэтому сначала проверьте её наличие

В этом примере для каждого участника создаётся переключатель, а список обновляется при добавлении и удалении участников:

```js
const ruleOptionsEnable = { Гонконг: true };

if (typeof BettboxContext !== 'undefined') {
  // prefix задан, только если вы изменили префикс узлов; prefix || name совпадает с profileName
  for (const { prefix, name } of BettboxContext.members) {
    ruleOptionsEnable[`Airport ${prefix || name}`] = true;
  }
}

function main(config, profileName) {
  if (ruleOptionsEnable[`Airport ${profileName}`]) {
    // Здесь создайте группы политик для этого участника
  }
  return config;
}
```

</details>

<br />

<a id="support-and-recommendations"></a>
## Поддержка и рекомендации

### Рекомендуемые сервисы

<table>
  <tbody>
    <tr>
      <td width="170" align="center" valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX">
          <img src="https://raw.githubusercontent.com/sub-store-org/Sub-Store/master/assets/banners/MaruCode.jpg" alt="MaruCode" width="150" />
        </a>
      </td>
      <td valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX"><strong>MaruCode</strong></a> — собственный пул API без маркетинговых схем пополнения (оплата по факту использования). <strong>Сообщество 3K+ пользователей, доступ к Codex (6.2 Astra Sol), Claude (Fable 5.2 Opus5.5), GPT Image 2.6 и другим моделям</strong>, поддержка WebSocket и прозрачные тарифы (Codex 0.04x, Claude 0.25x). <a href="https://api.muteki.site/register?aff=BETTBOX">Регистрация</a>
      </td>
    </tr>
  </tbody>
</table>

| Тип | Сервис | Особенности / Бонусы |
| :--- | :--- | :--- |
| **IEPL** | [BBXY](https://www.bbxy01.net/v2/register?code=bettbox68) | Промокод на скидку 32%: `bettbox68` ([подробнее](https://t.me/appshub_channel/381)) |
| **Зарубежный транзит** | [Baoyun](https://xn--9kqw13a.com) | От ¥4 за 200 ГБ · квартал ¥19 за 500 ГБ · разовые пакеты трафика |
| **Зарубежный транзит** | [Jiuyun](https://xn--sjque.com) | От ¥6 за 150 ГБ · ¥9 за 300 ГБ · квартал ¥18 за 200 ГБ |
| **Бюджетный прямой** | [Liangxinyun](https://xn--9kqz23b19z.com/#/register?code=VTnrQYAj) · [Chuixueyun](https://xn--9kqs1lo79d.com/#/register?code=skKMTab7) · [Yifen](https://xn--4gqx1hgtfdmt.com/#/register?code=AuCiXprV) | От ¥2 за 100 ГБ, удобно в качестве резервного канала |

> [!NOTE]
> Ссылки выше основаны на личном опыте и обсуждениях в Telegram-сообществе и являются партнёрскими (разработчик может получить небольшую комиссию). Они не являются гарантией качества услуг — выбирайте осознанно

### Спонсорская поддержка

Если проект оказался вам полезен, вы можете поддержать разработку по ссылкам выше или криптовалютой:

| Сеть | Адрес |
| :--- | :--- |
| **BNB Chain (BEP-20) / ETH (ERC-20) / Polygon** | `0xF8B1B39431013359D83F38a4e403087624618E67` |
| **TRON (TRC-20)** | `TCkTtZfF2WrciZLaJj3e1aqrh3zdTnCkDa` |
| **Bitcoin** | `bc1qu950cl6035qvllmzk6cfw3l30j2lg3cq9n6g6h` |

<br />

<a id="acknowledgments"></a>
## Благодарности

<table>
  <tr>
    <td valign="middle"><img alt="SignPath" src="https://signpath.org/assets/favicon-50x50.png" width="32" /></td>
    <td valign="middle">Free code signing on Windows provided by <a href="https://signpath.io">SignPath.io</a>, certificate by <a href="https://signpath.org/">SignPath Foundation</a>.</td>
  </tr>
</table>

- **[FlClash](https://github.com/chen08209/FlClash)**: проект вырос из замечательного FlClash — искренняя благодарность автору за новаторскую работу
- **[Mihomo](https://github.com/MetaCubeX/mihomo)**: мощное и гибкое ядро
- **[Contributors](https://github.com/appshubcc/Bettbox/graphs/contributors)**: спасибо всем, кто вносит вклад в код, сообщает об ошибках и развивает сообщество

Также благодарим за вдохновение следующие проекты с открытым исходным кодом: [Zashboard](https://github.com/Zephyruso/zashboard), [CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid), [Sparkle](https://github.com/xishang0128/sparkle), [SFA](https://github.com/SagerNet/sing-box-for-android), [HUSI](https://github.com/xchacha20-poly1305/husi), [V2rayN](https://github.com/2dust/v2rayN), [Bett-rules](https://github.com/appshubcc/bett-rules)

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

## Лицензия

Проект распространяется под лицензией [GPL-3.0 License](../LICENSE)
