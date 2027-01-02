// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fa locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'fa';

  static String m0(count, skipped) =>
      "${count} مورد افزوده می‌شود، ${skipped} مورد تکراری نادیده گرفته می‌شود";

  static String m1(count) => "${count} مورد افزوده می‌شود";

  static String m2(log) => "تحلیل گزارش Bettbox (Mihomo): ${log}";

  static String m3(error) => "پشتیبان‌گیری خودکار ناموفق بود: ${error}";

  static String m4(minutes) =>
      "فاصله بروزرسانی نمی‌تواند کمتر از ${minutes} دقیقه باشد";

  static String m5(count) => "${count} ناموفق";

  static String m6(message) => "آخرین ساخت ناموفق بود: ${message}";

  static String m7(count) => "حداکثر ${count} اشتراک را می‌توانید ادغام کنید";

  static String m8(count) => "${count} گره";

  static String m9(proxies, duplicates, time) =>
      "${proxies} گره · ${duplicates} مورد تکراری حذف شد · ${time}";

  static String m10(count) => "${count} پروفایل ادغام شد";

  static String m11(value) => "میانگین ${value}";

  static String m12(count) => "${Intl.plural(count, other: 'روز')}";

  static String m13(mode) =>
      "${Intl.select(mode, {'bars': 'ستون', 'other': 'نقطه'})}";

  static String m14(count, start, end) => "${count} آزمون · ${start} – ${end}";

  static String m15(size, count) =>
      "فضای اشغال‌شده ${size} · ${count} رکورد در این پروفایل";

  static String m16(count) => "${count} مورد انتخاب‌شده حذف شود؟";

  static String m17(count) => "${count} گره آن نیز حذف خواهد شد";

  static String m18(label) =>
      "این پروفایل بخشی از «${label}» است. با حذف آن، از اشتراک ادغام‌شده خارج می‌شود.";

  static String m19(label) => "آیا از حذف موارد انتخاب شده اطمینان دارید؟";

  static String m20(count) => "${count} قانون مسیریابی مرتبط نیز حذف خواهد شد";

  static String m21(label) => "آیا از حذف ${label} اطمینان دارید؟";

  static String m22(range) => "آدرس‌های مجازی ${range}";

  static String m23(domains) => "همیشه برای ${domains}";

  static String m24(code) => "وقتی نتیجه از ${code} نباشد استفاده می‌شود";

  static String m25(cidr) => "وقتی نتیجه در ${cidr} باشد استفاده می‌شود";

  static String m26(count) => "فهرست سیاه: ${count} مورد";

  static String m27(count) => "قوانین: ${count} مورد";

  static String m28(count) => "فهرست سفید: ${count} مورد";

  static String m29(ips) =>
      "اتصال مستقیماً از آدرس Hosts ${ips} استفاده می‌کند";

  static String m30(domain) => "نگاشت به ${domain}";

  static String m31(count) => "و ${count} مورد دیگر";

  static String m32(match) => "منطبق با ${match}";

  static String m33(reason) => "Fake-IP · ${reason}: IP واقعی برگردانده می‌شود";

  static String m34(reason, range) =>
      "Fake-IP · ${reason}: آدرس مجازی از ${range} برگردانده می‌شود";

  static String m35(ips) => "تطبیق با Hosts: ${ips} برگردانده می‌شود";

  static String m36(outbound) =>
      "خروجی نهایی «${outbound}»، گره دامنه را تفکیک می‌کند";

  static String m37(outbound) =>
      "خروجی نهایی «${outbound}»، گره مستقیماً به آدرس Hosts وصل می‌شود";

  static String m38(index) => "قانون ${index}";

  static String m39(label) => "${label} نمی‌تواند خالی باشد";

  static String m40(label) => "${label} از قبل وجود دارد";

  static String m41(name) => "پیشین ${name} وجود ندارد، اتصال مستقیم";

  static String m42(name) => "درباره ${name}";

  static String m43(count) => "${Intl.plural(count, other: '${count} بار')}";

  static String m44(count) => "${Intl.plural(count, other: 'ساعت')}";

  static String m45(count) => "${count} آیکون";

  static String m46(inbound, user) => "${inbound} (کاربر ${user})";

  static String m47(value) => "IP یا زیرشبکه معتبر نیست: ${value}";

  static String m48(score) =>
      "Scamalytics ترافیک وب این IP را مستقیماً مشاهده می‌کند. امتیاز ${score} نشان‌دهنده سهم ترافیک مشکوک به تقلب از آن است.";

  static String m49(score, isp) =>
      "Scamalytics ترافیک وب این IP را مستقیماً نمی‌بیند. امتیاز ${score} بر اساس ریسک کلی IPهای ${isp} تخمین زده شده است.";

  static String m50(code) => "سرور آزمون را رد کرد (خطای ${code})";

  static String m51(lost, total) => "${lost}/${total} بسته";

  static String m52(name) => "اسکن شد: ${name}";

  static String m53(value) => "${value} ثانیه";

  static String m54(port) => "در حال گوش دادن روی پورت ${port}";

  static String m55(count) => "${count} جریان";

  static String m56(count) => "${count}";

  static String m57(count) => "${count} بایت";

  static String m58(address) => "از ${address}";

  static String m59(count) =>
      "فقط ${count} مورد آخر نمایش داده می‌شود. برای دیدن همه، نتیجه را کپی کنید";

  static String m60(min, avg, max, jitter) =>
      "زمان رفت‌وبرگشت: کمینه ${min} / میانگین ${avg} / بیشینه ${max} / لرزش ${jitter} ms";

  static String m61(target) => "آمار Ping برای ${target}";

  static String m62(sent, received, lost, loss) =>
      "ارسال ${sent}، دریافت ${received}، از دست رفته ${lost} (${loss}٪ افت)";

  static String m63(level) =>
      "حالت ${level} برای اشکال‌زدایی شبکه مناسب است؛ در استفاده روزمره آن را خاموش کنید";

  static String m64(enabled, total) => "${enabled} از ${total} فعال";

  static String m65(done, total, unlocked) =>
      "${done}/${total} بررسی شد · ${unlocked} در دسترس";

  static String m66(value) => "میانه ${value}ms";

  static String m67(size) => "${size} آزاد شد";

  static String m68(index) => "اشتراک ادغام‌شده ${index}";

  static String m69(count) => "${Intl.plural(count, other: 'دقیقه')}";

  static String m70(count) => "${Intl.plural(count, other: 'ماه')}";

  static String m71(count) => "${count} مورد";

  static String m72(ip) => "از طریق ${ip}";

  static String m73(count) => "${count} گزارش جدید";

  static String m74(count) => "${count} گره نامعتبر نادیده گرفته شد";

  static String m75(scheme) => "لینک‌های ${scheme}:// هنوز پشتیبانی نمی‌شوند";

  static String m76(name) => "هستهٔ فعلی از ${name} پشتیبانی نمی‌کند";

  static String m77(prefix) => "پیشوند گره: ${prefix}";

  static String m78(count, label) => "${count} گره به «${label}» افزوده شد";

  static String m79(label) => "هیچ مورد ${label} یافت نشد";

  static String m80(min, max) => "یک عدد صحیح بین ${min} تا ${max} وارد کنید";

  static String m81(label) => "${label} باید عدد باشد";

  static String m82(label) => "فقط ${label}";

  static String m83(name) => "باز کردن ${name}";

  static String m84(name) => "راهنمای ${name}";

  static String m85(port) =>
      "پورت ${port} در حال استفاده است. پورت را تغییر دهید یا برنامهٔ دیگری را که از آن استفاده می‌کند ببندید";

  static String m86(label) =>
      "${label} باید بین ۱۰۲۴ تا ۴۹۱۵۱ باشد (۰ برای غیرفعال)";

  static String m87(statusCode) =>
      "خطا در دریافت پروفایل. لطفاً شبکه خود را بررسی کرده یا لینک را ریست کنید ( کد خطا: ${statusCode} )";

  static String m88(count) => "${count} ارائه‌دهنده";

  static String m89(count) => "${count} پروفایل بازیابی شد";

  static String m90(terms) =>
      "یک دستگاه WARP جدید در Cloudflare ثبت می‌شود. با ادامه، ${terms} را می‌پذیرید.";

  static String m91(count) => "افزودن ${count}";

  static String m92(count) => "حذف ${count}";

  static String m93(index, time) => "تفکیک با قانون #${index} · ${time} ms";

  static String m94(ips) => "تطبیق Hosts: ${ips}";

  static String m95(total, index) => "${total} قانون، تطبیق با #${index}";

  static String m96(total) => "${total} قانون";

  static String m97(count) => "${count} قانون";

  static String m98(count, group) =>
      "${count} قانون، در گروه ${group} گنجانده شده";

  static String m99(count) =>
      "${count} خط نادیده گرفته شد: نوع پشتیبانی نمی‌شود یا مجموعه قوانین وجود ندارد";

  static String m100(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': 'با دامنه و همه زیردامنه‌های آن مطابقت دارد، مثلاً google.com با www.google.com هم مطابقت دارد', 'DOMAIN': 'فقط با همین دامنه دقیق مطابقت دارد، مثلاً google.com با www.google.com مطابقت ندارد', 'DOMAIN_KEYWORD': 'با هر دامنه‌ای که شامل این کلیدواژه باشد مطابقت دارد، مثلاً google', 'DOMAIN_WILDCARD': 'تطبیق دامنه با وایلدکارت: * برای هر تعداد نویسه و ? برای یک نویسه، مثلاً *.google.com', 'DOMAIN_REGEX': 'تطبیق دامنه با عبارت باقاعده', 'GEOSITE': 'با دامنه‌های یک دسته GeoSite مطابقت دارد، مثلاً google یا cn', 'IP_CIDR': 'با IP مقصد در یک محدوده مطابقت دارد، مثلاً 192.168.1.0/24؛ برای یک IP از /32 و برای IPv6 از /128 استفاده کنید', 'IP_SUFFIX': 'با IPهایی که بیت‌های پایانی یکسان دارند مطابقت دارد، مثلاً 8.8.8.8/24 بیست‌وچهار بیت آخر را مقایسه می‌کند', 'IP_ASN': 'با شماره سیستم خودمختار IP مقصد مطابقت دارد، مثلاً 13335', 'GEOIP': 'با کد کشور یا منطقه IP مقصد مطابقت دارد، مثلاً CN', 'SRC_IP_CIDR': 'با IP مبدا اتصال در یک محدوده مطابقت دارد، مثلاً 192.168.1.0/24', 'SRC_IP_SUFFIX': 'با IPهای مبدایی که بیت‌های پایانی یکسان دارند مطابقت دارد', 'SRC_IP_ASN': 'با شماره سیستم خودمختار IP مبدا مطابقت دارد', 'SRC_GEOIP': 'با کد کشور یا منطقه IP مبدا مطابقت دارد', 'PROCESS_NAME': 'تطبیق با نام فرایند؛ در Android نام بسته برنامه است', 'PROCESS_NAME_WILDCARD': 'تطبیق نام فرایند با وایلدکارت: * برای هر تعداد نویسه و ? برای یک نویسه', 'PROCESS_NAME_REGEX': 'تطبیق نام فرایند با عبارت باقاعده', 'PROCESS_PATH': 'تطبیق با مسیر کامل فایل اجرایی فرایند', 'PROCESS_PATH_WILDCARD': 'تطبیق مسیر فرایند با وایلدکارت: * برای هر تعداد نویسه و ? برای یک نویسه', 'PROCESS_PATH_REGEX': 'تطبیق مسیر فرایند با عبارت باقاعده', 'UID': 'تطبیق با شناسه کاربر Linux فرایند؛ بازه هم مجاز است، مثلاً 1000-1999', 'DST_PORT': 'با پورت مقصد مطابقت دارد؛ چند مورد را با / و بازه را با - بنویسید، مثلاً 80/443/8000-9000', 'SRC_PORT': 'با پورت مبدا مطابقت دارد؛ چند مورد را با / و بازه را با - بنویسید', 'NETWORK': 'با پروتکل انتقال مطابقت دارد: tcp یا udp', 'IN_PORT': 'با پورت شنود ورودی محلی مطابقت دارد', 'IN_TYPE': 'با نوع ورودی مطابقت دارد، مثلاً HTTP، SOCKS5 یا TUN؛ چند مورد را با / جدا کنید', 'IN_NAME': 'با نام شنونده ورودی مطابقت دارد؛ چند مورد را با / جدا کنید', 'IN_USER': 'با نام کاربری احراز هویت ورودی مطابقت دارد؛ چند مورد را با / جدا کنید', 'DSCP': 'با نشان DSCP در سرآیند IP مطابقت دارد، از 0 تا 63', 'RULE_SET': 'با محتوای یک ارائه‌دهنده قوانین مطابقت دارد', 'AND': 'وقتی همه زیرشرط‌ها برقرار باشند مطابقت دارد، مثلاً ((DOMAIN,baidu.com),(NETWORK,UDP))', 'OR': 'وقتی یکی از زیرشرط‌ها برقرار باشد مطابقت دارد، مثلاً ((NETWORK,UDP),(DST-PORT,443))', 'NOT': 'وقتی زیرشرط برقرار نباشد مطابقت دارد، مثلاً ((DOMAIN,baidu.com))', 'SUB_RULE': 'وقتی شرط برقرار باشد، تطبیق در زیرقانون انتخاب‌شده ادامه می‌یابد، مثلاً (NETWORK,TCP)', 'MATCH': 'با همه ترافیک مطابقت دارد؛ قوانین بعد از آن اعمال نمی‌شوند', 'other': '${type}'})}";

  static String m101(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': 'پسوند دامنه', 'DOMAIN': 'دامنه کامل', 'DOMAIN_KEYWORD': 'کلیدواژه دامنه', 'DOMAIN_WILDCARD': 'وایلدکارت دامنه', 'DOMAIN_REGEX': 'عبارت باقاعده دامنه', 'GEOSITE': 'GeoSite', 'IP_CIDR': 'محدوده IP', 'IP_SUFFIX': 'پسوند IP', 'IP_ASN': 'IP ASN', 'GEOIP': 'GeoIP', 'SRC_IP_CIDR': 'محدوده IP مبدا', 'SRC_IP_SUFFIX': 'پسوند IP مبدا', 'SRC_IP_ASN': 'ASN مبدا', 'SRC_GEOIP': 'GeoIP مبدا', 'PROCESS_NAME': 'نام فرایند', 'PROCESS_NAME_WILDCARD': 'وایلدکارت نام فرایند', 'PROCESS_NAME_REGEX': 'عبارت باقاعده نام فرایند', 'PROCESS_PATH': 'مسیر فرایند', 'PROCESS_PATH_WILDCARD': 'وایلدکارت مسیر فرایند', 'PROCESS_PATH_REGEX': 'عبارت باقاعده مسیر فرایند', 'UID': 'شناسه کاربر', 'DST_PORT': 'پورت مقصد', 'SRC_PORT': 'پورت مبدا', 'NETWORK': 'نوع شبکه', 'IN_PORT': 'پورت ورودی', 'IN_TYPE': 'نوع ورودی', 'IN_NAME': 'نام ورودی', 'IN_USER': 'کاربر ورودی', 'DSCP': 'DSCP', 'RULE_SET': 'مجموعه قوانین', 'AND': 'و منطقی', 'OR': 'یا منطقی', 'NOT': 'نقیض منطقی', 'SUB_RULE': 'زیرقانون', 'MATCH': 'همه موارد', 'other': '${type}'})}";

  static String m102(count, total) => "امتیازدار ${count} / ${total}";

  static String m103(count) => "${count} مورد انتخاب شده";

  static String m104(count) =>
      "حالت چندرشته از ${count} اتصال موازی برای اشباع پهنای باند استفاده می‌کند";

  static String m105(provider) =>
      "ممکن است خروجی تست سرعت ${provider} را مسدود کند. منبع تست یا خروجی را تغییر دهید.";

  static String m106(protocol, fallback) =>
      "${protocol} در دسترس نیست، به ${fallback} بازگشت";

  static String m107(count) => "${count} اتصال";

  static String m108(provider) => "تغییر به ${provider}";

  static String m109(kind) =>
      "${Intl.select(kind, {'high': 'پایدار', 'low': 'گاهی خطا', 'other': 'خطای زیاد'})}";

  static String m110(grade) =>
      "${Intl.select(grade, {'excellent': 'عالی', 'good': 'خوب', 'fair': 'متوسط', 'poor': 'ضعیف', 'other': 'ناکافی'})}";

  static String m111(count) =>
      "${Intl.plural(count, other: '${count} آزمون دیگر')}";

  static String m112(rank, total) => "رتبه ${rank}/${total}";

  static String m113(kind) =>
      "${Intl.select(kind, {'steady': 'یکنواخت', 'jittery': 'پرنوسان', 'other': 'کُند'})}";

  static String m114(hops) => "رسیدن در ${hops} گام";

  static String m115(round, count) => "دور ${round} از ${count}";

  static String m116(name) =>
      "هدایت IPv4 روی آداپتور «${name}» فعال است (معمولاً به‌دلیل روشن بودن هات‌اسپات موبایل ویندوز)، بنابراین انتظار می‌رود در حالت TUN اتصال‌های IPv4 برقرار نشوند. ابتدا هات‌اسپات موبایل را خاموش کنید؛ اگر مشکل حل نشد، این دستور را در PowerShell با دسترسی مدیریت (Admin) اجرا کنید:";

  static String m117(reason) =>
      "راه‌اندازی کارت شبکه مجازی TUN ناموفق بود: ${reason}";

  static String m118(appName) =>
      "بسته نسخه جدید آماده است. برای حفظ عملکرد سرویس، پیش از ارتقا ${appName} در حال اجرا بسته می‌شود. برای شروع نصب تأیید کنید.";

  static String m119(label) => "${label} باید یک URL معتبر باشد";

  static String m120(name) =>
      "اطلاعات WebDAV فضای ذخیره‌سازی خود را وارد کنید. پشتیبان‌ها در پوشه ${name} ذخیره می‌شوند و توصیه می‌شود رمزگذاری AES پشتیبان را فعال کنید";

  static String m121(count) => "${Intl.plural(count, other: 'سال')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("درباره"),
    "accessControl": MessageLookupByLibrary.simpleMessage("کنترل دسترسی"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "تنها برنامه‌های انتخاب شده از VPN عبور کنند",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "لیست سفید و سیاه دسترسی برنامه‌ها",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "برنامه‌های انتخاب شده از VPN استثنا شوند",
    ),
    "account": MessageLookupByLibrary.simpleMessage("حساب کاربری"),
    "action": MessageLookupByLibrary.simpleMessage("عملیات"),
    "actionStyle": MessageLookupByLibrary.simpleMessage("سبک دکمه‌ها"),
    "actionStyleCapsule": MessageLookupByLibrary.simpleMessage("کپسولی"),
    "actionStyleCircle": MessageLookupByLibrary.simpleMessage("دایره‌ای"),
    "actionStyleGroup": MessageLookupByLibrary.simpleMessage("گروهی"),
    "action_mode": MessageLookupByLibrary.simpleMessage("تغییر حالت"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("پروکسی سیستم"),
    "action_start": MessageLookupByLibrary.simpleMessage("شروع / توقف"),
    "action_tun": MessageLookupByLibrary.simpleMessage("کارت شبکه مجازی (TUN)"),
    "action_view": MessageLookupByLibrary.simpleMessage("نمایش / پنهان"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("گوروتین‌ها"),
    "add": MessageLookupByLibrary.simpleMessage("افزودن"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("افزودن اعضا"),
    "addItemsSkippedTip": m0,
    "addItemsTip": m1,
    "addNode": MessageLookupByLibrary.simpleMessage("افزودن گره"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "از کلیپ‌بورد، کد QR، فایل یا ورود دستی بیفزایید، یا WARP را ثبت کنید",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("افزودن پروفایل"),
    "addRegion": MessageLookupByLibrary.simpleMessage("افزودن منطقه"),
    "addRoute": MessageLookupByLibrary.simpleMessage("مدیریت مسیرها"),
    "addRule": MessageLookupByLibrary.simpleMessage("افزودن قانون"),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("افزودن مجموعه قوانین"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("افزودن هدایت"),
    "addUser": MessageLookupByLibrary.simpleMessage("افزودن کاربر"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "افزودن به قوانین اصلی",
    ),
    "address": MessageLookupByLibrary.simpleMessage("آدرس"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "لطفاً آدرس WebDAV معتبری وارد کنید",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "شروع خودکار با دسترسی Admin",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "اجرای خودکار با دسترسی Admin هنگام بووت",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("تنظیمات پیشرفته"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "متن رمز (-----BEGIN AGE ENCRYPTED FILE-----)",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "رمزگشایی ناموفق بود",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "رمزنگاری ناموفق بود",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "فایل بیش از حد بزرگ است (حداکثر ۸ مگابایت)",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("جفت‌کلید جدید"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "محتوا وارد کنید یا فایلی انتخاب کنید",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "ابزار کلید Age",
    ),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "کلید ترکیبی پساکوانتومی؛ امن‌تر است، اما کلید عمومی بسیار طولانی‌تر است و به age نسخهٔ ۱٫۳ یا بالاتر نیاز دارد.",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "جفت کلید X25519 با موفقیت ساخته شد. لطفاً آن را ذخیره کنید",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("نوع کلید"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage(
      "محتوا با Age رمزنگاری نشده است",
    ),
    "ageOutput": MessageLookupByLibrary.simpleMessage("نتیجه"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("متن ساده"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage(
      "کلید خصوصی Age",
    ),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "لطفا ابتدا کلید خصوصی Age صحیح را وارد کنید",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("کلید عمومی Age"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "دست‌کم یک کلید عمومی وارد کنید",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage(
      "کلیدهای عمومی گیرندگان",
    ),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "چند کلید age1… مجاز است، هر خط یکی",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً کلید خصوصی معتبری وارد کنید (باید با -AGE-SECRET-KEY شروع شود)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "کلید خصوصی Age (اختیاری)",
    ),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("رمزگشایی"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("رمزنگاری"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("کلیدها"),
    "ageTool": MessageLookupByLibrary.simpleMessage("رمزنگاری و رمزگشایی Age"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "ساخت کلید، رمزنگاری و رمزگشایی متن و پیکربندی",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "همه‌چیز به‌صورت محلی انجام می‌شود و کلید خصوصی ذخیره یا ارسال نمی‌شود.",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage(
      "استفاده برای رمزنگاری",
    ),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage(
      "استفاده از کلید پیکربندی فعلی",
    ),
    "ago": MessageLookupByLibrary.simpleMessage(" قبل"),
    "agree": MessageLookupByLibrary.simpleMessage("موافقم"),
    "allApps": MessageLookupByLibrary.simpleMessage("همه برنامه‌ها"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("تخصیص‌یافته"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("اجازه میانبر VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "اجازه به برخی برنامه‌ها برای عبور مستقیم بدون VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("دسترسی شبکه محلی"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "اجازه دسترسی به پروکسی از شبکه محلی (LAN)",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "برنامه قبلاً در لیست سفید قرار دارد",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage(
      "دکمه‌های عنوان",
    ),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش همیشگی دکمه‌های نوار عنوان",
    ),
    "analyzeLogPrompt": m2,
    "app": MessageLookupByLibrary.simpleMessage("برنامه"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "کنترل دسترسی برنامه‌ها",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("تنظیمات مربوط به برنامه"),
    "appIconStyle": MessageLookupByLibrary.simpleMessage("سبک آیکون"),
    "appIconStyleDesc": MessageLookupByLibrary.simpleMessage(
      "سفارشی‌سازی سبک بصری آیکون‌های برنامه",
    ),
    "appNotInstalled": MessageLookupByLibrary.simpleMessage(
      "برنامه نصب نشده است",
    ),
    "application": MessageLookupByLibrary.simpleMessage("برنامه"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "مدیریت تنظیمات برنامه",
    ),
    "applyManaged": MessageLookupByLibrary.simpleMessage(
      "اعمال بر پیکربندی‌های مدیریت‌شده",
    ),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور هم‌زمان برای همه پیکربندی‌های حالت مدیریت‌شده اعمال می‌شود",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("احراز هویت شده"),
    "auto": MessageLookupByLibrary.simpleMessage("خودکار"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("پشتیبان‌گیری خودکار"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری خودکار هنگام تغییر پروفایل‌ها",
    ),
    "autoBackupFailed": m3,
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "پشتیبان خودکار در WebDAV ذخیره شد",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "بررسی خودکار بروزرسانی",
    ),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "بررسی خودکار بروزرسانی پس از اجرای سرویس",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "بستن خودکار اتصالات",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "قطع خودکار اتصالات هنگام تغییر نود",
    ),
    "autoDownloadUpdate": MessageLookupByLibrary.simpleMessage(
      "دانلود خودکار به‌روزرسانی",
    ),
    "autoDownloadUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "دانلود نسخه‌های جدید در پس‌زمینه",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("شروع خودکار"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "اجرای خودکار هنگام روشن شدن سیستم",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("اتصال خودکار"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "اتصال خودکار پروکسی پس از باز شدن برنامه",
    ),
    "autoScroll": MessageLookupByLibrary.simpleMessage("پیمایش خودکار"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("سنجاق بازشده"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("بروزرسانی خودکار"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "فاصله بروزرسانی خودکار (دقیقه)",
    ),
    "autoUpdateIntervalMin": m4,
    "autoUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "هنگام باز کردن برنامه یا بازگشت به آن، اشتراک به‌طور خودکار بررسی و بروزرسانی می‌شود",
    ),
    "availability": MessageLookupByLibrary.simpleMessage("دسترسی"),
    "back": MessageLookupByLibrary.simpleMessage("بازگشت"),
    "backgroundDownload": MessageLookupByLibrary.simpleMessage(
      "دانلود در پس‌زمینه",
    ),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage("نشان کارت"),
    "backup": MessageLookupByLibrary.simpleMessage("پشتیبان‌گیری"),
    "backupAll": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری از تمام داده‌ها",
    ),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری و بازیابی",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی داده‌ها از طریق WebDAV یا محلی",
    ),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "پشتیبان با AES-256 رمزگذاری شد",
    ),
    "backupFileInvalid": MessageLookupByLibrary.simpleMessage(
      "فایل پشتیبان خراب یا نامعتبر است",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("رمز عبور پشتیبان"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "رمزنگاری AES-256 (خالی برای بدون رمز)",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "این پشتیبان رمزگذاری شده است، لطفاً رمز عبور را وارد کنید",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "فقط حروف انگلیسی، اعداد و نمادها پشتیبانی می‌شوند",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "رمز عبور پشتیبان نادرست است",
    ),
    "backupProfiles": MessageLookupByLibrary.simpleMessage(
      "فقط پشتیبان‌گیری از پروفایل‌ها",
    ),
    "backupScopeAllDesc": MessageLookupByLibrary.simpleMessage(
      "پروفایل‌ها و همه تنظیمات برنامه",
    ),
    "backupScopeProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "اشتراک‌ها، اسکریپت‌های اورراید، گره‌ها و حالت مدیریت‌شده",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری با موفقیت انجام شد",
    ),
    "basicConfig": MessageLookupByLibrary.simpleMessage("تنظیمات هسته"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "تغییر کلی تنظیمات هسته",
    ),
    "batchDelete": MessageLookupByLibrary.simpleMessage("حذف گروهی"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage(
      "بهینه‌سازی باتری",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "درخواست استثنا از بهینه‌سازی باتری",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("اتصال"),
    "blacklist": MessageLookupByLibrary.simpleMessage("لیست سیاه"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("حالت لیست سیاه"),
    "blockComment": MessageLookupByLibrary.simpleMessage("کامنت"),
    "builtIn": MessageLookupByLibrary.simpleMessage("داخلی"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("پیوند اشتراک"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "به‌عنوان اشتراک جدید وارد و اضافه شود",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("جمع کردن اعضا"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "در صورت فعال بودن، فقط اطلاعات اشتراک ادغام‌شده در فهرست نمایش داده می‌شود؛ برای باز یا بسته کردن، گوشه پایین سمت راست کارت را لمس کنید",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "گره‌های یکسان فقط یک بار نگه داشته می‌شوند و اعضای اول اولویت دارند",
    ),
    "bundleExpand": MessageLookupByLibrary.simpleMessage("باز کردن"),
    "bundleFailures": m5,
    "bundleMemberFailed": m6,
    "bundleMemberLimit": m7,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("اعضا"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "برای تغییر پیشوند گره‌ها ضربه بزنید، برای مرتب‌سازی بکشید",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage(
      "حداقل یک عضو اضافه کنید",
    ),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage(
      "در انتظار وارد کردن",
    ),
    "bundleProxies": m8,
    "bundleReportDesc": m9,
    "bundleSummary": m10,
    "bypassDomain": MessageLookupByLibrary.simpleMessage("دامنه‌های استثنا"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "اعمال تنها در صورت فعال بودن پروکسی سیستم",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "استثنای شبکه خصوصی",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "استثنای خودکار آدرس‌های شبکه خصوصی (LAN)",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "الگوریتم حافظه پنهان",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "حافظه پنهان آسیب دیده است. آیا پاکسازی شود؟",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "مجوز دوربین رد شد",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "برای اسکن کد QR دسترسی دوربین لازم است. لطفاً از تنظیمات مجوز دهید.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("لغو"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "لغو فیلتر برنامه‌های سیستم",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("لغو انتخاب همه"),
    "cancelSelectAllConfirm": MessageLookupByLibrary.simpleMessage(
      "انتخاب برنامه‌های انتخاب‌شده لغو شود؟",
    ),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("همه"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("مستقیم چین"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("ارز دیجیتال"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("توسعه‌دهندگان"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("مرکز بازی"),
    "categorySocial": MessageLookupByLibrary.simpleMessage(
      "پلتفرم‌های اجتماعی",
    ),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("رسانه‌های جاری"),
    "change": MessageLookupByLibrary.simpleMessage("تغییر"),
    "chasingDots": MessageLookupByLibrary.simpleMessage("نقاط تعقیب‌کننده"),
    "checkError": MessageLookupByLibrary.simpleMessage("بررسی ناموفق بود"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("Timeout"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "لطفاً ابتدا یک پروفایل اضافه کنید",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("بررسی بروزرسانی"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "شما از آخرین نسخه استفاده می‌کنید",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage(
      "لطفاً درستی نشانی URL را بررسی کنید",
    ),
    "checking": MessageLookupByLibrary.simpleMessage("در حال بررسی..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("انتخاب گره یا گروه"),
    "circle": MessageLookupByLibrary.simpleMessage("حلقه"),
    "clear": MessageLookupByLibrary.simpleMessage("پاک کردن"),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage(
      "پاکسازی حافظه پنهان",
    ),
    "clearData": MessageLookupByLibrary.simpleMessage("پاکسازی داده‌ها"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "این عملیات تمامی تنظیمات برنامه را بازنشانی می‌کند. آیا مطمئن هستید؟",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("عملیات حساس"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("پاک کردن سوابق"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "سوابق تأخیر همه پروفایل‌ها حذف می‌شود و قابل بازگشت نیست",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("پاک کردن فیلترها"),
    "clipboard": MessageLookupByLibrary.simpleMessage("حافظه موقت"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "شناسایی پیوند اشتراک یا پیوند گره",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "خروجی به حافظه موقت",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "وارد کردن از حافظه موقت",
    ),
    "close": MessageLookupByLibrary.simpleMessage("بستن"),
    "closeAll": MessageLookupByLibrary.simpleMessage("بستن همه"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage(
      "شرایط خدمات Cloudflare",
    ),
    "collapse": MessageLookupByLibrary.simpleMessage("جمع کردن"),
    "color": MessageLookupByLibrary.simpleMessage("رنگ"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("پالت‌های رنگی"),
    "columns": MessageLookupByLibrary.simpleMessage("تعداد ستون‌ها"),
    "compatible": MessageLookupByLibrary.simpleMessage("حالت سازگاری"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی برخی ویژگی‌ها جهت سازگاری کامل با Clash",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("محدودیت همزمانی"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "حداکثر تعداد تست همزمان تاخیر",
    ),
    "configInfo": MessageLookupByLibrary.simpleMessage("اطلاعات پیکربندی"),
    "configShareYaml": MessageLookupByLibrary.simpleMessage(
      "اشتراک‌گذاری پیکربندی (YAML)",
    ),
    "configViewEdit": MessageLookupByLibrary.simpleMessage(
      "مشاهده پیکربندی (ویرایش)",
    ),
    "configViewReadOnly": MessageLookupByLibrary.simpleMessage(
      "مشاهده پیکربندی (فقط خواندنی)",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("تایید"),
    "connection": MessageLookupByLibrary.simpleMessage("اتصال فعال"),
    "connections": MessageLookupByLibrary.simpleMessage("اتصالات"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("فعال"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("بسته‌شده"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "مشاهده اتصالات فعال و بسته‌شده",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage(
      "مرتب‌سازی اتصال‌ها",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("وضعیت اتصال:"),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("آزمون اتصال"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "بررسی سالم بودن مسیر این گره",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("تماس با ما"),
    "content": MessageLookupByLibrary.simpleMessage("محتوا"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("پوسته محتوا"),
    "continent": MessageLookupByLibrary.simpleMessage("قاره"),
    "contributors": MessageLookupByLibrary.simpleMessage(
      "مشارکت‌کنندگان (ترتیب تصادفی)",
    ),
    "controlSecret": MessageLookupByLibrary.simpleMessage("رمز عبور کنترل"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "رمز عبور دسترسی به RESTful API",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "در کلیپ‌بورد کپی شد",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("کپی"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("کپی متغیرهای محیطی"),
    "copyLink": MessageLookupByLibrary.simpleMessage("کپی لینک"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("با موفقیت کپی شد"),
    "core": MessageLookupByLibrary.simpleMessage("هسته"),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "مجوز هسته اعمال نشد: هسته در حال اجرا CAP_NET_ADMIN ندارد و TUN ممکن است کار نکند",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("متصل شد"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("اطلاعات هسته"),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "هسته روی سیستم فایلی با گزینه nosuid قرار دارد، بنابراین قابلیت‌های فایل و setuid اعمال نمی‌شوند",
    ),
    "coreMountNosuidAppImage": MessageLookupByLibrary.simpleMessage(
      "هسته روی سیستم فایلی با گزینه nosuid قرار دارد، بنابراین AppImage نمی‌تواند TUN را فعال کند. به‌جای آن بسته deb یا rpm را نصب کنید",
    ),
    "coreMountReadOnly": MessageLookupByLibrary.simpleMessage(
      "برنامه از مکانی فقط‌خواندنی اجرا می‌شود، بنابراین نمی‌توان TUN را فعال کرد. آن را به پوشه Applications منتقل و دوباره باز کنید",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("وضعیت هسته"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("معلق شد"),
    "country": MessageLookupByLibrary.simpleMessage("منطقه"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("کشور / منطقه"),
    "crashTest": MessageLookupByLibrary.simpleMessage("تست خرابی"),
    "create": MessageLookupByLibrary.simpleMessage("ایجاد"),
    "creationTime": MessageLookupByLibrary.simpleMessage("زمان ایجاد"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("شبکه مکعب‌ها"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("انتخاب فعلی"),
    "custom": MessageLookupByLibrary.simpleMessage("سفارشی"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "عنوان سفارشی",
    ),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage(
      "نشانی مجموعه قوانین سفارشی",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage(
      "قوانین سفارشی",
    ),
    "customUrl": MessageLookupByLibrary.simpleMessage("آدرس URL سفارشی"),
    "cut": MessageLookupByLibrary.simpleMessage("برش"),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("مربع رقصان"),
    "dark": MessageLookupByLibrary.simpleMessage("تاریک"),
    "dashboard": MessageLookupByLibrary.simpleMessage("داشبورد"),
    "dashboardAverage": m11,
    "dashboardPanel": MessageLookupByLibrary.simpleMessage("داشبورد"),
    "dashboardPanelHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "دسترسی پیش‌فرض به پنل آنلاین رمزگذاری‌شده",
    ),
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("مجموع"),
    "days": m12,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("گیت‌وی"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "سرور نام پیش‌فرض",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "تحلیل سرورهای DNS",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("مرتب‌سازی پیش‌فرض"),
    "defaultText": MessageLookupByLibrary.simpleMessage("پیش‌فرض"),
    "delay": MessageLookupByLibrary.simpleMessage("تاخیر"),
    "delayAllFailed": MessageLookupByLibrary.simpleMessage("همه تست‌ها ناموفق"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("انیمیشن تست"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "سفارشی‌سازی انیمیشن حین تست تاخیر",
    ),
    "delayChartMode": m13,
    "delayChartNow": MessageLookupByLibrary.simpleMessage("اکنون"),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage("سابقه‌ای نیست"),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage(
      "ثبت سابقه تأخیر خاموش است",
    ),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "با روشن کردن، نتیجه هر آزمون به‌صورت محلی تا ۷ روز برای نمایش روند و محاسبه سلامت ذخیره می‌شود",
    ),
    "delayHistorySettings": MessageLookupByLibrary.simpleMessage(
      "تنظیمات سلامت",
    ),
    "delayHistorySummary": m14,
    "delayHistoryUsage": m15,
    "delaySort": MessageLookupByLibrary.simpleMessage(
      "مرتب‌سازی بر اساس تاخیر",
    ),
    "delayStability": MessageLookupByLibrary.simpleMessage("پایداری تأخیر"),
    "delayStabilityHint": MessageLookupByLibrary.simpleMessage(
      "امتیازدهی پس از ۳ آزمون آغاز می‌شود؛ سپس حداکثر هر دقیقه یک بار ثبت می‌شود\nداده‌ها حداکثر ۷ روز نگهداری می‌شوند؛ هر ساعت سپری‌شده در یک رکورد ادغام می‌شود\nنوسان: کندترین ۱۰٪ آزمون‌ها چقدر از میانه کندترند",
    ),
    "delaySwing": MessageLookupByLibrary.simpleMessage("نوسان"),
    "delayTrend": MessageLookupByLibrary.simpleMessage("روند"),
    "delete": MessageLookupByLibrary.simpleMessage("حذف"),
    "deleteItemsTip": m16,
    "deleteLocalNodesTip": m17,
    "deleteMemberTip": m18,
    "deleteMultipTip": m19,
    "deleteNodeRulesTip": m20,
    "deleteTip": m21,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("حذف هدایت"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Bettbox به‌صورت عمیق بر پایه هسته قدرتمند و انعطاف‌پذیر Mihomo ساخته شده و بر ارائه تجربه کلاینت بهتر متمرکز است. چشم‌انداز ما: Connecting Open Source and AI, Accelerating Innovation",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("آدرس مقصد"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "موقعیت جغرافیایی مقصد",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("شناسه ASN مقصد"),
    "details": MessageLookupByLibrary.simpleMessage("جزئیات"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "استفاده از API جانبی (صرفاً جهت اطلاع)",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("حالت توسعه‌دهنده"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "حالت توسعه‌دهنده فعال شد.",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "فعالسازی تبدیل IP4P",
    ),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "فعالسازی تبدیل IP4P شماره‌گیر",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("مستقیم"),
    "directModeNoProxy": MessageLookupByLibrary.simpleMessage(
      "حالت مستقیم، پروکسی وجود ندارد",
    ),
    "directNameserver": MessageLookupByLibrary.simpleMessage("DNS مستقیم"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "تحلیل دامنه‌های اتصال مستقیم",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "DNS مستقیم از سیاست پیروی کند",
    ),
    "directUpdate": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی با اتصال مستقیم",
    ),
    "disableDelayHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "خاموش شود و سوابق حذف شوند؟",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("غیرفعال‌سازی QUIC"),
    "disableQuicBypassDirect": MessageLookupByLibrary.simpleMessage(
      "عبور ترافیک مستقیم",
    ),
    "disableQuicBypassDirectDesc": MessageLookupByLibrary.simpleMessage(
      "اجازه خودکار به ترافیک QUIC مستقیم",
    ),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی QUIC برای کاهش مشکلات شبکه",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "با فعال بودن اسکریپت، غیرفعال‌سازی QUIC اعمال نمی‌شود",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("غیرفعال"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("مسئولیت و حریم خصوصی"),
    "disclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "با زدن «موافقم» تأیید می‌کنید که از موارد بالا آگاه هستید",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "این نرم‌افزار رایگان و متن‌باز است و فقط برای استفاده شخصی مانند یادگیری، آزمایش و عیب‌یابی شبکه ارائه می‌شود. عملکرد ارائه‌دهندگان پروکسی یا سرورهای گره هیچ ارتباطی با این نرم‌افزار ندارد",
    ),
    "disclaimerTitle": MessageLookupByLibrary.simpleMessage("سلب مسئولیت"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "نسخه جدیدی پیدا شد",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("نسخه جدید یافت شد"),
    "display": MessageLookupByLibrary.simpleMessage("نمایش"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "کش FakeIP و DNS پاک شد",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("تنظیمات مربوط به DNS"),
    "dnsFakeIpAssign": MessageLookupByLibrary.simpleMessage(
      "آدرس مجازی اختصاص می‌یابد",
    ),
    "dnsFakeIpPool": m22,
    "dnsFakeIpReal": MessageLookupByLibrary.simpleMessage(
      "آدرس واقعی برگردانده می‌شود",
    ),
    "dnsFallbackDomain": m23,
    "dnsFallbackGeoip": m24,
    "dnsFallbackIpcidr": m25,
    "dnsFilterBlack": m26,
    "dnsFilterRule": m27,
    "dnsFilterWhite": m28,
    "dnsHijack": MessageLookupByLibrary.simpleMessage("ربودن DNS"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "در دست گرفتن DNS سیستم و ارسال آن به هسته",
    ),
    "dnsHostsAnswered": MessageLookupByLibrary.simpleMessage("پاسخ از Hosts"),
    "dnsHostsBoth": MessageLookupByLibrary.simpleMessage(
      "Hosts پروفایل و سیستم",
    ),
    "dnsHostsDial": m29,
    "dnsHostsMapped": m30,
    "dnsHostsProfile": MessageLookupByLibrary.simpleMessage("Hosts پروفایل"),
    "dnsMatchedRule": MessageLookupByLibrary.simpleMessage("قانون منطبق"),
    "dnsMiss": MessageLookupByLibrary.simpleMessage("بدون تطابق"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("حالت DNS"),
    "dnsMoreItems": m31,
    "dnsNotConfigured": MessageLookupByLibrary.simpleMessage("پیکربندی نشده"),
    "dnsNotEnabled": MessageLookupByLibrary.simpleMessage(
      "DNS در پروفایل فعلی فعال نیست",
    ),
    "dnsOutbound": MessageLookupByLibrary.simpleMessage("خروجی"),
    "dnsPolicyHit": m32,
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("مقایسه"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "تفکیک هم‌زمان با قوانین، DNS سیستم و سرور منتخب برای یافتن آلودگی یا تفاوت مسیریابی",
    ),
    "dnsQueryFakeIpOff": m33,
    "dnsQueryFakeIpOn": m34,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage(
      "در لیست سیاه",
    ),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "خارج از لیست سیاه",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "قانون: fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "قانون: real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage(
      "در لیست سفید",
    ),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "خارج از لیست سفید",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("دامنه"),
    "dnsQueryHostsHit": m35,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage(
      "رکوردی وجود ندارد",
    ),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal: IP واقعی برگردانده می‌شود، تطبیق قوانین با IP",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host: IP واقعی برگردانده می‌شود، دامنه هنگام اتصال بازیابی می‌شود",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("سرور DNS"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "مثلاً 1.1.1.1، https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "قالب سرور DNS نامعتبر است",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "پروکسی اجرا نیست؛ «پیروی از قوانین» در دسترس نیست",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("DNS سیستم"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "خروجی نهایی DIRECT، هسته به‌صورت محلی تفکیک و مستقیم وصل می‌شود",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "خروجی نهایی DIRECT، اتصال مستقیم به آدرس Hosts",
    ),
    "dnsQueryViaProxy": m36,
    "dnsQueryViaProxyHosts": m37,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage(
      "رد شده توسط قوانین",
    ),
    "dnsRemoteResolve": MessageLookupByLibrary.simpleMessage(
      "توسط گره پراکسی از راه دور تفکیک می‌شود",
    ),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("تفکیک DNS"),
    "dnsResolveFlow": MessageLookupByLibrary.simpleMessage("روند تفکیک"),
    "dnsRouting": MessageLookupByLibrary.simpleMessage("مسیریابی"),
    "dnsRuleIndex": m38,
    "dnsRuntimeConfig": MessageLookupByLibrary.simpleMessage(
      "مشاهده پیکربندی زمان اجرای فعلی DNS",
    ),
    "dnsStageFakeIp": MessageLookupByLibrary.simpleMessage("فیلتر Fake-IP"),
    "dnsStageFallback": MessageLookupByLibrary.simpleMessage("DNS پشتیبان"),
    "dnsStageMain": MessageLookupByLibrary.simpleMessage("DNS پیش‌فرض"),
    "dnsStagePolicy": MessageLookupByLibrary.simpleMessage(
      "سرورهای مختص دامنه",
    ),
    "dnsTestDomain": MessageLookupByLibrary.simpleMessage("دامنه آزمایشی"),
    "dnsTrace": MessageLookupByLibrary.simpleMessage("ردیابی تفکیک"),
    "dnsTraceDesc": MessageLookupByLibrary.simpleMessage(
      "مشاهده پیکربندی در حال اجرا و ردیابی روند تفکیک دامنه",
    ),
    "dnsUnused": MessageLookupByLibrary.simpleMessage("استفاده نشده"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "آیا می‌خواهید مجوز دهید برای:",
    ),
    "domain": MessageLookupByLibrary.simpleMessage("دامنه"),
    "domainRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "هر خط یک دامنه؛ ⁦+.⁩ همه زیردامنه‌ها و * فقط یک سطح را شامل می‌شود",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("جهش دوگانه"),
    "download": MessageLookupByLibrary.simpleMessage("دانلود"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("پشتیبانی از Doze"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی با حالت خواب سیستم (Doze)",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("حلقه دوتایی"),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("رنگ پویا"),
    "easytierDesc": MessageLookupByLibrary.simpleMessage(
      "با نام و رمز شبکه به شبکه EasyTier بپیوندید",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("ویرایش"),
    "editRoute": MessageLookupByLibrary.simpleMessage("ویرایش مسیر"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("ویرایش هدایت"),
    "editUser": MessageLookupByLibrary.simpleMessage("ویرایش کاربر"),
    "emptyTip": m39,
    "enable": MessageLookupByLibrary.simpleMessage("روشن کردن"),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("تحلیل خرابی‌ها"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "ارسال گزارش خرابی در صورت لزوم",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("فعالسازی اورراید"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("نمایش سرعت شبکه"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش سرعت در نوار منو",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("فعال"),
    "entries": MessageLookupByLibrary.simpleMessage("مورد"),
    "example": MessageLookupByLibrary.simpleMessage("نمونه"),
    "exclude": MessageLookupByLibrary.simpleMessage("پنهان‌سازی از پس‌زمینه"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "پنهان کردن برنامه از لیست برنامه‌های اخیر",
    ),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("خروج"),
    "expand": MessageLookupByLibrary.simpleMessage("استاندارد"),
    "experimental": MessageLookupByLibrary.simpleMessage("ویژگی‌های آزمایشی"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیمات آزمایشی با احتیاط استفاده شود",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("تاریخ انقضا"),
    "expired": MessageLookupByLibrary.simpleMessage("منقضی شده"),
    "export": MessageLookupByLibrary.simpleMessage("خروجی"),
    "exportFile": MessageLookupByLibrary.simpleMessage("خروجی فایل"),
    "exportLogs": MessageLookupByLibrary.simpleMessage(
      "خروجی گرفتن از گزارش‌ها",
    ),
    "exportSuccess": MessageLookupByLibrary.simpleMessage(
      "خروجی با موفقیت گرفته شد",
    ),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("حس‌آمیز"),
    "externalController": MessageLookupByLibrary.simpleMessage("کنترل خارجی"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "کنترل هسته از طریق پورت آنلاین",
    ),
    "externalControllerPort": MessageLookupByLibrary.simpleMessage(
      "پورت کنترل خارجی",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("لینک خارجی"),
    "externalResources": MessageLookupByLibrary.simpleMessage("منابع خارجی"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("حلقه محوشونده"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("مکعب محوشونده"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("چهار دایره محوشونده"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("شبکه محوشونده"),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage(
      "حالت فیلتر FakeIP",
    ),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "تعیین حالت فیلتر FakeIP",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("لیست فیلتر FakeIP"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("محدوده FakeIP"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("محدوده FakeIPv6"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("زمان اعتبار FakeIP"),
    "fallback": MessageLookupByLibrary.simpleMessage("فالبک DNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "استعلام همزمان فالبک",
    ),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "استعلام همزمان از DNS اصلی و فالبک",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده برای دامنه‌های خارجی",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("سریع"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      " به دلیل محدودیت‌های مجوز سیستم، در Android ممکن است برای نتایج دقیق‌تر لازم باشد گزینه \'میانبر زدن VPN\' را در تنظیمات شبکه غیرفعال کنید",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("بهینه‌سازی FCM"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "افزایش پایداری اتصال مستقیم FCM",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) یک راهکار پیام‌رسانی چندسکویی است و پشتیبانی از اتصال آن به دستگاه و شبکه بستگی دارد؛ نتایج نمایش‌داده‌شده صرفاً جنبه مرجع دارند.",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("فیدلیتی"),
    "file": MessageLookupByLibrary.simpleMessage("فایل"),
    "fileDesc": MessageLookupByLibrary.simpleMessage(
      "آپلود فایل پروفایل از حافظه",
    ),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "فایل تغییر یافته است. آیا ذخیره شود؟",
    ),
    "fileNotFound": MessageLookupByLibrary.simpleMessage(
      "فایل دیگر وجود ندارد",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "فیلتر برنامه‌های سیستم",
    ),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("همیشه فعال"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "همیشه فعال؛ فهرست اتصال‌ها می‌تواند آیکون برنامه‌ها را نشان دهد",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("جستجوی پردازش"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "امکان جستجو و تطبیق پردازش‌ها",
    ),
    "findProcessOff": MessageLookupByLibrary.simpleMessage("غیرفعال"),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "با غیرفعال‌سازی، قوانین پردازش اعمال نمی‌شوند؛ کارآمدتر",
    ),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage(
      "فعال در صورت نیاز",
    ),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "فقط هنگام وجود قوانین پردازش فعال می‌شود؛ هوشمندتر",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("نشانه‌گذاری‌شده"),
    "fluctuation": MessageLookupByLibrary.simpleMessage("بالا"),
    "foldingCube": MessageLookupByLibrary.simpleMessage("مکعب تاشو"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("فونت"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("نگاشت اجباری DNS"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "نگاشت اجباری نتایج DNS به اتصالات",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("دامنه‌های اجباری"),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage(
      "پاکسازی اجباری حافظه",
    ),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "لطفاً صحت فرمت را بررسی کنید",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("۴ ستون"),
    "frontMissing": m41,
    "frontProxy": MessageLookupByLibrary.simpleMessage("پراکسی پیشین"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "گره پیشین فعلی از UDP پشتیبانی نمی‌کند، لطفاً پیکربندی را بررسی کنید",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("سالاد میوه"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("راه‌اندازی مجدد سرد"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی مجدد کامل هسته و آزادسازی کامل‌تر حافظه",
    ),
    "fullRulesTip": MessageLookupByLibrary.simpleMessage(
      "قوانین کامل شناسایی شد؛ اگر هدف وجود نداشته باشد از هدف MATCH استفاده می‌شود",
    ),
    "general": MessageLookupByLibrary.simpleMessage("عمومی"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("تغییر تنظیمات عمومی"),
    "generate": MessageLookupByLibrary.simpleMessage("ساخت"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "تولید از کلید خصوصی",
    ),
    "generateQrCode": MessageLookupByLibrary.simpleMessage("ساخت کد QR"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("تولید"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage(
      "منابع داخلی GEO",
    ),
    "geoData": MessageLookupByLibrary.simpleMessage("داده‌های جغرافیایی"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "کاهش مصرف حافظه GEO",
    ),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از لودر کم‌مصرف داده‌های GEO",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("بارگذاری GEO"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("کد GeoIP"),
    "global": MessageLookupByLibrary.simpleMessage("سراسر جهان"),
    "go": MessageLookupByLibrary.simpleMessage("رفتن"),
    "goDownload": MessageLookupByLibrary.simpleMessage("رفتن به دانلود"),
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "برای تغییر ترتیب گروه‌ها بکشید؛ پس از تأیید و ذخیره اعمال می‌شود",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("ترمیم فونت"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از فونت داخلی برای رفع مشکلات نمایش",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "آیا تغییرات ذخیره شوند؟",
    ),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage(
      "مهلت زمانی تست",
    ),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "مهلت زمانی تست سلامت نودها",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("اشیای هیپ"),
    "helpAbout": m42,
    "helpAboutRules": MessageLookupByLibrary.simpleMessage("درباره قوانین"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "پنهان کردن گره‌های نامعتبر",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("اولویت بالا"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "افزایش اولویت پردازش برنامه و هسته",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("سلامت گره‌ها"),
    "hitCount": m43,
    "host": MessageLookupByLibrary.simpleMessage("هاست"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage(
      "افزودن Hosts به پروفایل فعلی",
    ),
    "hotReload": MessageLookupByLibrary.simpleMessage("بارگذاری مجدد سریع"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "هسته در حال اجرا می‌ماند و تغییر اشتراک سریع‌تر است",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("تداخل کلید میانبر"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "مدیریت کلیدهای میانبر",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "کنترل برنامه با صفحه کلید",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("ساعت شنی"),
    "hours": m44,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("اسنیف پورت HTTP"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("هدایت ICMP"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبانی از پینگ ICMP در صورت فعال بودن",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("آیکون"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("تنظیمات آیکون"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "سفارشی‌سازی آیکون‌های ICON گروه پروکسی",
    ),
    "iconCount": m45,
    "iconSets": MessageLookupByLibrary.simpleMessage("مجموعه‌های آیکون"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("سبک آیکون"),
    "iconStyleCupertino": MessageLookupByLibrary.simpleMessage("Cupertino"),
    "iconStyleCupertinoDesc": MessageLookupByLibrary.simpleMessage(
      "سبک بصری Apple iOS / SF Symbols",
    ),
    "iconStyleMaterial": MessageLookupByLibrary.simpleMessage("Material"),
    "iconStyleMaterialDesc": MessageLookupByLibrary.simpleMessage(
      "سبک بصری Google Material Design",
    ),
    "iconStylePhosphor": MessageLookupByLibrary.simpleMessage("Phosphor"),
    "iconStylePhosphorDesc": MessageLookupByLibrary.simpleMessage(
      "سبک مینیمال هندسی مدرن",
    ),
    "iconUrl": MessageLookupByLibrary.simpleMessage("نشانی نماد"),
    "import": MessageLookupByLibrary.simpleMessage("وارد کردن"),
    "importFailed": MessageLookupByLibrary.simpleMessage(
      "وارد کردن ناموفق بود",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("وارد کردن از فایل"),
    "importFromCode": MessageLookupByLibrary.simpleMessage(
      "وارد کردن از طریق کد",
    ),
    "importFromURL": MessageLookupByLibrary.simpleMessage("وارد کردن از URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("وارد کردن از URL"),
    "inUse": MessageLookupByLibrary.simpleMessage("در حال استفاده"),
    "inbound": MessageLookupByLibrary.simpleMessage("ورودی"),
    "inboundWithUser": m46,
    "infiniteTime": MessageLookupByLibrary.simpleMessage("نامحدود"),
    "infoGroups": MessageLookupByLibrary.simpleMessage("گروه‌ها"),
    "infoNodes": MessageLookupByLibrary.simpleMessage("گره‌ها"),
    "infoRules": MessageLookupByLibrary.simpleMessage("قوانین"),
    "init": MessageLookupByLibrary.simpleMessage("راه‌اندازی اولیه"),
    "injectNode": MessageLookupByLibrary.simpleMessage("تزریق به این پیکربندی"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "خارج از حالت مدیریت‌شده یا اسکریپت فقط برای پیکربندی فعلی اعمال می‌شود",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "پس از بارگذاری پیکربندی فعلی می‌توانید گروه‌های پراکسی را انتخاب کنید",
    ),
    "injectNodeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "در حالت مدیریت‌شده یا اسکریپت به‌طور پیش‌فرض سراسری اعمال می‌شود",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "لطفاً کلید میانبر معتبری وارد کنید",
    ),
    "install": MessageLookupByLibrary.simpleMessage("نصب"),
    "installTime": MessageLookupByLibrary.simpleMessage("زمان نصب"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "انتخاب هوشمند",
    ),
    "intelligentSelectedConfirm": MessageLookupByLibrary.simpleMessage(
      "انتخاب خودکار با قوانین از پیش تعیین‌شده انجام شود؟",
    ),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("ترافیک داخلی"),
    "internet": MessageLookupByLibrary.simpleMessage("اینترنت"),
    "interval": MessageLookupByLibrary.simpleMessage("فاصله زمانی"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage(
      "شبکه محلی و گیت‌وی",
    ),
    "intranetIP": MessageLookupByLibrary.simpleMessage("IP شبکه محلی"),
    "invalidCidrTip": m47,
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "مجموعه آیکون معتبر نیست",
    ),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "فرمت IP یا CIDR نامعتبر است",
    ),
    "ip": MessageLookupByLibrary.simpleMessage("IP"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("آدرس IP"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("تغییر نمایش"),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage(
      "IP محلی داخلی",
    ),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP یا دامنه"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "IP یا دامنه معتبر وارد کنید",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("شبکه محلی"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("IP من"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("IP گره پیش‌فرض"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "تفکیک این دامنه ممکن نشد",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("نتایج"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage(
      "محافظت از نمایش IP",
    ),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("هشدار ریسک IP"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("زیاد"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("کم"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("متوسط"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("VPN ناشناس"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage(
      "نشانه‌های لیست سیاه",
    ),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("بررسی پاکی IP"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage(
      "سرور تجاری",
    ),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("دیتاسنتر"),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("ریسک بالا"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage(
      "IP مورد نظر را وارد کنید",
    ),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage(
      "IP مسکونی ممتاز",
    ),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage(
      "میزبانی یا پروکسی",
    ),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("نام میزبان"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage(
      "یک IP عمومی معتبر وارد کنید",
    ),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("ریسک پایین"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("ریسک متوسط"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage(
      "ترافیک مشاهده‌شده",
    ),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage(
      "ترافیک اپراتور",
    ),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("نوع اتصال"),
    "ipRiskNoteDirect": m48,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "این ارزیابی فقط ترافیک وب را در بر می‌گیرد؛ ریسک سایر ترافیک‌ها ممکن است متفاوت باشد.",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "امتیاز تقلب (0 تا 100) سهمی از ترافیک وب این IP را نشان می‌دهد که Scamalytics به تقلب مشکوک است.",
    ),
    "ipRiskNoteIndirect": m49,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("مالک"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "ممکن است ترافیک مناطق دیگر را پروکسی کند؛ کاربر واقعی می‌تواند هر جایی باشد",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("مشکوک به تقلب"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage(
      "درباره امتیاز تقلب",
    ),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "ترافیک وب این IP به احتمال زیاد مربوط به کلاهبرداران است.",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "ترافیک وب این IP به احتمال بسیار زیاد مربوط به کلاهبرداران است.",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("نوع پروکسی"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("پروکسی عمومی"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage(
      "پروکسی خانگی",
    ),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("امتیاز تقلب"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage(
      "ربات موتور جستجو",
    ),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("سرور"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("تقریباً همه"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("بسیار کم"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("بخشی"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("منبع"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("گره خروجی Tor"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("ریسک بسیار بالا"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("پروکسی وب"),
    "ipRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "هر خط یک محدوده همراه با طول پیشوند، IPv4 یا IPv6",
    ),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / ماسک"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "نشانی سرور، مثلاً 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "نشانی سرور را وارد کنید",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage(
      "نشانی‌های این دستگاه",
    ),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("نرخ ارسال"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("دوطرفه"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("کلاینت"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("دستورهای iperf3"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("در حال اتصال…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("جهت"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("آزمون تمام شد"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("مدت"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "سرور مشغول آزمون دیگری است. بعداً دوباره تلاش کنید",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "آزمون قطع شد",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی سرور ممکن نشد",
    ),
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "پاسخ نامعتبر است؛ ممکن است طرف مقابل سرور iPerf3 نباشد",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "اتصال رد شد. مطمئن شوید سرور iPerf3 در حال اجراست",
    ),
    "iperfErrorServer": m50,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "زمان اتصال تمام شد. نشانی و شبکه را بررسی کنید",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "دست‌دهی UDP ناموفق بود؛ شاید دیوارهٔ آتش آن را مسدود کرده باشد",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "دسترسی به سرور ممکن نیست",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "اگر دستگاه‌های دیگر نمی‌توانند وصل شوند، اتصال‌های ورودی هستهٔ Bettbox را در دیوارهٔ آتش سیستم مجاز کنید.",
    ),
    "iperfLostPackets": m51,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "نشانی شبکهٔ محلی یافت نشد. از اتصال Wi-Fi یا شبکهٔ سیمی مطمئن شوید",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("جریان‌ها"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("طرف مقابل"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("پورت"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "پورتی بین ۱ تا ۶۵۵۳۵ وارد کنید",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("پروتکل"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "نشانی سرور را وارد کنید یا کد QR را اسکن کنید",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("دریافت"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("نتیجه"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("آزمون دوباره"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("ارسال مجدد"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("تأخیر رفت‌وبرگشت"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("در حال آزمون"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("اسکن برای اتصال"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "با Bettbox در دستگاه دیگر اسکن کنید تا با یک لمس وصل شوید",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "این کد QR اتصال iPerf3 نیست",
    ),
    "iperfScanned": m52,
    "iperfSeconds": m53,
    "iperfSend": MessageLookupByLibrary.simpleMessage("ارسال"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("سرور"),
    "iperfServerListening": m54,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("سرور اجرا نمی‌شود"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "پس از راه‌اندازی، دستگاه‌های دیگر با اسکن کد QR یا وارد کردن نشانی این دستگاه وصل می‌شوند",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("راه‌اندازی سرور"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("توقف سرور"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "سرور فقط وقتی این صفحه باز است اجرا می‌شود و با خروج متوقف می‌شود. در این مدت صفحه روشن می‌ماند.",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("شروع آزمون"),
    "iperfStreams": m55,
    "iperfTest": MessageLookupByLibrary.simpleMessage("ابزار iPerf3"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "اندازه‌گیری پهنای باند بین دستگاه‌های شبکهٔ محلی، سازگار با iperf3",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("سرعت"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("حجم"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "پورت UDP در حال استفاده است؛ فقط آزمون TCP ممکن است.",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage(
      "در انتظار اتصال کلاینت",
    ),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "دریافت ترافیک IPv6 فعال باشد",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "ورودی IPv6 مجاز باشد",
    ),
    "isp": MessageLookupByLibrary.simpleMessage("ارائه‌دهنده اینترنت"),
    "itemPerLineCommaTip": MessageLookupByLibrary.simpleMessage(
      "هر مورد در یک خط، یا جداشده با ویرگول",
    ),
    "itemPerLineTip": MessageLookupByLibrary.simpleMessage("هر مورد در یک خط"),
    "itemsCount": m56,
    "joinGroups": MessageLookupByLibrary.simpleMessage(
      "افزودن به گروه‌های پراکسی",
    ),
    "just": MessageLookupByLibrary.simpleMessage("همین الان"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "فاصله زمانی TCP Keep-Alive",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("نمایش دائمی در Dock"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش آیکون برنامه در Dock",
    ),
    "key": MessageLookupByLibrary.simpleMessage("کلید"),
    "keywordMultiple": MessageLookupByLibrary.simpleMessage("چند کلیدواژه"),
    "keywordSingle": MessageLookupByLibrary.simpleMessage("یک کلیدواژه"),
    "keywords": MessageLookupByLibrary.simpleMessage("کلیدواژه‌ها"),
    "lanFirewallTip": MessageLookupByLibrary.simpleMessage(
      "تا زمانی که دیوارهٔ آتش سیستم اجازه ندهد، دستگاه‌های شبکهٔ محلی نمی‌توانند به هستهٔ Bettbox وصل شوند. قانونی اضافه شود که فقط به دستگاه‌های زیرشبکهٔ محلی اجازه دهد؟ تأیید مدیر لازم است.",
    ),
    "lanSharing": MessageLookupByLibrary.simpleMessage(
      "اشتراک‌گذاری در شبکه محلی",
    ),
    "landingNode": MessageLookupByLibrary.simpleMessage("گره خروجی"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "از طریق پراکسی پیشین انتخاب‌شده متصل و به گروه‌های پراکسی انتخاب‌شده افزوده می‌شود",
    ),
    "language": MessageLookupByLibrary.simpleMessage("زبان"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "مجموعه‌های قوانین بزرگ حافظه بیشتری مصرف می‌کنند",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage("آخرین ویرایش"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("آخرین ساخت"),
    "layout": MessageLookupByLibrary.simpleMessage("چیدمان"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("کلیک چپ"),
    "light": MessageLookupByLibrary.simpleMessage("روشن"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("فقط اختصاصی"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("شکستن خطوط"),
    "list": MessageLookupByLibrary.simpleMessage("فهرست"),
    "listen": MessageLookupByLibrary.simpleMessage("شنود"),
    "local": MessageLookupByLibrary.simpleMessage("محلی"),
    "localAutoGroup": MessageLookupByLibrary.simpleMessage("انتخاب خودکار"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری داده‌ها در فایل محلی",
    ),
    "localFile": MessageLookupByLibrary.simpleMessage("فایل محلی"),
    "localNetworkPermissionTip": MessageLookupByLibrary.simpleMessage(
      "دسترسی شبکهٔ محلی به مجوز «شبکهٔ محلی» نیاز دارد. آن را در تنظیمات سیستم برای Bettbox فعال کنید.",
    ),
    "localNodeDesc": MessageLookupByLibrary.simpleMessage(
      "اتصال مستقیم؛ به‌طور خودکار به گروه‌های این پروفایل افزوده می‌شود",
    ),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("میانگین"),
    "localPingBytes": m57,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("درگاه بسته است"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("تعداد"),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping تمام شد"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "این سیستم اجازه ارسال ICMP نمی‌دهد. از Ping با TCP یا UDP استفاده کنید",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "ارسال بسته‌های Ping ممکن نیست",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "دامنه پیدا نشد",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage("ارسال ناموفق"),
    "localPingFrom": m58,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("دروازه"),
    "localPingListLimit": m59,
    "localPingMax": MessageLookupByLibrary.simpleMessage("بیشینه"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("کمینه"),
    "localPingReady": MessageLookupByLibrary.simpleMessage(
      "یک مقصد انتخاب کنید و شروع کنید",
    ),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("دریافت‌شده"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage(
      "در حال یافتن نشانی",
    ),
    "localPingResult": MessageLookupByLibrary.simpleMessage("نتیجه Ping"),
    "localPingRttSummary": m60,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("در حال Ping"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("ارسال‌شده"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("اندازه بسته"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("شروع Ping"),
    "localPingStats": m61,
    "localPingSummary": m62,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage(
      "دامنه یا نشانی IP",
    ),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "Ping با TCP زمان برقراری اتصال را می‌سنجد. رد شدن اتصال هم یعنی میزبان در دسترس است",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage(
      "پایان مهلت درخواست",
    ),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "درگاه ۵۳ یک پرس‌وجوی DNS می‌فرستد و منتظر پاسخ می‌ماند. بیشتر درگاه‌های دیگر پاسخ نمی‌دهند، پس پایان مهلت به معنای قطع بودن نیست",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage(
      "مقصد در دسترس نیست",
    ),
    "localProfile": MessageLookupByLibrary.simpleMessage("پروفایل من"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "بازیابی داده‌ها از فایل محلی",
    ),
    "localSelectGroup": MessageLookupByLibrary.simpleMessage("انتخاب گره"),
    "locate": MessageLookupByLibrary.simpleMessage("موقعیت"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("قفل کردن گره"),
    "log": MessageLookupByLibrary.simpleMessage("گزارش"),
    "logAiSearch": MessageLookupByLibrary.simpleMessage("جستجوی هوش مصنوعی"),
    "logLevel": MessageLookupByLibrary.simpleMessage("سطح گزارش"),
    "logLevelDebugHint": m63,
    "logcat": MessageLookupByLibrary.simpleMessage("ثبت گزارش‌ها"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش ورودی گزارش‌ها در صورت فعال بودن",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("گزارش‌ها"),
    "logsDesc": MessageLookupByLibrary.simpleMessage(
      "مشاهده گزارش‌های ثبت شده",
    ),
    "logsTest": MessageLookupByLibrary.simpleMessage("تست گزارش‌ها"),
    "lookupDnsGuide": MessageLookupByLibrary.simpleMessage(
      "DNS نام دامنه را به نشانی IP تبدیل می‌کند. روش تفکیک و نوع رکورد را انتخاب و سپس جستجو کنید. با روشن کردن «مقایسه» نتیجه چند DNS را هم‌زمان می‌بینید",
    ),
    "lookupDnsGuideTitle": MessageLookupByLibrary.simpleMessage(
      "بررسی نتیجه DNS",
    ),
    "lookupDnsHelp": MessageLookupByLibrary.simpleMessage(
      "DNS نام دامنه را به نشانی IP تبدیل می‌کند و پاسخ سرورهای مختلف ممکن است متفاوت باشد",
    ),
    "lookupHelpAddress": MessageLookupByLibrary.simpleMessage(
      "نشانی IPv4 / IPv6 دامنه",
    ),
    "lookupHelpAsn": MessageLookupByLibrary.simpleMessage(
      "شماره شبکه که نشان می‌دهد IP متعلق به کدام سازمان است",
    ),
    "lookupHelpBundle": MessageLookupByLibrary.simpleMessage(
      "مسیر مجموعه درون بسته داخلی قوانین که می‌توانید همان را در پیکربندی بنویسید",
    ),
    "lookupHelpChain": MessageLookupByLibrary.simpleMessage(
      "همه مراحل از گروه پروکسی تا گره نهایی",
    ),
    "lookupHelpCname": MessageLookupByLibrary.simpleMessage(
      "نام مستعار؛ یعنی دامنه به دامنه دیگری اشاره می‌کند",
    ),
    "lookupHelpCustom": MessageLookupByLibrary.simpleMessage(
      "از سرور DNS دلخواه شما استفاده می‌کند",
    ),
    "lookupHelpDomesticIp": MessageLookupByLibrary.simpleMessage(
      "IPای که سایت‌های داخل چین می‌بینند",
    ),
    "lookupHelpFollow": MessageLookupByLibrary.simpleMessage(
      "از تنظیمات DNS پیکربندی فعلی استفاده می‌کند. پروکسی باید در حال اجرا باشد",
    ),
    "lookupHelpGeoip": MessageLookupByLibrary.simpleMessage(
      "مجموعه‌هایی از بازه‌های IP؛ برای نمونه telegram نشانی سرورهای Telegram را در بر دارد",
    ),
    "lookupHelpGeosite": MessageLookupByLibrary.simpleMessage(
      "مجموعه‌هایی از دامنه‌ها؛ برای نمونه youtube دامنه‌های مرتبط با YouTube را در بر دارد",
    ),
    "lookupHelpLocal": MessageLookupByLibrary.simpleMessage(
      "IP این دستگاه در شبکه محلی",
    ),
    "lookupHelpMatch": MessageLookupByLibrary.simpleMessage(
      "قوانین از بالا به پایین بررسی می‌شوند و پس از اولین تطبیق، بررسی متوقف می‌شود",
    ),
    "lookupHelpNodeIp": MessageLookupByLibrary.simpleMessage(
      "IPای که سایت‌ها هنگام اتصال از طریق پروکسی می‌بینند",
    ),
    "lookupHelpOutbound": MessageLookupByLibrary.simpleMessage(
      "گرهی که این سایت در نهایت از آن استفاده می‌کند. «مستقیم» یعنی از پروکسی عبور نمی‌کند",
    ),
    "lookupHelpPort": MessageLookupByLibrary.simpleMessage(
      "برخی قوانین به پروتکل و پورت وابسته‌اند. برای وب‌سایت‌های معمولی TCP 443 کافی است",
    ),
    "lookupHelpReferenced": MessageLookupByLibrary.simpleMessage(
      "پیکربندی فعلی هم‌اکنون از این مجموعه استفاده می‌کند",
    ),
    "lookupHelpResolve": MessageLookupByLibrary.simpleMessage(
      "دامنه فقط زمانی به IP تبدیل می‌شود که قانونی برای تصمیم‌گیری به IP نیاز داشته باشد",
    ),
    "lookupHelpRisk": MessageLookupByLibrary.simpleMessage(
      "روی نماد سپر بزنید تا ببینید این IP به‌عنوان پروکسی یا پرخطر علامت خورده است یا نه",
    ),
    "lookupHelpSystem": MessageLookupByLibrary.simpleMessage(
      "از DNS تنظیم‌شده روی همین دستگاه استفاده می‌کند",
    ),
    "lookupHelpTap": MessageLookupByLibrary.simpleMessage("ضربه روی نتیجه"),
    "lookupHelpTapDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض فهرست قوانین باز می‌شود. در تنظیمات بالای صفحه می‌توانید آن را به کپی پیوند تغییر دهید",
    ),
    "lookupHelpTtl": MessageLookupByLibrary.simpleMessage(
      "مدت زمانی که نتیجه می‌تواند در حافظه نهان بماند، بر حسب ثانیه",
    ),
    "lookupIpHelp": MessageLookupByLibrary.simpleMessage(
      "موقعیت و ارائه‌دهنده IP را نشان می‌دهد. دامنه ابتدا به IP تبدیل می‌شود و اگر کادر خالی باشد IP خودتان نمایش داده می‌شود",
    ),
    "lookupMrsGuide": MessageLookupByLibrary.simpleMessage(
      "MRS مخفف Mihomo Rule Set است؛ مجموعه‌ای از قوانین که سایت‌ها یا IPهای هم‌نوع را کنار هم جمع می‌کند. دامنه یا IP را وارد کنید تا ببینید در کدام مجموعه‌ها آمده است و هنگام نوشتن قوانین مستقیماً از آن‌ها استفاده کنید",
    ),
    "lookupMrsGuideTitle": MessageLookupByLibrary.simpleMessage(
      "یافتن مجموعه‌های قوانین",
    ),
    "lookupMrsHelp": MessageLookupByLibrary.simpleMessage(
      "MRS مخفف Mihomo Rule Set و به معنی مجموعه قوانین است. سایت‌ها یا IPهای هم‌نوع را در یک فایل جمع می‌کند تا یک قانون کل گروه را پوشش دهد",
    ),
    "lookupRuleGuide": MessageLookupByLibrary.simpleMessage(
      "یک اتصال را شبیه‌سازی و قوانین پیکربندی فعلی را یکی‌یکی بررسی می‌کند تا نشان دهد این سایت از کدام گره می‌رود و کدام قانون آن را تعیین کرده است. این فقط شبیه‌سازی است و سایت واقعاً باز نمی‌شود",
    ),
    "lookupRuleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "بررسی مسیر ترافیک",
    ),
    "lookupRuleHelp": MessageLookupByLibrary.simpleMessage(
      "یک اتصال را شبیه‌سازی و قوانین پیکربندی فعلی را یکی‌یکی بررسی می‌کند، بدون آن‌که سایت واقعاً باز شود",
    ),
    "loopback": MessageLookupByLibrary.simpleMessage(
      "ابزار رفع محدودیت Loopback",
    ),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "رفع محدودیت Loopback برای برنامه‌های UWP",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("باز"),
    "managedMode": MessageLookupByLibrary.simpleMessage("حالت مدیریت‌شده"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "ساخت گروه‌های پروکسی و قوانین با اسکریپت داخلی",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "اگر پراکسی پیشین وجود نداشته باشد، گره به‌صورت عادی استفاده می‌شود.",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage("گزینه‌های پیش‌فرض"),
    "managedOptionsDesc": m64,
    "manualInput": MessageLookupByLibrary.simpleMessage("ورود دستی"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("دریافت مجدد IP"),
    "matchRuleTip": MessageLookupByLibrary.simpleMessage(
      "شامل MATCH است؛ قوانین بعد از آن اعمال نمی‌شوند",
    ),
    "maximize": MessageLookupByLibrary.simpleMessage("بزرگ کردن"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("همهٔ نودها"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "همهٔ نودها به‌جز DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("تست"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage(
      "نودی برای آزمون وجود ندارد",
    ),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage(
      "انتخاب محدودهٔ آزمون",
    ),
    "mediaBatchSummary": m65,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("آزمون گروهی نودها"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("تست اتصال"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "نمایش آیکون‌های رنگی به‌صورت پیش‌فرض",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage(
      "جزئیات تست اتصال",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage(
      "تنظیمات نمایش",
    ),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "نمایش جزئیات بیشتر IP",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage(
      "تنظیمات متفرقه",
    ),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "موارد بیشتر آنلاک استریم",
    ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "پین کردن حداکثر ۳ مورد در ویجت",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "تازه‌سازی جزئی بر اساس دسته‌بندی فعلی",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی خودکار هنگام تغییر گره",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "حداکثر می‌توانید ۳ مورد را انتخاب کنید",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("قفل‌گشایی شده"),
    "medianDelay": MessageLookupByLibrary.simpleMessage("میانه"),
    "medianValue": m66,
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage(
      "حافظه از قبل بهینه است",
    ),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage(
      "حافظه و زمان اجرا",
    ),
    "memoryFreed": m67,
    "memoryInfo": MessageLookupByLibrary.simpleMessage("اطلاعات حافظه"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "مقادیر حافظه نشان داده شده صرفاً مربوط به حافظه دینامیک هسته بوده و تمام حافظه برنامه نیست (جهت اطلاع).",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("ادغام اشتراک‌ها"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "چند اشتراک را ادغام کنید و پیکربندی مسیریابی را یکجا مدیریت کنید",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "برای ادغام حداقل دو پروفایل لازم است",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("ادغام‌شده"),
    "mergedSubscriptionName": m68,
    "messageTest": MessageLookupByLibrary.simpleMessage("تست پیام"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "این یک پیام تستی است.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("حداقل"),
    "minimize": MessageLookupByLibrary.simpleMessage("کوچک کردن"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "مینیمایز هنگام خروج",
    ),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "تغییر رفتار پیش‌فرض بستن پنجره",
    ),
    "minutes": m69,
    "mixedPort": MessageLookupByLibrary.simpleMessage("پورت ترکیبی (Mixed)"),
    "mixedRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "هر خط یک قانون؛ برنامه، دامنه، IP، پورت و غیره قابل ترکیب هستند",
    ),
    "mixedRuleSetWarning": MessageLookupByLibrary.simpleMessage(
      "افزودن قوانین IP ترتیب «اول دامنه، سپس IP» را به هم می‌زند و توصیه نمی‌شود",
    ),
    "mixedRules": MessageLookupByLibrary.simpleMessage("قوانین ترکیبی"),
    "mode": MessageLookupByLibrary.simpleMessage("حالت"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("تک‌رنگ"),
    "months": m70,
    "more": MessageLookupByLibrary.simpleMessage("بیشتر"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("اطلاعات بیشتر IP"),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("کپی URL"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage(
      "BundleMRS داخلی پیدا نشد",
    ),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage(
      "هیچ مجموعه‌ای تطبیق نیافت",
    ),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "بارگذاری مجموعه قوانین ناموفق بود",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("در حال استفاده"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage(
      "تفکیک دامنه با قوانین DNS",
    ),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "در حالت روشن، دامنه با تنظیمات فعلی DNS به IP تفکیک می‌شود و آن IP هم تطبیق داده می‌شود",
    ),
    "mrsRules": m71,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("عملکرد ضربه"),
    "mrsVia": m72,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("مشاهده فهرست قوانین"),
    "name": MessageLookupByLibrary.simpleMessage("نام"),
    "nameSort": MessageLookupByLibrary.simpleMessage("مرتب‌سازی بر اساس نام"),
    "nameserver": MessageLookupByLibrary.simpleMessage("سرور نام (Nameserver)"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("تحلیل دامنه‌ها"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("سیاست سرور نام"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "تعیین سیاست DNS برای دامنه‌ها",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("کپی نتیجه"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "پاسخ STUN دریافت نشد؛ ممکن است UDP توسط فایروال، ISP یا نود خروجی مسدود شده باشد.",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "بیشتر برنامه‌های P2P و بازی‌های آنلاین به‌درستی کار می‌کنند. این سرور نمی‌تواند دقیقاً مشخص کند کدام یک از NAT1 تا 3 است؛ برای نتیجهٔ دقیق‌تر سرور دیگری را امتحان کنید.",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: هر میزبان خارجی می‌تواند متصل شود؛ بهترین حالت برای P2P، بازی و تماس صوتی.",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "NAT وجود ندارد و دیگران مستقیم به شما دسترسی دارند؛ ایده‌آل برای P2P و بازی.",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: فقط همان آدرس و پورتی که با آن ارتباط گرفته‌اید پاسخ می‌دهد؛ برخی P2P و بازی‌ها به رله نیاز دارند.",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: فقط آدرس‌هایی که با آن‌ها ارتباط گرفته‌اید می‌توانند پاسخ دهند؛ بیشتر P2P و بازی‌ها کار می‌کنند.",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: برای هر مقصد پورت متفاوتی نگاشت می‌شود؛ اتصال مستقیم P2P دشوار است و معمولاً رله لازم است.",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "تعیین نوع NAT ممکن نشد.",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "اتصال به سرور STUN ممکن نشد",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "خروجی انتخاب‌شده از UDP پشتیبانی نمی‌کند",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("IP خارجی"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("پورت خارجی"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("رفتار فیلتر"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("IP محلی"),
    "natMapping": MessageLookupByLibrary.simpleMessage("رفتار نگاشت"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("وابسته به آدرس"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage(
      "وابسته به آدرس و پورت",
    ),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage(
      "وابسته به مقصد",
    ),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage(
      "مستقل از مقصد",
    ),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("اتصال"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("فیلتر"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("نگاشت"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("حفظ پورت"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("حفظ می‌شود"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "هنگام استفاده از پروکسی، نتیجه مربوط به NAT سمت نود خروجی است، نه شبکه محلی شما.",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("تصادفی"),
    "natReady": MessageLookupByLibrary.simpleMessage(
      "برای شروع دکمه زیر را بزنید",
    ),
    "natResult": MessageLookupByLibrary.simpleMessage("نتیجه تشخیص"),
    "natRetest": MessageLookupByLibrary.simpleMessage("تشخیص مجدد"),
    "natServer": MessageLookupByLibrary.simpleMessage("سرور STUN"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("سرور سفارشی"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "میزبان:پورت، مثلاً stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "میزبان:پورت معتبر وارد کنید",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("شروع تشخیص"),
    "natTest": MessageLookupByLibrary.simpleMessage("تشخیص NAT"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "بررسی نوع NAT، آدرس خارجی و اتصال UDP",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("نوع NAT"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP مسدود است"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("Cone NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("Full Cone NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("اتصال مستقیم عمومی"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "Port Restricted Cone NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage(
      "Restricted Cone NAT",
    ),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("Symmetric NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("نامشخص"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "بازخورد حرکتی",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "فعال‌سازی انیمیشن‌ها و بازخورد لمسی بیشتر",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("اتصالات"),
    "navTools": MessageLookupByLibrary.simpleMessage("ابزارها"),
    "network": MessageLookupByLibrary.simpleMessage("شبکه"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("تغییر تنظیمات شبکه"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("تست شبکه"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "خطای شبکه، لطفاً بعداً دوباره امتحان کنید",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("ترمیم شبکه"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "رفع مشکل آیکون کره زمین شبکه سیستم",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("رابط شبکه"),
    "networkLookup": MessageLookupByLibrary.simpleMessage("جستجوی شبکه"),
    "networkLookupDesc": MessageLookupByLibrary.simpleMessage(
      "قوانین، DNS، مجموعه‌های قوانین و اطلاعات دامنه یا IP",
    ),
    "networkMatch": MessageLookupByLibrary.simpleMessage("تطبیق شبکه"),
    "networkMatchCellular": MessageLookupByLibrary.simpleMessage(
      "دادهٔ همراه (فقط Android)",
    ),
    "networkMatchCidr": MessageLookupByLibrary.simpleMessage(
      "محدودهٔ IP داخلی دستگاه",
    ),
    "networkMatchExampleDesc": MessageLookupByLibrary.simpleMessage(
      "وقتی IP دستگاه در محدودهٔ 192.168.10.0/24 باشد یا دروازه 192.168.60.1 باشد، پروکسی متوقف می‌شود",
    ),
    "networkMatchGateway": MessageLookupByLibrary.simpleMessage("IP دروازه"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "IP یا CIDR یا Gateway:IP/CIDR",
    ),
    "networkMatchIp": MessageLookupByLibrary.simpleMessage("IP داخلی دستگاه"),
    "networkMatchRule": MessageLookupByLibrary.simpleMessage(
      "موارد را با ویرگول انگلیسی جدا کنید، حداکثر ۵ مورد. تطبیق با هر یک از آن‌ها کافی است. در Gateway و Cellular بزرگی و کوچکی حروف مهم نیست",
    ),
    "networkMatchTip": MessageLookupByLibrary.simpleMessage(
      "هنگام اتصال به شبکهٔ منطبق، پروکسی متوقف و پس از ترک آن خودکار دوباره شروع می‌شود؛ مناسب محیط‌هایی که روتر یا دستگاه مشابه از قبل پروکسی دارد",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("سرعت شبکه"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage(
      "اعلان سرعت",
    ),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش سرعت شبکه و اشتراک در نوار اعلان",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("نوع شبکه"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("خنثی"),
    "newLogsCount": m73,
    "noAnimation": MessageLookupByLibrary.simpleMessage("پیش‌فرض"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "فایل پشتیبان پیدا نشد",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("داده‌ای موجود نیست"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("بدون کلید میانبر"),
    "noIcon": MessageLookupByLibrary.simpleMessage("بدون آیکون"),
    "noInfo": MessageLookupByLibrary.simpleMessage("اطلاعاتی موجود نیست"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage(
      "گزارشی مطابق فیلتر یافت نشد",
    ),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage(
      "اطلاعات بیشتری موجود نیست",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("بدون شبکه"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage(
      "برنامه‌های بدون شبکه",
    ),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("بدون پیشوند"),
    "noProxy": MessageLookupByLibrary.simpleMessage("بدون پروکسی"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً یک پروفایل معتبر ایجاد یا اضافه کنید",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("عدم تحلیل IP"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "وضعیتی یافت نشد",
    ),
    "noUsageData": MessageLookupByLibrary.simpleMessage("بدون آمار مصرف"),
    "node": MessageLookupByLibrary.simpleMessage("گره"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "پیوند اشتراک، Base64 و قطعه YAML پشتیبانی می‌شود",
    ),
    "nodeDns": MessageLookupByLibrary.simpleMessage("DNS خصوصی گره‌ها"),
    "nodeDnsDesc": MessageLookupByLibrary.simpleMessage(
      "حفظ سیاست تفکیک DNS خصوصی پروفایل",
    ),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("استثنای نودها"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "حذف نودهای مطابقت یافته با عبارت",
    ),
    "nodeExclusionExample": MessageLookupByLibrary.simpleMessage(
      "Traffic|Expire|剩余|到期",
    ),
    "nodeExclusionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "نودهایی را که اشتراک برای نمایش ترافیک و تاریخ انقضا به کار می‌برد حذف می‌کند",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|ایران|🇮🇷",
    ),
    "nodeExclusionRule": MessageLookupByLibrary.simpleMessage(
      "کلیدواژه‌ها را با | جدا کنید، نه ویرگول. عبارت باقاعده هم پشتیبانی می‌شود. بزرگی و کوچکی حروف مهم است و HK با hk مطابقت ندارد",
    ),
    "nodeExclusionTip": MessageLookupByLibrary.simpleMessage(
      "نودهایی را که نامشان کلیدواژه را دارد در همه پروفایل‌ها پنهان می‌کند",
    ),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage(
      "خواندن گره‌ها از فایل",
    ),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage(
      "گره معتبری یافت نشد",
    ),
    "nodeImportFullConfig": MessageLookupByLibrary.simpleMessage(
      "لطفاً با لینک‌های اشتراک استاندارد یا YAML وارد کنید",
    ),
    "nodeImportInnerFormat": MessageLookupByLibrary.simpleMessage(
      "لطفاً با لینک اشتراک URI استاندارد وارد کنید",
    ),
    "nodeImportSkipped": m74,
    "nodeImportSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "لطفاً لینک‌های اشتراک معمولی را در صفحهٔ پروفایل‌ها وارد کنید",
    ),
    "nodeImportUnsupportedScheme": m75,
    "nodeImportUnsupportedTransport": m76,
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "پیوندهای اشتراک‌گذاری، Base64 و YAML پشتیبانی می‌شوند",
    ),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("پیشوند گره"),
    "nodePrefixValue": m77,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "اسکن کد QR اشتراک گره",
    ),
    "nodeRole": MessageLookupByLibrary.simpleMessage("کاربرد گره"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage(
      "اشتراک‌گذاری گره (URI)",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("در دسترس نیست"),
    "nodesAdded": m78,
    "nodesSort": MessageLookupByLibrary.simpleMessage("مرتب‌سازی گره‌ها"),
    "nonManagedRuleTip": MessageLookupByLibrary.simpleMessage(
      "قانون فقط به پروفایل فعلی افزوده شد",
    ),
    "none": MessageLookupByLibrary.simpleMessage("هیچکدام"),
    "normalRange": MessageLookupByLibrary.simpleMessage("عادی"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("توصیه نمی‌شود"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "گروه پروکسی فعلی قابل انتخاب نیست",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("مسدود"),
    "notification": MessageLookupByLibrary.simpleMessage("اعلان‌ها"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage(
      "اولویت بالا",
    ),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "اعلان با اولویت بالا در پیش‌زمینه",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "اعلان‌های با اولویت بالا می‌توانند مشکلات زنده نگه داشتن پس‌زمینه را در برخی سیستم‌ها کاهش دهند. اگر سرویس شما به درستی کار می‌کند، پیشنهاد می‌شود خاموش بماند. آیا فعال شود؟",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("همگام‌سازی زمان NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از سرویس زمان NTP",
    ),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("فاصله بروزرسانی"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("پورت"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("سرور"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("وضعیت"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "فعالسازی سرویس زمان NTP",
    ),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "گره‌ای وجود ندارد، ابتدا یک گره اضافه کنید",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "هیچ پروفایلی یافت نشد. لطفاً یکی اضافه کنید",
    ),
    "nullTip": m79,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage(
      "هیچ اتصال UDP وجود ندارد",
    ),
    "numberRangeInvalid": m80,
    "numberTip": m81,
    "oneColumn": MessageLookupByLibrary.simpleMessage("۱ ستون"),
    "onePerLineTip": MessageLookupByLibrary.simpleMessage(
      "هر مورد در یک خط؛ چسباندن قوانین کامل هم ممکن است",
    ),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("پنل آنلاین"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("فقط آیکون"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage(
      "فقط برنامه‌های جانبی",
    ),
    "onlyShow": m82,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "آمار ترافیک پروکسی",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "محاسبه ترافیک فقط برای پروکسی‌ها",
    ),
    "openDashboard": m83,
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("باز کردن گیت‌وی"),
    "openSettings": MessageLookupByLibrary.simpleMessage("باز کردن تنظیمات"),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("سازمان / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("گزینه‌ها"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage(
      "سازمان / دامنه",
    ),
    "other": MessageLookupByLibrary.simpleMessage("سایر"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("ابزارهای پیشرفته"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "تغییر تنظیمات ابزارهای پیشرفته",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("حالت خروجی"),
    "overlayAddRoutingRules": MessageLookupByLibrary.simpleMessage(
      "افزودن قوانین مسیریابی",
    ),
    "overlayAutoConnect": MessageLookupByLibrary.simpleMessage(
      "اتصال هنگام شروع",
    ),
    "overlayAutoConnectDesc": MessageLookupByLibrary.simpleMessage(
      "بلافاصله پس از شروع پراکسی یا بارگذاری مجدد پیکربندی به شبکه بپیوندد",
    ),
    "overlayCommentEasytierDhcp": MessageLookupByLibrary.simpleMessage(
      "تخصیص خودکار نشانی IPv4 یا تنظیم دستی با ipv4",
    ),
    "overlayCommentEasytierNetwork": MessageLookupByLibrary.simpleMessage(
      "الزامی؛ نام و رمز شبکه که با همتایان یکسان است",
    ),
    "overlayCommentEasytierPeers": MessageLookupByLibrary.simpleMessage(
      "همتای ورودی؛ قابل جایگزینی با سرور شخصی",
    ),
    "overlayCommentHostname": MessageLookupByLibrary.simpleMessage(
      "نام دستگاه نمایش‌داده‌شده در شبکه",
    ),
    "overlayCommentTailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "پذیرش مسیرهای زیرشبکهٔ اعلام‌شده توسط همتایان",
    ),
    "overlayCommentTailscaleAuthKey": MessageLookupByLibrary.simpleMessage(
      "اختیاری؛ برای ورود از کارت وضعیت خالی بگذارید",
    ),
    "overlayCommentZerotierNetwork": MessageLookupByLibrary.simpleMessage(
      "الزامی؛ شناسهٔ ۱۶ کاراکتری شبکه را از کنسول ZeroTier کپی کنید",
    ),
    "overlayConnect": MessageLookupByLibrary.simpleMessage("اتصال"),
    "overlayConnected": MessageLookupByLibrary.simpleMessage("متصل"),
    "overlayDevice": MessageLookupByLibrary.simpleMessage("این دستگاه"),
    "overlayError": MessageLookupByLibrary.simpleMessage("خطا"),
    "overlayHelp": MessageLookupByLibrary.simpleMessage("راهنما"),
    "overlayHelpEasytier1": MessageLookupByLibrary.simpleMessage(
      "مقادیر network-name، network-secret و peers را هماهنگ با دستگاه‌های دیگر پر و ذخیره کنید و در وضعیت شبکه روی «اتصال» بزنید",
    ),
    "overlayHelpEasytier2": MessageLookupByLibrary.simpleMessage(
      "نیازی به ورود وب یا تأیید نیست؛ پس از اتصال، نشانی این دستگاه و همتایان نمایش داده می‌شوند",
    ),
    "overlayHelpEasytier3": MessageLookupByLibrary.simpleMessage(
      "روی «افزودن قوانین مسیریابی» بزنید تا زیرشبکه‌های شبکه به این گره هدایت شوند (فقط IPv4 پشتیبانی می‌شود)",
    ),
    "overlayHelpTailscale1": MessageLookupByLibrary.simpleMessage(
      "ذخیره کنید و سپس در بخش وضعیت شبکه روی «اتصال» بزنید (auth-key می‌تواند خالی بماند)",
    ),
    "overlayHelpTailscale2": MessageLookupByLibrary.simpleMessage(
      "روی «ورود» بزنید تا در مرورگر احراز هویت شود؛ در صورت نیاز دستگاه را در کنسول مدیر تأیید کنید",
    ),
    "overlayHelpTailscale3": MessageLookupByLibrary.simpleMessage(
      "پس از اتصال روی «افزودن قوانین مسیریابی» بزنید تا زیرشبکه‌های Tailnet به این گره هدایت شوند",
    ),
    "overlayHelpTitle": m84,
    "overlayHelpZerotier1": MessageLookupByLibrary.simpleMessage(
      "شناسهٔ ۱۶ کاراکتری شبکه را وارد و ذخیره کنید، سپس در وضعیت شبکه روی «اتصال» بزنید",
    ),
    "overlayHelpZerotier2": MessageLookupByLibrary.simpleMessage(
      "برای شبکه‌های خصوصی، شناسهٔ دستگاه نمایش‌داده‌شده را در کنسول ZeroTier تأیید کنید",
    ),
    "overlayHelpZerotier3": MessageLookupByLibrary.simpleMessage(
      "پس از تأیید و اتصال روی «افزودن قوانین مسیریابی» بزنید تا زیرشبکه‌های شبکه به این گره هدایت شوند",
    ),
    "overlayIdle": MessageLookupByLibrary.simpleMessage(
      "شروع نشده، در اولین استفاده خودکار وصل می‌شود",
    ),
    "overlayLogin": MessageLookupByLibrary.simpleMessage("ورود"),
    "overlayNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "در انتظار تأیید مدیر",
    ),
    "overlayNeedsLogin": MessageLookupByLibrary.simpleMessage("نیاز به ورود"),
    "overlayOffline": MessageLookupByLibrary.simpleMessage("آفلاین"),
    "overlayOnline": MessageLookupByLibrary.simpleMessage("آنلاین"),
    "overlayPeers": MessageLookupByLibrary.simpleMessage("همتایان"),
    "overlayRelay": MessageLookupByLibrary.simpleMessage("رله"),
    "overlayRoutes": MessageLookupByLibrary.simpleMessage("زیرشبکه‌ها"),
    "overlayRoutingTip": MessageLookupByLibrary.simpleMessage(
      "برای دسترسی به دستگاه‌های این شبکه، قانونی اضافه کنید که نشانی آن‌ها را به این گره بفرستد",
    ),
    "overlayRulesExist": MessageLookupByLibrary.simpleMessage(
      "قوانین مسیریابی از قبل وجود دارند",
    ),
    "overlayStarting": MessageLookupByLibrary.simpleMessage("در حال اتصال"),
    "overlayStatus": MessageLookupByLibrary.simpleMessage("وضعیت شبکه"),
    "overlayUnloaded": MessageLookupByLibrary.simpleMessage(
      "بارگذاری نشده، پس از ذخیره و تزریق اعمال می‌شود",
    ),
    "overlayUnsupported": MessageLookupByLibrary.simpleMessage(
      "فقط در نسخهٔ استاندارد پشتیبانی می‌شود",
    ),
    "override": MessageLookupByLibrary.simpleMessage("اورراید"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "اورراید تنظیمات پروکسی",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "جایگزینی آدرس مقصد",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از نتیجه اسنیفر برای آدرس مقصد",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("اورراید DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات DNS پروفایل",
    ),
    "overrideDnsInactive": MessageLookupByLibrary.simpleMessage(
      "با فعال بودن حالت مدیریت‌شده یا اسکریپت اورراید، از DNS داخلی استفاده می‌شود و گزینه‌های بازنویسی زیر دیگر اعمال نمی‌شوند",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "اورراید تنظیمات آزمایشی",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات آزمایشی پروفایل",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("اورراید NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات NTP پروفایل",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("اورراید Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات Sniffer پروفایل",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage(
      "جایگزینی آدرس تست",
    ),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("اورراید تونل"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات تونل پروفایل",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "مجوز رد شد. امکان دسترسی به لیست برنامه‌ها وجود ندارد.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "برای دسترسی به لیست برنامه‌ها مجوز لازم است. آیا موافقید؟",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("پالت"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage(
      "تحلیل اتصالات IP خالص",
    ),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "تحلیل اتصالات مستقیم IP",
    ),
    "password": MessageLookupByLibrary.simpleMessage("رمز عبور"),
    "paste": MessageLookupByLibrary.simpleMessage("جایگذاری"),
    "phosphorIcons": MessageLookupByLibrary.simpleMessage("آیکون‌های Phosphor"),
    "phosphorIconsDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از آیکون‌های مدرن و مینیمال Phosphor",
    ),
    "pianoWave": MessageLookupByLibrary.simpleMessage("موج پیانو"),
    "pick": MessageLookupByLibrary.simpleMessage("انتخاب"),
    "pin": MessageLookupByLibrary.simpleMessage("پین"),
    "pingTrace": MessageLookupByLibrary.simpleMessage("Ping و ردیابی"),
    "pingTraceDesc": MessageLookupByLibrary.simpleMessage(
      "آزمون مستقیم تأخیر، افت بسته و مسیر گام‌به‌گام",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "لطفاً به WebDAV متصل شوید",
    ),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "لطفاً ابتدا پروکسی سیستم را غیرفعال کنید",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "لطفاً ابتدا حالت TUN را غیرفعال کنید",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "لطفاً نام اسکریپت را وارد کنید",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "لطفاً رمز عبور Admin را وارد کنید",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "لطفاً فایل را آپلود کنید",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "لطفاً تصویر کد QR معتبری آپلود کنید",
    ),
    "port": MessageLookupByLibrary.simpleMessage("پورت"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "لطفاً پورت غیرتکراری وارد کنید",
    ),
    "portInUse": m85,
    "portTip": m86,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("ساعت شنی روان"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage(
      "ساعت شنی ظریف",
    ),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("کلید روشن/خاموش"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "اولویت استفاده از HTTP/3 در DoH",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "لطفاً کلید را فشار دهید",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("پیش‌نمایش"),
    "privacyDesc": MessageLookupByLibrary.simpleMessage(
      "Bettbox هیچ داده شخصی‌ای جمع‌آوری نمی‌کند و همه داده‌های شما روی همین دستگاه می‌ماند. سرویس‌های شخص ثالثی که ممکن است به آن‌ها دسترسی داشته باشد در ادامه آمده‌اند",
    ),
    "privacyNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "موقعیت و جزئیات IP فعلی را با APIهای عمومی و رایگان شخص ثالث بررسی می‌کند (سرویس‌ها ممکن است تغییر کنند و درخواست‌های واقعی ملاک است)\nروش غیرفعال‌سازی: در منوی داشبورد «ویرایش» را بزنید و «تست شبکه» را حذف کنید",
    ),
    "privacyTitle": MessageLookupByLibrary.simpleMessage("حریم خصوصی"),
    "privacyUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "از مخزن متن‌باز رسمی GitHub استفاده می‌کند و فقط پس از اجرای موفق سرویس بررسی انجام می‌شود. هیچ بروزرسانی اجباری وجود ندارد",
    ),
    "privateIp": MessageLookupByLibrary.simpleMessage(
      "آدرس IP خصوصی / شبکه محلی",
    ),
    "process": MessageLookupByLibrary.simpleMessage("فرایند"),
    "processPath": MessageLookupByLibrary.simpleMessage("مسیر فرآیند"),
    "profile": MessageLookupByLibrary.simpleMessage("پروفایل"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("پروفایل و قوانین"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "لطفاً فرمت زمان معتبری وارد کنید",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("لطفاً فاصله زمانی را وارد کنید"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "پروفایل تغییر یافته است. آیا بروزرسانی خودکار غیرفعال شود؟",
    ),
    "profileImportFailed": m87,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً نام پروفایل را وارد کنید",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "خطا در پردازش فایل پروفایل",
    ),
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage(
      "تغییر پیکربندی شبکه",
    ),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً یک آدرس URL معتبر وارد کنید",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً آدرس URL را وارد کنید",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("پروفایل‌ها"),
    "profilesSort": MessageLookupByLibrary.simpleMessage(
      "مرتب‌سازی پروفایل‌ها",
    ),
    "progress": MessageLookupByLibrary.simpleMessage("پردازش"),
    "project": MessageLookupByLibrary.simpleMessage("پروژه"),
    "providers": MessageLookupByLibrary.simpleMessage("ارائه‌دهندگان"),
    "providersCount": m88,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("استان / شهر"),
    "proxies": MessageLookupByLibrary.simpleMessage("پروکسی‌ها"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("گره‌های پروکسی"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("تنظیمات پروکسی"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("زنجیره پروکسی"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("گروه پروکسی"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("گروه‌های پروکسی"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("DNS پروکسی"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "تحلیل دامنه‌های پروکسی",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("پورت پروکسی"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیم پورت گوش به زنگ Clash",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage(
      "ارائه‌دهندگان پروکسی",
    ),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage(
      "مجموعه پروکسی",
    ),
    "pulse": MessageLookupByLibrary.simpleMessage("پالس"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("شبکه تپنده"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("قلب تپنده"),
    "qrcode": MessageLookupByLibrary.simpleMessage("کد QR"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "اسکن کد QR اشتراک یا گره",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی QUIC ECN",
    ),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی ECN در QUIC",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی QUIC GSO",
    ),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی GSO در QUIC",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("اسنیف پورت QUIC"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("پاسخ سریع"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "قطع فوری اتصال‌ها هنگام تغییر شبکه یا نود",
    ),
    "quickScore": MessageLookupByLibrary.simpleMessage("امتیازدهی سریع"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("رنگین‌کمان"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("سرعت لحظه‌ای"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("قابل بازیافت"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage(
      "ثبت سابقه تأخیر",
    ),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "نتایج آزمون به‌صورت محلی تا ۷ روز برای محاسبه سلامت ذخیره می‌شود؛ خاموش کردن همه سوابق را حذف می‌کند",
    ),
    "recoveredProfiles": m89,
    "recoveredProfilesNoUrl": MessageLookupByLibrary.simpleMessage(
      "نشانی پروفایل‌ها در نسخه پشتیبان وجود ندارد. برای به‌روزرسانی خودکار، پروفایل‌ها را ویرایش و نشانی را اضافه کنید",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("بازیابی"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("بازیابی تمام داده‌ها"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "با رمز عبور فعلی رمزگشایی و بازیابی شد",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage(
      "فقط بازیابی پروفایل‌ها",
    ),
    "recoverySkipInvalidProfiles": MessageLookupByLibrary.simpleMessage(
      "پروفایل‌های زیر اعتبارسنجی نشدند. با تأیید، از آن‌ها صرف‌نظر شده و بقیه بازیابی می‌شوند:",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "استراتژی بازیابی",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "حفظ موارد موجود و ادغام بر اساس شناسه",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "پاکسازی موارد فعلی و جایگزینی با پشتیبان",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "سازگار",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "جایگزینی",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage(
      "بازیابی با موفقیت انجام شد",
    ),
    "redirPort": MessageLookupByLibrary.simpleMessage("پورت Redir"),
    "redo": MessageLookupByLibrary.simpleMessage("انجام مجدد"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage(
      "بروزرسانی لیست برنامه‌ها",
    ),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "آیا لیست برنامه‌ها بروزرسانی شود؟",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("عبارت باقاعده (RegEx)"),
    "regenerate": MessageLookupByLibrary.simpleMessage("ساخت دوباره"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage(
      "قالب عبارت باقاعده نامعتبر است",
    ),
    "regionExample": MessageLookupByLibrary.simpleMessage("ترکیه|Turkey|🇹🇷"),
    "regionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "«ترکیه 01» و «Turkey 02» هر دو در ترکیه قرار می‌گیرند",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("گروه‌های منطقه‌ای"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "منطقه‌هایی که گره منطبق ندارند ساخته نمی‌شوند؛ گره‌هایی که با هیچ منطقه‌ای منطبق نیستند به 其他节点 (سایر گره‌ها) می‌روند",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("نام منطقه"),
    "regionRule": MessageLookupByLibrary.simpleMessage(
      "کلیدواژه‌ها را با | جدا کنید، نه ویرگول. عبارت باقاعده هم پشتیبانی می‌شود. بزرگی و کوچکی حروف مهم نیست",
    ),
    "regionTip": MessageLookupByLibrary.simpleMessage(
      "نودهایی که نامشان یکی از کلیدواژه‌ها را داشته باشد در این منطقه قرار می‌گیرند",
    ),
    "registerWarp": MessageLookupByLibrary.simpleMessage("WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "ایجاد گره خروجی Cloudflare WireGuard",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage(
      "ثبت WARP ناموفق بود",
    ),
    "registerWarpTip": m90,
    "regularNode": MessageLookupByLibrary.simpleMessage("گره عادی"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "مستقیماً متصل و به گروه‌های پراکسی انتخاب‌شده افزوده می‌شود",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("مسدود کردن"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("باقی‌مانده"),
    "remote": MessageLookupByLibrary.simpleMessage("از راه دور"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری داده‌ها روی WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "مقصد از راه دور",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "بازیابی داده‌ها از WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("حذف"),
    "rename": MessageLookupByLibrary.simpleMessage("تغییر نام"),
    "replace": MessageLookupByLibrary.simpleMessage("جایگزینی"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("جایگزینی همه"),
    "request": MessageLookupByLibrary.simpleMessage("درخواست"),
    "reset": MessageLookupByLibrary.simpleMessage("بازنشانی"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage(
      "بازنشانی حافظه پنهان آیکون‌ها",
    ),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "حافظه پنهان محلی آیکون‌ها بازنشانی شود؟ این کار ایمن است، زیرا برنامه دوباره آن‌ها را به‌طور خودکار از پیوندهای راه دور دریافت می‌کند.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "آیا از بازنشانی اطمینان دارید؟",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("منابع خارجی"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "مشاهده منابع خارجی یا مجموعه قوانین",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("پیروی از قوانین"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "اتصالات DNS از قوانین پیروی کنند",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("راه‌اندازی مجدد"),
    "restartApp": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی مجدد برنامه",
    ),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "آیا هسته به صورت دستی راه‌اندازی مجدد شود؟",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی مجدد هسته",
    ),
    "restartTip": MessageLookupByLibrary.simpleMessage(
      "تغییرات پس از راه‌اندازی مجدد TUN اعمال می‌شود",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("بازیابی"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage(
      "بازگردانی نسخه داخلی",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("تلاش مجدد"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("کلیک راست"),
    "ring": MessageLookupByLibrary.simpleMessage("حلقه"),
    "ripple": MessageLookupByLibrary.simpleMessage("موج آب"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("چرخش تک‌دایره"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("صفحه چرخان"),
    "routeAddCount": m91,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("هوش مصنوعی"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage(
      "ابزار توسعه",
    ),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage(
      "مالی و پرداخت",
    ),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("بازی"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage(
      "شبکه‌های اجتماعی",
    ),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("استریم"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("فناوری"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "نام نمی‌تواند شامل ویرگول یا شکست خط باشد",
    ),
    "routeRemoveCount": m92,
    "routeTarget": MessageLookupByLibrary.simpleMessage("خروجی پیش‌فرض"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("زنجیره پروکسی"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage(
      "قوانین بررسی‌شده",
    ),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("تفکیک DNS"),
    "routeTraceDnsBy": m93,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage(
      "هدف IP است و نیازی به تفکیک نیست",
    ),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "در حین تطبیق نیازی به تفکیک IP نبود",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("خروجی نهایی"),
    "routeTraceHostsHit": m94,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("هدف"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "حالت مستقیم: همه ترافیک مستقیم",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "حالت سراسری: همه ترافیک از GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "هیچ قانونی تطبیق نیافت؛ DIRECT استفاده می‌شود",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("تطبیق قوانین"),
    "routeTraceRulesSummary": m95,
    "routeTraceRulesTotal": m96,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage(
      "رد شد؛ مقصد پیدا نشد",
    ),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage(
      "رد شده با PASS",
    ),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage(
      "رد شد؛ UDP پشتیبانی نمی‌شود",
    ),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "پروکسی اجرا نیست؛ ردیابی مسیر ممکن نیست",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("آغاز تفکیک DNS"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage(
      "فقط ۳۰۰۰ مورد نخست نمایش داده می‌شود",
    ),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "این خروجی از UDP پشتیبانی نمی‌کند",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage(
      "نمایش قوانین بررسی‌شده",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("قوانین"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("قانون افزوده شد"),
    "ruleCount": m97,
    "ruleCountIncluded": m98,
    "ruleHits": MessageLookupByLibrary.simpleMessage("تطابق قوانین"),
    "ruleLinesIgnored": m99,
    "ruleProviders": MessageLookupByLibrary.simpleMessage(
      "ارائه‌دهندگان قوانین",
    ),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("مجموعه قوانین"),
    "ruleScope": MessageLookupByLibrary.simpleMessage("محدوده"),
    "ruleSets": MessageLookupByLibrary.simpleMessage("مجموعه‌های قوانین"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("ترتیب گروه‌ها"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("مقصد قانون"),
    "ruleTypeDesc": m100,
    "ruleTypeName": m101,
    "rulesCount": MessageLookupByLibrary.simpleMessage("قوانین مسیریابی"),
    "runTime": MessageLookupByLibrary.simpleMessage("مدت زمان اجرا"),
    "runningMode": MessageLookupByLibrary.simpleMessage("حالت اجرا"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("پیکربندی زمان اجرا"),
    "save": MessageLookupByLibrary.simpleMessage("ذخیره"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "آیا تغییرات ذخیره شوند؟",
    ),
    "saveImage": MessageLookupByLibrary.simpleMessage("ذخیره تصویر"),
    "saveTip": MessageLookupByLibrary.simpleMessage(
      "آیا از ذخیره تغییرات اطمینان دارید؟",
    ),
    "scopeGlobal": MessageLookupByLibrary.simpleMessage("همه"),
    "scopeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "بدون توجه به «فعالسازی اورراید» روی همه پروفایل‌ها اعمال می‌شود. MATCH از خروجی پیش‌فرض اشتراک فعلی پیروی می‌کند",
    ),
    "scopeManaged": MessageLookupByLibrary.simpleMessage("مدیریت‌شده"),
    "scopeManagedDesc": MessageLookupByLibrary.simpleMessage(
      "روی همه پروفایل‌های حالت مدیریت‌شده اعمال می‌شود",
    ),
    "scopeProfile": MessageLookupByLibrary.simpleMessage("این پروفایل"),
    "scopeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "فقط روی این پروفایل اعمال می‌شود و به «فعالسازی اورراید» نیاز دارد",
    ),
    "scoredCount": m102,
    "script": MessageLookupByLibrary.simpleMessage("اسکریپت اورراید"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "پیکربندی اسکریپت‌های اورراید JavaScript",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("تنظیمات دیگر"),
    "search": MessageLookupByLibrary.simpleMessage("جستجو"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("جستجوی نمادها"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage(
      "جستجوی مجموعه قوانین",
    ),
    "searchServices": MessageLookupByLibrary.simpleMessage("جستجوی سرویس‌ها"),
    "seconds": MessageLookupByLibrary.simpleMessage("ثانیه"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "رمز عبور در حافظه موقت کپی شد",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("انتخاب همه"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "انتخاب نسخه پشتیبان",
    ),
    "selectIcon": MessageLookupByLibrary.simpleMessage("انتخاب نماد"),
    "selected": MessageLookupByLibrary.simpleMessage("انتخاب شده"),
    "selectedCountTitle": m103,
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage("ارسال HWID"),
    "serviceReady": MessageLookupByLibrary.simpleMessage("سرویس آماده است"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage(
      "سرویس در حال اجرا است",
    ),
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "اعطای قابلیت‌های فایل ممکن نشد؛ به setuid بازگشت داده شد",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap نصب نیست؛ به setuid بازگشت داده شد",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("تنظیمات"),
    "share": MessageLookupByLibrary.simpleMessage("اشتراک‌گذاری"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("آدرس اشتراکی"),
    "show": MessageLookupByLibrary.simpleMessage("نمایش"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage(
      "نمایش گروه‌های پنهان",
    ),
    "showMenu": MessageLookupByLibrary.simpleMessage("باز کردن منو"),
    "showPanel": MessageLookupByLibrary.simpleMessage("نمایش پنجره"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("دکمه کلید سوئیچ"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "دکمه مستقل در صفحه اصلی",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("فشرده"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("پنل شناور"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("تأخیر نمایش"),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش کارت تنظیمات هنگام هاور نوار کناری",
    ),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("موارد نمایش"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "نمایش فقط خارج از صفحه «ابزارها»",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("اجرای بی‌صدا"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "اجرا در پس‌زمینه بدون باز کردن پنجره",
    ),
    "singleNode": MessageLookupByLibrary.simpleMessage("گره‌های تکی"),
    "size": MessageLookupByLibrary.simpleMessage("اندازه"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "نادیده گرفتن تأیید گواهی",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("دامنه‌های مستثنی"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("IP مقصد مستثنی"),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage(
      "رد شدن از احراز هویت محلی",
    ),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "دسترسی بدون احراز هویت برای سیستم محلی",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("IP مبدا مستثنی"),
    "slow": MessageLookupByLibrary.simpleMessage("کند"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("توقف هوشمند"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "توقف سرویس پروکسی هنگام اتصال به شبکه مشخص",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "سرویس توقف هوشمند در حال اجرا است",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("شروع با تاخیر"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "اجرا تنها پس از اتصال موفق شبکه",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("ثبت به تفکیک شبکه"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "با روشن‌کردن، ثبت‌ها بر اساس نوع شبکه فعلی جدا می‌شوند تا جابه‌جایی هوشمند Smart دقیق‌تر شود",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage(
      "حساسیت جابه‌جایی",
    ),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("فعال"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "سریع‌تر به گره‌های بهتر جابه‌جا می‌شود",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("متعادل"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "تعادل بین پایداری و سرعت",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("تنبل"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "تا حد ممکن روی گره فعلی می‌ماند و فقط هنگام افت آشکار جابه‌جا می‌شود",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("حالت کنترل Smart"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "با روشن‌کردن، Smart بر اساس امتیاز سلامت، جابه‌جایی url-test هسته را کنترل می‌کند",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("هاست شنودشده"),
    "sniffer": MessageLookupByLibrary.simpleMessage("اسنیفر (Sniffer)"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage(
      "هر سطر یک آدرس",
    ),
    "snifferDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیمات ردیابی دامنه (Domain Sniffing)",
    ),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage(
      "هر سطر یک دامنه",
    ),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("پورت‌ها"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "مثال: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("وضعیت"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "فعالسازی سرویس ردیابی",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("پورت Socks"),
    "sort": MessageLookupByLibrary.simpleMessage("مرتب‌سازی"),
    "source": MessageLookupByLibrary.simpleMessage("منبع"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP مبدا"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("پروکسی ویژه"),
    "specialRules": MessageLookupByLibrary.simpleMessage("قوانین ویژه"),
    "speedTest": MessageLookupByLibrary.simpleMessage("تست سرعت"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("تست مجدد"),
    "speedTestAverage": MessageLookupByLibrary.simpleMessage("میانگین"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage(
      "تغییر خروجی",
    ),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "همه تاریخچه تست پاک شود؟",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("در حال اتصال"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("اتصالات"),
    "speedTestConnectionsDesc": m104,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage(
      "فعال نیست · تست مستقیم",
    ),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "سرورهای تست سرعت توسط اشخاص ثالث عمومی ارائه می‌شوند. سپاس ویژه از Apple، Cloudflare و Speedtest by Ookla.",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("داده مصرفی"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("مدت تست"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "تست سرعت در دسترس نیست",
    ),
    "speedTestErrorBlockedDesc": m105,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "در دسترس بودن خروجی را بررسی و دوباره تلاش کنید.",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "توسط قوانین مسدود شد",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "قوانین فعلی دامنه تست را به REJECT می‌فرستند. خروجی دیگری انتخاب کرده و دوباره تلاش کنید.",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "زمان تست سرعت به پایان رسید",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "اتصال به سرویس تست ممکن نیست",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("گره خروجی"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("طبق قوانین"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("تاریخچه تست"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز تاریخچه‌ای وجود ندارد",
    ),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "۱۴ روز نگهداری می‌شود",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("جیتر"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage(
      "تأخیر تحت بار",
    ),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("دستی"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "در حال استفاده از داده همراه هستید. هر تست ممکن است صدها مگابایت مصرف کند. ادامه می‌دهید؟",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("چندرشته"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("خروجی"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("افت بسته"),
    "speedTestPeak": MessageLookupByLibrary.simpleMessage("اوج"),
    "speedTestPickNode": MessageLookupByLibrary.simpleMessage("انتخاب گره"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage(
      "در حال شناسایی خروجی…",
    ),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("پروتکل"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 روی QUIC (UDP) اجرا می‌شود؛ اگر در دسترس نباشد به HTTP/2 و اگر HTTP/2 هم نباشد به HTTP/1.1 بازمی‌گردد",
    ),
    "speedTestProtocolFallback": m106,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("کیفیت شبکه"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("آماده"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("سرعت لحظه‌ای"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("پاسخگویی"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("قانون مسیریابی"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("سرور تست"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "انتخاب خودکار سرور Speedtest",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("تنظیمات تست"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("تک‌رشته"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("شروع تست"),
    "speedTestStreams": m107,
    "speedTestSwitchProvider": m108,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "تفکیک با DNS سیستم",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "با فعال‌سازی، سرور تست سرعت انتخاب‌شده همیشه با DNS سیستم تفکیک می‌شود که برای تست‌های ویژهٔ اتصال مستقیم مفید است",
    ),
    "spikeRate": MessageLookupByLibrary.simpleMessage("تأخیر بالا"),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("دایره چرخان"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("خطوط چرخان"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("مربع و دایره"),
    "stability": MessageLookupByLibrary.simpleMessage("سلامت"),
    "stabilityAvailabilityNote": m109,
    "stabilityGrade": m110,
    "stabilityNoRankHint": MessageLookupByLibrary.simpleMessage(
      "آزمون را ادامه دهید",
    ),
    "stabilityPendingHint": m111,
    "stabilityRank": m112,
    "stabilityScore": MessageLookupByLibrary.simpleMessage("امتیاز"),
    "stabilityVariationNote": m113,
    "stackMode": MessageLookupByLibrary.simpleMessage("حالت پشته"),
    "standard": MessageLookupByLibrary.simpleMessage("استاندارد"),
    "start": MessageLookupByLibrary.simpleMessage("شروع"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage(
      "متن حالت خاموش",
    ),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("متن حالت روشن"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("حاشیه‌دار"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage(
      "نمایش شخصی‌سازی‌شده",
    ),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("سبک"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("رنگی ملایم"),
    "startTest": MessageLookupByLibrary.simpleMessage("تست تاخیر"),
    "startVpn": MessageLookupByLibrary.simpleMessage("در حال شروع..."),
    "startup": MessageLookupByLibrary.simpleMessage("راه‌اندازی"),
    "status": MessageLookupByLibrary.simpleMessage("وضعیت"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "در صورت غیرفعال بودن از DNS سیستم استفاده می‌شود",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("توقف"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("در حال توقف..."),
    "storeFix": MessageLookupByLibrary.simpleMessage("ترمیم استور"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "رفع مشکلات دانلود Google Play Store",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("مسیریابی سخت‌گیرانه"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از حالت مسیریابی سخت‌گیرانه TUN",
    ),
    "style": MessageLookupByLibrary.simpleMessage("سبک"),
    "subRule": MessageLookupByLibrary.simpleMessage("زیرقانون"),
    "subdomains": MessageLookupByLibrary.simpleMessage("زیردامنه‌ها"),
    "submit": MessageLookupByLibrary.simpleMessage("ارسال"),
    "success": MessageLookupByLibrary.simpleMessage("موفقیت‌آمیز"),
    "supportedFormats": MessageLookupByLibrary.simpleMessage(
      "قالب‌های پشتیبانی‌شده",
    ),
    "switchLabel": MessageLookupByLibrary.simpleMessage("کلید"),
    "sync": MessageLookupByLibrary.simpleMessage("همگام‌سازی"),
    "syncAll": MessageLookupByLibrary.simpleMessage("همگام‌سازی همه"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی انیمیشن با صفحات دیگر",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("همگام‌سازی ناموفق بود"),
    "system": MessageLookupByLibrary.simpleMessage("سیستم"),
    "systemApp": MessageLookupByLibrary.simpleMessage("برنامه‌های سیستم"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("فونت سیستم"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("پروکسی سیستم"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیمات پروکسی سیستم",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("زبانه"),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage(
      "به Tailnet بپیوندید؛ پس از ذخیره از کارت وضعیت وارد شوید",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("اتصال همزمان TCP"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "اجازه به اتصال‌های همزمان TCP",
    ),
    "testFailed": MessageLookupByLibrary.simpleMessage("ناموفق"),
    "testInterval": MessageLookupByLibrary.simpleMessage("فاصله تست"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "فاصله زمانی تست تأخیر نودها در گروه‌های خودکار",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("تحمل تأخیر"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیم تحمل تعویض گروه‌های تست خودکار",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("آدرس تست"),
    "testing": MessageLookupByLibrary.simpleMessage("در حال بررسی"),
    "textScale": MessageLookupByLibrary.simpleMessage("مقیاس متن"),
    "theme": MessageLookupByLibrary.simpleMessage("پوسته"),
    "themeColor": MessageLookupByLibrary.simpleMessage("رنگ پوسته"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیمات مربوط به رنگ و پوسته",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("حالت پوسته"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("این ماه"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("این هفته"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("جهش سه گانه"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("۳ ستون"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("سه دایره"),
    "tight": MessageLookupByLibrary.simpleMessage("فشرده"),
    "time": MessageLookupByLibrary.simpleMessage("زمان"),
    "tip": MessageLookupByLibrary.simpleMessage("راهنما"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage(
      "عنوان بیش از حد طولانی است (حداکثر ۲۰ کاراکتر)",
    ),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("اسنیف پورت TLS"),
    "today": MessageLookupByLibrary.simpleMessage("امروز"),
    "toggle": MessageLookupByLibrary.simpleMessage("تغییر"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("تونال اسپات"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage(
      "حداکثر ۵ قانون مجاز است",
    ),
    "toolConnectivityDesc": MessageLookupByLibrary.simpleMessage(
      "بررسی دسترسی سرویس‌ها با آزمون گروهی نودها",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage(
      "پاک کردن تاریخچه",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "سنجش سرعت دانلود، آپلود و تأخیر",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("جعبه ابزار"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage(
      "عیب‌یابی و اشکال‌زدایی شبکه و ابزارهای کاربردی",
    ),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "برای تغییر اندازه روی کارت بزنید؛ برای جابه‌جایی نگه دارید و بکشید",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "برای تغییر اندازه روی کارت کلیک کنید؛ برای جابه‌جایی بکشید",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage(
      "یک کارت را انتخاب کنید و برای تغییر اندازه، دکمه تأیید را بزنید",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("ابزارها"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("مجموع ترافیک"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("پورت Tproxy"),
    "traceroute": MessageLookupByLibrary.simpleMessage("ردیابی مسیر"),
    "tracerouteContinuous": MessageLookupByLibrary.simpleMessage("پیوسته"),
    "tracerouteDone": MessageLookupByLibrary.simpleMessage("ردیابی کامل شد"),
    "tracerouteHops": MessageLookupByLibrary.simpleMessage("گام‌ها"),
    "tracerouteNoReply": MessageLookupByLibrary.simpleMessage("بدون پاسخ"),
    "tracerouteNotReached": MessageLookupByLibrary.simpleMessage(
      "به مقصد نرسید",
    ),
    "traceroutePrivate": MessageLookupByLibrary.simpleMessage("آدرس خصوصی"),
    "tracerouteQuick": MessageLookupByLibrary.simpleMessage("سریع"),
    "tracerouteReached": m114,
    "tracerouteReady": MessageLookupByLibrary.simpleMessage(
      "برای شروع ردیابی، مقصد را وارد کنید",
    ),
    "tracerouteResult": MessageLookupByLibrary.simpleMessage("نتیجه ردیابی"),
    "tracerouteRound": m115,
    "tracerouteRounds": MessageLookupByLibrary.simpleMessage("تعداد دور"),
    "tracerouteRunning": MessageLookupByLibrary.simpleMessage("در حال ردیابی"),
    "tracerouteShort": MessageLookupByLibrary.simpleMessage("ردیابی"),
    "tracerouteStandard": MessageLookupByLibrary.simpleMessage("استاندارد"),
    "tracerouteStart": MessageLookupByLibrary.simpleMessage("شروع ردیابی"),
    "tracerouteTip": MessageLookupByLibrary.simpleMessage(
      "ردیابی مسیر از پروکسی عبور نمی‌کند و ICMP را مستقیماً از رابط شبکه دستگاه می‌فرستد تا مسیر واقعی شبکه محلی را نشان دهد. گامِ بدون پاسخ معمولاً یعنی روتر به کاوش پاسخ نمی‌دهد، نه افت بسته",
    ),
    "trafficDailyAvg": MessageLookupByLibrary.simpleMessage("میانگین روزانه"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("رتبه‌بندی"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "همهٔ آمار ترافیک پاک شود؟",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "مشاهدهٔ جزئیات مقصد ترافیک به تفکیک روز، هفته و ماه",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("ثبت جزئیات"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "ثبت دامنه‌ها، فرایندها، گره‌ها و قوانین. در حالت خاموش فقط مجموع ذخیره می‌شود",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش است. پس از روشن کردن، ثبت آغاز می‌شود و داده‌ها فقط روی همین دستگاه ذخیره می‌شوند",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage(
      "فعال‌سازی آمار ترافیک",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage(
      "مدت نگهداری داده",
    ),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage(
      "نمایش آیکون سایت‌ها",
    ),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "ابتدا آیکون از خود سایت‌ها دریافت می‌شود و اگر آیکون واضحی نباشد از سرویس آیکون Google استفاده و به‌صورت محلی ذخیره می‌شود",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("روند"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("مصرف ترافیک"),
    "trafficViewDay": MessageLookupByLibrary.simpleMessage("مشاهده روز"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage(
      "رفتار کلیک روی سینی",
    ),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("ارتقای منوی سینی"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "کنترل گروه‌های پروکسی در منوی تسک‌بار",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage(
      "معکوس‌سازی آیکون تسک‌بار",
    ),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "معکوس کردن رنگ آیکون تسک‌بار",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "لطفاً به صورت دستی بروزرسانی کنید",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("کارت شبکه مجازی (TUN)"),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "مدیریت تمام ترافیک دستگاه با حالت TUN",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "استفاده از حالت TUN نیازمند دسترسی Admin یا ROOT است",
    ),
    "tunForwardingConflict": m116,
    "tunStartFailed": m117,
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "آدرس کارت شبکه مجازی TUN",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("تونل"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("آدرس گوش به زنگ"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "مثال: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از تونل هدایت ترافیک",
    ),
    "tunnelList": MessageLookupByLibrary.simpleMessage("لیست هدایت‌ها"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("پروتکل شبکه"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("مثال: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("نام پروکسی"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage(
      "مثال: proxy (اختیاری)",
    ),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("آدرس مقصد"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "مثال: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage(
      "اسکن / وارد کردن از شبکه محلی",
    ),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "اسکن کد یا ارسال پروفایل به تلویزیون از شبکه محلی",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "یا آدرس را مستقیماً در مرورگر گوشی وارد کنید:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "شبکه محلی در دسترس یافت نشد، لطفاً Wi-Fi را بررسی کنید",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "مطمئن شوید گوشی و TV به یک شبکه Wi-Fi متصل هستند",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "کد QR را با یک دوربین یا مرورگر پشتیبانی‌شده اسکن کنید",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "لینک اشتراک را در صفحه وب جای‌گذاری کرده یا فایل پیکربندی را آپلود و ارسال کنید",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "پروفایل دریافت شد، در حال وارد کردن...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "در انتظار ارسال پروفایل از گوشی...",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("۲ ستون"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "امکان بروزرسانی پروفایل فعلی وجود ندارد",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("احراز هویت نشده"),
    "undo": MessageLookupByLibrary.simpleMessage("واکشی"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("تاخیر یکپارچه"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "حذف تاخیرهای اضافی دست‌تکانی",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("نامشخص"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("باز کردن قفل"),
    "unlocked": MessageLookupByLibrary.simpleMessage("تکمیل شد"),
    "unnamed": MessageLookupByLibrary.simpleMessage("بدون نام"),
    "unpin": MessageLookupByLibrary.simpleMessage("برداشتن پین"),
    "update": MessageLookupByLibrary.simpleMessage("بروزرسانی"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "دانلود به‌روزرسانی ناموفق بود",
    ),
    "updateDownloaded": MessageLookupByLibrary.simpleMessage(
      "نسخه جدید دانلود شد",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "نسخه جدید در حال دانلود است",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "نصب به‌روزرسانی ناموفق بود",
    ),
    "updateReadyAppTip": m118,
    "updateTime": MessageLookupByLibrary.simpleMessage("زمان به‌روزرسانی"),
    "updateTip": MessageLookupByLibrary.simpleMessage("اعلان ارتقا"),
    "upload": MessageLookupByLibrary.simpleMessage("آپلود"),
    "uriShareUnsupported": MessageLookupByLibrary.simpleMessage(
      "این گره را نمی‌توان به‌صورت URI به اشتراک گذاشت",
    ),
    "url": MessageLookupByLibrary.simpleMessage("آدرس URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "دریافت پروفایل از طریق آدرس URL",
    ),
    "urlTip": m119,
    "usageStyle": MessageLookupByLibrary.simpleMessage("سبک نمایش مصرف"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("نواری"),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage(
      "حلقه‌های هم‌مرکز",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("حلقه‌ای"),
    "usageStyleSingle": MessageLookupByLibrary.simpleMessage("تک‌خطی"),
    "useCustomUa": MessageLookupByLibrary.simpleMessage(
      "استفاده از UA مشخص‌شده",
    ),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "اسکریپت هر پروفایل",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("استفاده از Hosts"),
    "useHttpsLink": MessageLookupByLibrary.simpleMessage(
      "استفاده از لینک HTTPS",
    ),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "استفاده از Hosts سیستم",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage("احراز هویت کاربر"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "کاربری برای احراز هویت تنظیم نشده، اتصال شبکه محلی نیازی به مشخصات ندارد",
    ),
    "username": MessageLookupByLibrary.simpleMessage("نام کاربری"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "نام کاربری نباید شامل دونقطه (:) باشد",
    ),
    "value": MessageLookupByLibrary.simpleMessage("مقدار"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("پررنگ"),
    "view": MessageLookupByLibrary.simpleMessage("مشاهده"),
    "viewChangelog": MessageLookupByLibrary.simpleMessage("مشاهده تغییرات"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage(
      "مشاهده داده‌های دقیق IP",
    ),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("تنظیمات مربوط به VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "مسیریابی ترافیک با VpnService",
    ),
    "vpnRouteTip": MessageLookupByLibrary.simpleMessage(
      "توجه: در اندروید، بازه‌های IP این فهرست از VPN Service عبور می‌کنند و بقیه به‌طور خودکار آن را دور می‌زنند",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی VPN ناموفق بود، لطفاً بعداً دوباره امتحان کنید",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "افزودن پروکسی HTTP به VpnService",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "تغییرات پس از راه‌اندازی مجدد VPN اعمال می‌شود",
    ),
    "wakelock": MessageLookupByLibrary.simpleMessage("قفل روشن ماندن صفحه"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "جلوگیری از خاموش شدن خودکار صفحه نمایش برای فعال ماندن برنامه‌ها در پس‌زمینه.",
    ),
    "wallpaper": MessageLookupByLibrary.simpleMessage("پس‌زمینهٔ شخصی"),
    "wallpaperAdjust": MessageLookupByLibrary.simpleMessage("تنظیم تصویر"),
    "wallpaperBlur": MessageLookupByLibrary.simpleMessage("محو"),
    "wallpaperCards": MessageLookupByLibrary.simpleMessage("کارت‌ها"),
    "wallpaperClear": MessageLookupByLibrary.simpleMessage("واضح"),
    "wallpaperDecodeFailed": MessageLookupByLibrary.simpleMessage(
      "خواندن این تصویر ممکن نیست",
    ),
    "wallpaperDesc": MessageLookupByLibrary.simpleMessage(
      "سفارشی‌سازی پس‌زمینه و کاغذدیواری برنامه",
    ),
    "wallpaperEditor": MessageLookupByLibrary.simpleMessage("ویرایشگر"),
    "wallpaperEffect": MessageLookupByLibrary.simpleMessage("جلوه"),
    "wallpaperEmpty": MessageLookupByLibrary.simpleMessage(
      "کاغذدیواری تنظیم نشده است",
    ),
    "wallpaperFade": MessageLookupByLibrary.simpleMessage("پوشش کاغذدیواری"),
    "wallpaperFadeOut": MessageLookupByLibrary.simpleMessage("محو تدریجی"),
    "wallpaperFocus": MessageLookupByLibrary.simpleMessage("کادربندی"),
    "wallpaperFocusDesc": MessageLookupByLibrary.simpleMessage(
      "برای تنظیم کادر، قاب را بکشید",
    ),
    "wallpaperFollow": MessageLookupByLibrary.simpleMessage("مانند کارت‌ها"),
    "wallpaperGallery": MessageLookupByLibrary.simpleMessage("گالری"),
    "wallpaperImages": MessageLookupByLibrary.simpleMessage("تصویرها"),
    "wallpaperLegible": MessageLookupByLibrary.simpleMessage("زمینهٔ تطبیقی"),
    "wallpaperLegibleDesc": MessageLookupByLibrary.simpleMessage(
      "زمینه را بر اساس رنگ کاغذدیواری تنظیم می‌کند",
    ),
    "wallpaperMuted": MessageLookupByLibrary.simpleMessage("ملایم"),
    "wallpaperNavBar": MessageLookupByLibrary.simpleMessage(
      "نوار پیمایش پایین",
    ),
    "wallpaperOpacity": MessageLookupByLibrary.simpleMessage("کدری"),
    "wallpaperOriginal": MessageLookupByLibrary.simpleMessage("اصلی"),
    "wallpaperPages": MessageLookupByLibrary.simpleMessage("محدودهٔ اعمال"),
    "wallpaperPick": MessageLookupByLibrary.simpleMessage("انتخاب تصویر"),
    "wallpaperProfilePages": MessageLookupByLibrary.simpleMessage(
      "زیرصفحه‌های پروفایل‌ها",
    ),
    "wallpaperProxyPages": MessageLookupByLibrary.simpleMessage(
      "زیرصفحه‌های پروکسی‌ها",
    ),
    "wallpaperRemove": MessageLookupByLibrary.simpleMessage("حذف کاغذدیواری"),
    "wallpaperSeparate": MessageLookupByLibrary.simpleMessage(
      "ذخیرهٔ جداگانهٔ تنظیمات",
    ),
    "wallpaperSeparateDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیمات و جلوهٔ هر کاغذدیواری جداگانه به خاطر سپرده می‌شود",
    ),
    "wallpaperSettingPages": MessageLookupByLibrary.simpleMessage(
      "تنظیمات برنامه",
    ),
    "wallpaperShownPages": MessageLookupByLibrary.simpleMessage(
      "صفحه‌های نمایش",
    ),
    "wallpaperSidebar": MessageLookupByLibrary.simpleMessage("نوار کناری"),
    "wallpaperSidebarCard": MessageLookupByLibrary.simpleMessage("کارت شناور"),
    "wallpaperSidebarFade": MessageLookupByLibrary.simpleMessage("مه ملایم"),
    "wallpaperSidebarStyle": MessageLookupByLibrary.simpleMessage(
      "سبک نوار کناری",
    ),
    "wallpaperSidebarTitleBar": MessageLookupByLibrary.simpleMessage(
      "نوار کناری و نوار عنوان",
    ),
    "wallpaperTitleFade": MessageLookupByLibrary.simpleMessage("پوشش بالا"),
    "wallpaperTooLarge": MessageLookupByLibrary.simpleMessage(
      "تصویر بیش از حد بزرگ است؛ تصویری زیر ۵۰ مگاپیکسل یا JPEG انتخاب کنید",
    ),
    "wallpaperToolPages": MessageLookupByLibrary.simpleMessage(
      "زیرصفحه‌های جعبه ابزار",
    ),
    "wallpaperTop": MessageLookupByLibrary.simpleMessage("فقط بالا"),
    "wallpaperVeil": MessageLookupByLibrary.simpleMessage("پوشش صفحه"),
    "wallpaperVeilDesc": MessageLookupByLibrary.simpleMessage(
      "خوانایی صفحه‌های محتوا را بهتر می‌کند",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("مکعب‌های سرگردان"),
    "wave": MessageLookupByLibrary.simpleMessage("موج"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("چرخنده موجی"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "تنظیمات WebDAV",
    ),
    "webDAVTip": m120,
    "whitelist": MessageLookupByLibrary.simpleMessage("لیست سفید"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("حالت لیست سفید"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("اعمال به سیستم"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "نیازمند دسترسی مدیریت (Admin)",
    ),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "سیستم فایل از قابلیت‌های فایل (xattr) پشتیبانی نمی‌کند؛ به setuid بازگشت داده شد",
    ),
    "years": m121,
    "zerotierDesc": MessageLookupByLibrary.simpleMessage(
      "با شناسه شبکه به شبکه ZeroTier بپیوندید",
    ),
  };
}
