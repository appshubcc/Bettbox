<div align="center">

<h1>Bettbox</h1>

<p><strong>Another Better Network Toolbox</strong> — ابزار سبک و پرسرعت چندسکویی مسیریابی شبکه و اشکال‌زدایی DNS مبتنی بر Mihomo</p>

<p>
  <a href="https://github.com/appshubcc/Bettbox/releases/latest"><img src="https://img.shields.io/github/v/release/appshubcc/Bettbox?style=flat-square&label=Release&labelColor=1f2328&color=238636" alt="Latest Release" /></a>
  <a href="https://github.com/MetaCubeX/mihomo/releases/latest"><img src="https://img.shields.io/github/v/release/MetaCubeX/mihomo?style=flat-square&label=Mihomo&labelColor=1f2328&color=6e40c9" alt="Mihomo Core" /></a>
  <a href="https://signpath.org/projects/bettbox/"><img src="https://img.shields.io/badge/Signing-SignPath-0969da?style=flat-square&labelColor=1f2328" alt="SignPath Code Signing" /></a>
  <a href="https://t.me/bettbox_chat"><img src="https://img.shields.io/badge/Telegram-Chat-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Chat" /></a>
  <a href="https://t.me/appshub_channel"><img src="https://img.shields.io/badge/Telegram-Channel-26A5E4?style=flat-square&labelColor=1f2328&logo=telegram&logoColor=white" alt="Telegram Channel" /></a>
</p>

<p>
  <a href="#features">ویژگی‌ها</a> &nbsp;·&nbsp;
  <a href="#download">دانلود</a> &nbsp;·&nbsp;
  <a href="#faq">پرسش‌های متداول</a> &nbsp;·&nbsp;
  <a href="#developer-guide">راهنمای توسعه‌دهندگان</a> &nbsp;·&nbsp;
  <a href="#support-and-recommendations">حمایت و پیشنهادها</a> &nbsp;·&nbsp;
  <a href="#acknowledgments">قدردانی</a>
</p>

<p>
  <sub>
    <a href="../README.md">简体中文</a> &nbsp;/&nbsp;
    <a href="README_en.md">English</a> &nbsp;/&nbsp;
    <a href="README_ru.md">Русский</a> &nbsp;/&nbsp;
    <strong>فارسی</strong> &nbsp;/&nbsp;
    <a href="README_ja.md">日本語</a> &nbsp;/&nbsp;
    <a href="README_ko.md">한국어</a>
  </sub>
</p>

<br />

<img src="../snapshots/home.jpg" alt="پیش‌نمایش Bettbox در دسکتاپ و موبایل" width="100%" />

</div>

<br />

<a id="features"></a>
## ویژگی‌های کلیدی

<table>
  <tr>
    <td width="50%" valign="top" dir="rtl">
      <p><strong>عملکرد پایدار و آماده استفاده</strong></p>
      <ul>
        <li>مدیریت اختصاصی و از پیش تنظیم‌شده مجوزهای دسکتاپ، پایداری بالای TUN و حالت مسیریابی مدیریت‌شده؛ بلافاصله پس از نصب آماده استفاده است</li>
        <li>بهینه‌سازی عمیق حافظه و مصرف باتری: معماری تک‌فرایندی کارآمد، سازگاری با Doze و شروع/توقف هوشمند در موبایل و مصرف پایین منابع در پس‌زمینه در دسکتاپ</li>
        <li>پردازش و اعتبارسنجی پیکربندی مستقیم در هسته بدون مسدود کردن رابط کاربری، همراه با تحمل خطا در شرایط سخت شبکه و اعتبارسنجی دوگانه برای اجرای پایدار طولانی‌مدت</li>
      </ul>
    </td>
    <td width="50%" valign="top" dir="rtl">
      <p><strong>همگام‌سازی چنددستگاهی و شخصی‌سازی کامل</strong></p>
      <ul>
        <li>پشتیبان‌گیری و همگام‌سازی رمزنگاری‌شده چنددستگاهی با WebDAV، ادغام اشتراک‌ها و ویرایش بصری پارامترها و قوانین با اعمال فوری</li>
        <li>ویجت‌های ماژولار صفحه اصلی با چیدمان پویا، کنترل گروه‌های پروکسی از سینی سیستم در همه سکوها و کلیدهای میانبر سراسری</li>
        <li>رنگ‌بندی پویا Material 3، حالت تمام‌مشکی، پس‌زمینه دلخواه، سفارشی‌سازی آیکون و عنوان و انیمیشن‌های متنوع تست سرعت</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top" dir="rtl">
      <p><strong>ابزارهای جامع و توسعه با اسکریپت</strong></p>
      <ul>
        <li>نخستین جست‌وجوی قوانین اختصاصی داخلی، تست سرعت، ردیابی DNS، عیب‌یابی مسیر، بررسی STUN/NAT، iPerf3 و موارد دیگر</li>
        <li>ویرایشگر پرسرعت <code>Code_forge</code> و موتور اسکریپت پرسرعت مبتنی بر Rust برای مدیریت روان فایل‌های پیکربندی حجیم</li>
        <li>نخستین پشتیبانی از <a href="#script-ui">اتصال خودکار اسکریپت‌های جاوااسکریپت خارجی به کلیدهای گرافیکی UI</a>؛ هم شخصی‌سازی پیشرفته و هم استفاده روزمره</li>
      </ul>
    </td>
    <td width="50%" valign="top" dir="rtl">
      <p><strong>اکوسیستم سکوها و امنیت قابل ممیزی</strong></p>
      <ul>
        <li>پشتیبانی بومی ARM64 در دسکتاپ، نسخه <code>Compatible</code> برای پردازنده‌های قدیمی‌تر و سازگاری کامل با Android TV همراه با ورود با کد QR</li>
        <li>همگام با شاخه اصلی هسته Mihomo و پشتیبانی از رمزنگاری Age؛ حداقل مجوزها در همه سکوها، بدون تبلیغات و بدون جمع‌آوری داده در پس‌زمینه</li>
        <li>ساخت تمام‌خودکار و قابل ممیزی در GitHub CI/CD، تأییدشده توسط <a href="https://signpath.org/projects/bettbox/">SignPath</a> و دارای امضای دیجیتال در ویندوز</li>
      </ul>
    </td>
  </tr>
</table>

<br />

<a id="download"></a>
## دانلود و نصب

آخرین نسخه مناسب سیستم‌عامل خود را از **[GitHub Releases](https://github.com/appshubcc/Bettbox/releases/latest)** دریافت کنید:

| پلتفرم | حداقل سیستم موردنیاز | معماری / نسخه | توضیحات |
| :--- | :--- | :--- | :--- |
| **Windows** | Windows 8.1+ | `x64` / `arm64` | امضای کد OV از SignPath، مدیریت خودکار دسترسی مدیر |
| **macOS** | macOS 12.0+ | `Apple Silicon` / `Intel` | فایل نصبی `.dmg` |
| **Linux** | Kernel 5.4+ | `x64` / `arm64` | نسخه استاندارد و `Compatible` برای CPUهای قدیمی |
| **Android** | Android 7.0+ | `ARMv8` / `ARMv7` / `x86_64` / `Universal` | برای دستگاه‌های جدید `ARMv8` پیشنهاد می‌شود |
| **Android TV** | Android 7.0+ | `ARMv8` / `ARMv7` (32-bit) | سازگار کامل با کنترل تلویزیون |
| **HarmonyOS NEXT** | — | فایل APK اندروید | اجرای پایدار از طریق [Droiton](https://harmonyos.cool/android-app) |

**Arch Linux (مخزن جامعه AUR)**

```bash
# نسخه استاندارد (نگهدارنده lyj404: https://github.com/lyj404/bettbox-aur)
yay -S bettbox-bin              # یا paru -S bettbox-bin

# نسخه سازگار AMD64-v1 (نگهدارنده VillagerTom: https://github.com/VillagerTom)
yay -S bettbox-compatible-bin   # یا paru -S bettbox-compatible-bin
```

<br />

<a id="faq"></a>
## پرسش‌های متداول

<details>
<summary><strong>نسخه‌های Compatible سخت‌افزار قدیمی و محیط اجرای اندروید</strong></summary>
<br />

- **Android**: نیازمند Android 7.0+ است؛ برای جلوگیری از بسته شدن در پس‌زمینه، مجوزهای پس‌زمینه کافی اعطا کنید
- **سخت‌افزار قدیمی دسکتاپ**: اگر پردازنده شما از دستورالعمل‌های جدیدتر پشتیبانی نمی‌کند، نسخه `Compatible` متناسب را دریافت کنید
- **امنیت و حریم خصوصی**: کاملاً متن‌باز و شفاف، ساخت خودکار در CI/CD و امضاشده توسط SignPath Foundation بدون هیچ‌گونه جمع‌آوری داده

</details>

<details>
<summary><strong>مجوزهای دسکتاپ و کارت شبکه مجازی TUN</strong></summary>
<br />

- **Windows**: نصاب مجوزهای مدیر را به‌طور خودکار تنظیم می‌کند و در استفاده روزمره نیازی به تأیید مجدد نیست
- **macOS / Linux**: هنگام فعال‌سازی حالت TUN، رمز عبور سیستم را در پنجره بازشده وارد کنید
- **رفع خطا**: در صورت بروز خطا، ابتدا از عدم تداخل پورت با سایر ابزارهای پراکسی مطمئن شوید و هنگام ثبت Issue لاگ Debug را ضمیمه کنید

</details>

<details>
<summary><strong>رفع مسدودیت امنیتی اولین اجرا در macOS</strong></summary>
<br />

فایل `.dmg` متناسب با پردازنده (Intel / Apple Silicon) را دانلود کرده و Bettbox را به پوشه `Applications` منتقل کنید

از آنجا که [گواهی تجاری توسعه‌دهنده اپل هنوز خریداری نشده است](https://support.apple.com/en-us/102445)، برای اجرای اول یکی از دو روش زیر را انجام دهید:

1. **پیشنهادی**: در `Finder → Applications` روی **Bettbox راست‌کلیک کرده و Open را بزنید** و در پنجره تأیید مجدداً **Open** را انتخاب کنید
2. **جایگزین**: در صورت مسدود شدن، به `System Settings → Privacy & Security` بروید و کنار Bettbox گزینه **Open Anyway** را بزنید

هنگام اولین فعال‌سازی TUN، رمز سیستم را برای ایجاد رابط شبکه مجازی وارد کنید

</details>

<details>
<summary><strong>خطا در وارد کردن اشتراک و عیب‌یابی نودها</strong></summary>
<br />

- در صورت خطا در وارد کردن، ابتدا لینک اشتراک را در پنل ارائه‌دهنده بازنشانی کرده و دوباره امتحان کنید
- در صورت ادامه مشکل، فرمت پیکربندی را با ارائه‌دهنده بررسی کنید و اگر مشکل از کلاینت بود، Issue ثبت کنید

</details>

<br />

<a id="developer-guide"></a>
## راهنمای توسعه‌دهندگان

<details>
<summary><strong>ساخت از سورس‌کد (نمونه Windows)</strong></summary>
<br />

- **سیستم‌عامل**: Windows 10 و بالاتر
- **پیش‌نیازها**: `Git`، `Visual Studio`، `Flutter 3.47.x`، `Golang`، `Inno Setup`، `Rust`

```bash
# دریافت وابستگی‌ها
flutter pub get

# ساخت تنها هسته Core
dart .\setup.dart windows --arch amd64 --out core

# ساخت برنامه کامل (افزودن --compatible برای نسخه سازگار)
dart .\setup.dart windows --arch amd64 --out app --compatible
```

خروجی نهایی در پوشه `dist/` ذخیره می‌شود

</details>

<a id="script-ui"></a>
<details>
<summary><strong>اتصال اسکریپت‌های سفارشی به رابط کاربری</strong></summary>
<br />

Bettbox از اتصال مستقیم اسکریپت‌های جاوااسکریپت به کلیدهای گرافیکی پشتیبانی می‌کند. برای نمونه مانند [MyClash](https://github.com/AIsouler/MyClash) از AIsouler، عبارت زیر را در ابتدای اسکریپت قرار دهید:

```js
const Compatible_With_Bettbox = { ruleOptionsEnable: true };
```

اگر کلیدها شامل گروه‌های سیاست و سایر گزینه‌ها هستند، نام گروه‌ها را با `policyGroupOptions` مشخص کنید تا بقیه گزینه‌ها به‌طور خودکار در زیرمنوی «تنظیمات دیگر» دسته‌بندی شوند:

```js
const Compatible_With_Bettbox = {
  ruleOptionsEnable: true,
  // باید دقیقاً با کلیدهای تعریف‌شده در ruleOptionsEnable مطابقت داشته باشد
  policyGroupOptions: ['🚀 节点选择', '🛑 广告拦截'],
};
```

در اشتراک ادغام‌شده، اسکریپت برای هر عضو یک بار اجرا می‌شود. برای تشخیص اعضا از موارد زیر استفاده کنید:

- `main(config, profileName)`: آرگومان دوم نام اشتراک فعلی است؛ اگر پیشوند گره را تغییر داده باشید، همان پیشوند ارسال می‌شود
- `BettboxContext`: متغیر سراسری شامل همه اعضای اشتراک ادغام‌شده که هم هنگام خواندن کلیدها و هم هنگام اجرای اسکریپت در دسترس است. در اشتراک معمولی فهرست اعضا خالی است و نسخه‌های قدیمی این متغیر را ندارند، پس ابتدا وجود آن را بررسی کنید

نمونه زیر برای هر عضو یک کلید می‌سازد و با افزودن یا حذف اعضا به‌طور خودکار به‌روز می‌شود:

```js
const ruleOptionsEnable = { 'Hong Kong': true };

if (typeof BettboxContext !== 'undefined') {
  // prefix فقط وقتی مقدار دارد که پیشوند گره را تغییر داده باشید؛ prefix || name با profileName برابر است
  for (const { prefix, name } of BettboxContext.members) {
    ruleOptionsEnable[`Airport ${prefix || name}`] = true;
  }
}

function main(config, profileName) {
  if (ruleOptionsEnable[`Airport ${profileName}`]) {
    // گروه‌های سیاست این عضو را اینجا بسازید
  }
  return config;
}
```

</details>

<br />

<a id="support-and-recommendations"></a>
## حمایت و پیشنهادها

### سرویس‌های پیشنهادی

<table>
  <tbody>
    <tr>
      <td width="170" align="center" valign="middle">
        <a href="https://api.muteki.site/register?aff=BETTBOX">
          <img src="https://raw.githubusercontent.com/sub-store-org/Sub-Store/master/assets/banners/MaruCode.jpg" alt="MaruCode" width="150" />
        </a>
      </td>
      <td valign="middle" dir="rtl">
        <a href="https://api.muteki.site/register?aff=BETTBOX"><strong>MaruCode</strong></a> — سرویس API با استخر اختصاصی و پرداخت به‌اندازه مصرف بدون ترفند شارژ. <strong>گروه کاربری 3K+ نفر، ارائه مدل‌های Codex (6.2 Astra Sol)، Claude (Fable 5.2 Opus5.5)، GPT Image 2.6 و غیره</strong> با پشتیبانی از WebSocket و تعرفه شفاف (Codex 0.04x، Claude 0.25x). <a href="https://api.muteki.site/register?aff=BETTBOX">ثبت‌نام</a>
      </td>
    </tr>
  </tbody>
</table>

| نوع | سرویس | ویژگی‌ها / تخفیف |
| :--- | :--- | :--- |
| **خط اختصاصی IEPL** | [BBXY](https://www.bbxy01.net/v2/register?code=bettbox68) | کد تخفیف ۳۲٪ اختصاصی: `bettbox68` ([جزئیات](https://t.me/appshub_channel/381)) |
| **رله خارجی** | [Baoyun](https://xn--9kqw13a.com) | شروع از ¥4 برای ۲۰۰ گیگ · فصلی ¥19 برای ۵۰۰ گیگ · بسته‌های یک‌باره |
| **رله خارجی** | [Jiuyun](https://xn--sjque.com) | شروع از ¥6 برای ۱۵۰ گیگ · ¥9 برای ۳۰۰ گیگ · فصلی ¥18 برای ۲۰۰ گیگ |
| **مستقیم اقتصادی** | [Liangxinyun](https://xn--9kqz23b19z.com/#/register?code=VTnrQYAj) · [Chuixueyun](https://xn--9kqs1lo79d.com/#/register?code=skKMTab7) · [Yifen](https://xn--4gqx1hgtfdmt.com/#/register?code=AuCiXprV) | شروع از ¥2 برای ۱۰۰ گیگ، مناسب به عنوان پشتیبان |

> [!NOTE]
> لینک‌های بالا بر اساس استفاده شخصی یا بحث‌های گروه تلگرام بوده و صرفاً لینک‌های همکاری در فروش (AFF) هستند؛ هیچ تعهد یا تضمینی نسبت به خدمات شخص ثالث وجود ندارد و انتخاب بر عهده کاربر است

### حمایت مالی از توسعه

اگر این پروژه برایتان مفید بوده است، می‌توانید از طریق لینک‌های بالا یا ارزهای دیجیتال زیر از ادامه توسعه حمایت کنید:

| شبکه | آدرس |
| :--- | :--- |
| **BNB Chain (BEP-20) / ETH (ERC-20) / Polygon** | `0xF8B1B39431013359D83F38a4e403087624618E67` |
| **TRON (TRC-20)** | `TCkTtZfF2WrciZLaJj3e1aqrh3zdTnCkDa` |
| **Bitcoin** | `bc1qu950cl6035qvllmzk6cfw3l30j2lg3cq9n6g6h` |

<br />

<a id="acknowledgments"></a>
## قدردانی

<table>
  <tr>
    <td valign="middle"><img alt="SignPath" src="https://signpath.org/assets/favicon-50x50.png" width="32" /></td>
    <td valign="middle">Free code signing on Windows provided by <a href="https://signpath.io">SignPath.io</a>, certificate by <a href="https://signpath.org/">SignPath Foundation</a>.</td>
  </tr>
</table>

- **[FlClash](https://github.com/chen08209/FlClash)**: این پروژه بر پایه پروژه ارزشمند FlClash شکل گرفته است؛ با احترام به تلاش‌های پیشگامانه نویسنده اصلی
- **[Mihomo](https://github.com/MetaCubeX/mihomo)**: هسته قدرتمند و منعطف
- **[Contributors](https://github.com/appshubcc/Bettbox/graphs/contributors)**: سپاس از تمام همراهانی که در کدنویسی، گزارش باگ و رشد جامعه مشارکت دارند

همچنین با قدردانی از الهام‌بخشی پروژه‌های متن‌باز: [Zashboard](https://github.com/Zephyruso/zashboard)، [CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid)، [Sparkle](https://github.com/xishang0128/sparkle)، [SFA](https://github.com/SagerNet/sing-box-for-android)، [HUSI](https://github.com/xchacha20-poly1305/husi)، [V2rayN](https://github.com/2dust/v2rayN)، [Bett-rules](https://github.com/appshubcc/bett-rules)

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

## مجوز انتشار

این پروژه تحت مجوز [GPL-3.0 License](../LICENSE) منتشر شده است
