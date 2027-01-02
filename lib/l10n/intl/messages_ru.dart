// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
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
  String get localeName => 'ru';

  static String m0(count, skipped) =>
      "Будет добавлено: ${count}, уже есть: ${skipped}";

  static String m1(count) => "Будет добавлено: ${count}";

  static String m2(log) => "Проанализируй лог Bettbox (Mihomo): ${log}";

  static String m3(error) => "Ошибка автоматического бэкапа: ${error}";

  static String m4(minutes) => "Интервал не может быть меньше ${minutes} мин";

  static String m5(count) => "Ошибок: ${count}";

  static String m6(message) => "Последняя генерация не удалась: ${message}";

  static String m7(count) => "Можно объединить не более ${count} подписок";

  static String m8(count) => "Узлов: ${count}";

  static String m9(proxies, duplicates, time) =>
      "Узлов: ${proxies} · удалено дублей: ${duplicates} · ${time}";

  static String m10(count) => "Объединено профилей: ${count}";

  static String m11(value) => "Сред. ${value}";

  static String m12(count) =>
      "${Intl.plural(count, one: 'день', few: 'дня', many: 'дней', other: 'дней')}";

  static String m13(mode) =>
      "${Intl.select(mode, {'bars': 'Столбцы', 'other': 'Точки'})}";

  static String m14(count, start, end) => "${count} · ${start} – ${end}";

  static String m15(size, count) =>
      "Занято ${size} · записей в профиле: ${count}";

  static String m16(count) => "Удалить выбранные элементы (${count})?";

  static String m17(count) => "Также будут удалены его узлы (${count})";

  static String m18(label) =>
      "Этот профиль входит в «${label}». После удаления он будет исключён из объединённой подписки.";

  static String m19(label) => "Удалить выбранные ${label}?";

  static String m20(count) =>
      "Также будут удалены связанные правила маршрутизации (${count})";

  static String m21(label) => "Удалить текущий ${label}?";

  static String m22(range) => "Виртуальные адреса ${range}";

  static String m23(domains) => "Всегда для ${domains}";

  static String m24(code) => "Используется, если результат не из ${code}";

  static String m25(cidr) => "Используется, если результат в ${cidr}";

  static String m26(count) => "Чёрный список: ${count}";

  static String m27(count) => "Правила: ${count}";

  static String m28(count) => "Белый список: ${count}";

  static String m29(ips) => "Соединение использует адрес из Hosts ${ips}";

  static String m30(domain) => "Сопоставлено с ${domain}";

  static String m31(count) => "и ещё ${count}";

  static String m32(match) => "Совпадение: ${match}";

  static String m33(reason) =>
      "Fake-IP · ${reason}: будет возвращён реальный IP";

  static String m34(reason, range) =>
      "Fake-IP · ${reason}: будет возвращён виртуальный адрес из ${range}";

  static String m35(ips) => "Совпадение в Hosts: будут возвращены ${ips}";

  static String m36(outbound) =>
      "Итоговый выход — «${outbound}», домен разрешает узел";

  static String m37(outbound) =>
      "Итоговый выход — «${outbound}», узел подключается к адресу из Hosts";

  static String m38(index) => "Правило №${index}";

  static String m39(label) => "${label} не может быть пустым";

  static String m40(label) => "${label} уже существует";

  static String m41(name) =>
      "Входной узел ${name} отсутствует, прямое подключение";

  static String m42(name) => "Справка: ${name}";

  static String m43(count) =>
      "${Intl.plural(count, one: '${count} раз', few: '${count} раза', many: '${count} раз', other: '${count} раза')}";

  static String m44(count) =>
      "${Intl.plural(count, one: 'час', few: 'часа', many: 'часов', other: 'часов')}";

  static String m45(count) => "Значков: ${count}";

  static String m46(inbound, user) => "${inbound} (пользователь ${user})";

  static String m47(value) => "Неверный IP или подсеть: ${value}";

  static String m48(score) =>
      "Scamalytics напрямую видит веб-трафик с этого IP. Оценка ${score} отражает долю этого трафика, подозреваемого в мошенничестве.";

  static String m49(score, isp) =>
      "Scamalytics не видит веб-трафик с этого IP напрямую. Оценка ${score} рассчитана по общему риску IP-адресов ${isp}.";

  static String m50(code) => "Сервер отклонил тест (ошибка ${code})";

  static String m51(lost, total) => "${lost}/${total} пакетов";

  static String m52(name) => "Отсканировано: ${name}";

  static String m53(value) => "${value} с";

  static String m54(port) => "Ожидание на порту ${port}";

  static String m55(count) => "Потоков: ${count}";

  static String m56(count) => "${count}";

  static String m57(count) => "${count} байт";

  static String m58(address) => "От ${address}";

  static String m59(count) =>
      "Показаны последние ${count}. Скопируйте результат, чтобы увидеть все";

  static String m60(min, avg, max, jitter) =>
      "Время отклика: мин. ${min} / сред. ${avg} / макс. ${max} / джиттер ${jitter} мс";

  static String m61(target) => "Статистика Ping для ${target}";

  static String m62(sent, received, lost, loss) =>
      "Отправлено ${sent}, получено ${received}, потеряно ${lost} (${loss}% потерь)";

  static String m63(level) =>
      "Режим ${level} подходит для отладки сети; в обычной работе его лучше отключить";

  static String m64(enabled, total) => "Включено ${enabled} из ${total}";

  static String m65(done, total, unlocked) =>
      "Проверено ${done}/${total} · доступно ${unlocked}";

  static String m66(value) => "Медиана ${value}мс";

  static String m67(size) => "Освобождено ${size}";

  static String m68(index) => "Объединённая подписка ${index}";

  static String m69(count) =>
      "${Intl.plural(count, one: 'минуту', few: 'минуты', many: 'минут', other: 'минут')}";

  static String m70(count) =>
      "${Intl.plural(count, one: 'месяц', few: 'месяца', many: 'месяцев', other: 'месяцев')}";

  static String m71(count) => "${count} записей";

  static String m72(ip) => "через ${ip}";

  static String m73(count) => "Новых логов: ${count}";

  static String m74(count) => "Пропущено недействительных узлов: ${count}";

  static String m75(scheme) => "Ссылки ${scheme}:// пока не поддерживаются";

  static String m76(name) => "Текущее ядро не поддерживает ${name}";

  static String m77(prefix) => "Префикс узлов: ${prefix}";

  static String m78(count, label) => "Добавлено узлов в «${label}»: ${count}";

  static String m79(label) => "${label} отсутствует";

  static String m80(min, max) => "Введите целое число от ${min} до ${max}";

  static String m81(label) => "${label} должен быть числом";

  static String m82(label) => "Только ${label}";

  static String m83(name) => "Открыть ${name}";

  static String m84(name) => "Справка ${name}";

  static String m85(port) =>
      "Порт ${port} занят. Смените порт или закройте приложение, которое его использует";

  static String m86(label) =>
      "${label} должен быть от 1024 до 49151, 0 для отключения";

  static String m87(statusCode) =>
      "Не удалось импортировать профиль. Проверьте состояние сети или попробуйте сбросить ссылку подписки ( код ошибки HTTP: ${statusCode} )";

  static String m88(count) => "Провайдеров: ${count}";

  static String m89(count) => "Восстановлено профилей: ${count}";

  static String m90(terms) =>
      "В Cloudflare будет зарегистрировано новое устройство WARP. Продолжая, вы принимаете ${terms}.";

  static String m91(count) => "Добавить: ${count}";

  static String m92(count) => "Удалить: ${count}";

  static String m93(index, time) => "Разрешено правилом #${index} · ${time} мс";

  static String m94(ips) => "Совпадение в hosts: ${ips}";

  static String m95(total, index) => "Правил: ${total}, совпало #${index}";

  static String m96(total) => "Правил: ${total}";

  static String m97(count) => "Правил: ${count}";

  static String m98(count, group) =>
      "Правил: ${count}, входит в группу ${group}";

  static String m99(count) =>
      "Пропущено строк: ${count}. Тип не поддерживается или нет набора правил";

  static String m100(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': 'Совпадает с доменом и всеми его поддоменами, например google.com совпадает и с www.google.com', 'DOMAIN': 'Совпадает только с точно таким доменом, например google.com не совпадает с www.google.com', 'DOMAIN_KEYWORD': 'Совпадает с любым доменом, содержащим ключевое слово, например google', 'DOMAIN_WILDCARD': 'Совпадение домена по шаблону: * — любые символы, ? — один символ, например *.google.com', 'DOMAIN_REGEX': 'Совпадение домена по регулярному выражению', 'GEOSITE': 'Совпадает с доменами из категории GeoSite, например google или cn', 'IP_CIDR': 'Совпадает с IP назначения из диапазона, например 192.168.1.0/24; один IP — /32, для IPv6 — /128', 'IP_SUFFIX': 'Совпадает с IP, у которых совпадают последние биты, например 8.8.8.8/24 сравнивает последние 24 бита', 'IP_ASN': 'Совпадает с номером автономной системы IP назначения, например 13335', 'GEOIP': 'Совпадает с кодом страны или региона IP назначения, например CN', 'SRC_IP_CIDR': 'Совпадает с IP источника соединения из диапазона, например 192.168.1.0/24', 'SRC_IP_SUFFIX': 'Совпадает с IP источника, у которых совпадают последние биты', 'SRC_IP_ASN': 'Совпадает с номером автономной системы IP источника', 'SRC_GEOIP': 'Совпадает с кодом страны или региона IP источника', 'PROCESS_NAME': 'Совпадение по имени процесса; на Android это имя пакета приложения', 'PROCESS_NAME_WILDCARD': 'Совпадение имени процесса по шаблону: * — любые символы, ? — один символ', 'PROCESS_NAME_REGEX': 'Совпадение имени процесса по регулярному выражению', 'PROCESS_PATH': 'Совпадение по полному пути исполняемого файла процесса', 'PROCESS_PATH_WILDCARD': 'Совпадение пути процесса по шаблону: * — любые символы, ? — один символ', 'PROCESS_PATH_REGEX': 'Совпадение пути процесса по регулярному выражению', 'UID': 'Совпадение по Linux ID пользователя процесса; можно указать диапазон, например 1000-1999', 'DST_PORT': 'Совпадает с портом назначения; несколько — через /, диапазон — через -, например 80/443/8000-9000', 'SRC_PORT': 'Совпадает с портом источника; несколько — через /, диапазон — через -', 'NETWORK': 'Совпадает с транспортным протоколом: tcp или udp', 'IN_PORT': 'Совпадает с локальным портом входящего подключения', 'IN_TYPE': 'Совпадает с типом входящего, например HTTP, SOCKS5 или TUN; несколько — через /', 'IN_NAME': 'Совпадает с именем входящего слушателя; несколько — через /', 'IN_USER': 'Совпадает с именем пользователя аутентификации входящего; несколько — через /', 'DSCP': 'Совпадает с меткой DSCP в заголовке IP, от 0 до 63', 'RULE_SET': 'Совпадает с содержимым провайдера правил', 'AND': 'Совпадает, когда выполнены все подусловия, например ((DOMAIN,baidu.com),(NETWORK,UDP))', 'OR': 'Совпадает, когда выполнено любое подусловие, например ((NETWORK,UDP),(DST-PORT,443))', 'NOT': 'Совпадает, когда подусловие не выполнено, например ((DOMAIN,baidu.com))', 'SUB_RULE': 'При выполнении условия проверка продолжается в выбранном подправиле, например (NETWORK,TCP)', 'MATCH': 'Совпадает со всем трафиком; правила после него не применяются', 'other': '${type}'})}";

  static String m101(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': 'Суффикс домена', 'DOMAIN': 'Полный домен', 'DOMAIN_KEYWORD': 'Ключевое слово домена', 'DOMAIN_WILDCARD': 'Шаблон домена', 'DOMAIN_REGEX': 'Regex домена', 'GEOSITE': 'GeoSite', 'IP_CIDR': 'Диапазон IP', 'IP_SUFFIX': 'Суффикс IP', 'IP_ASN': 'IP ASN', 'GEOIP': 'GeoIP', 'SRC_IP_CIDR': 'Диапазон IP источника', 'SRC_IP_SUFFIX': 'Суффикс IP источника', 'SRC_IP_ASN': 'ASN источника', 'SRC_GEOIP': 'GeoIP источника', 'PROCESS_NAME': 'Имя процесса', 'PROCESS_NAME_WILDCARD': 'Шаблон имени процесса', 'PROCESS_NAME_REGEX': 'Regex имени процесса', 'PROCESS_PATH': 'Путь процесса', 'PROCESS_PATH_WILDCARD': 'Шаблон пути процесса', 'PROCESS_PATH_REGEX': 'Regex пути процесса', 'UID': 'ID пользователя', 'DST_PORT': 'Порт назначения', 'SRC_PORT': 'Порт источника', 'NETWORK': 'Тип сети', 'IN_PORT': 'Входящий порт', 'IN_TYPE': 'Тип входящего', 'IN_NAME': 'Имя входящего', 'IN_USER': 'Пользователь входящего', 'DSCP': 'DSCP', 'RULE_SET': 'Набор правил', 'AND': 'Логическое И', 'OR': 'Логическое ИЛИ', 'NOT': 'Логическое НЕ', 'SUB_RULE': 'Подправило', 'MATCH': 'Все остальные', 'other': '${type}'})}";

  static String m102(count, total) => "Оценено ${count} / ${total}";

  static String m103(count) => "Выбрано: ${count}";

  static String m104(count) =>
      "Несколько — ${count} параллельных соединений для полной загрузки канала";

  static String m105(provider) =>
      "Выход может блокировать тесты ${provider}. Смените источник теста или выход.";

  static String m106(protocol, fallback) =>
      "${protocol} недоступен, используется ${fallback}";

  static String m107(count) => "Соединений: ${count}";

  static String m108(provider) => "Переключить на ${provider}";

  static String m109(kind) =>
      "${Intl.select(kind, {'high': 'Надёжно', 'low': 'Есть сбои', 'other': 'Много сбоев'})}";

  static String m110(grade) =>
      "${Intl.select(grade, {'excellent': 'Отлично', 'good': 'Хорошо', 'fair': 'Средне', 'poor': 'Плохо', 'other': 'Мало'})}";

  static String m111(count) =>
      "${Intl.plural(count, one: 'Ещё ${count} проверка', few: 'Ещё ${count} проверки', many: 'Ещё ${count} проверок', other: 'Ещё ${count} проверки')}";

  static String m112(rank, total) => "Место ${rank}/${total}";

  static String m113(kind) =>
      "${Intl.select(kind, {'steady': 'ровно', 'jittery': 'скачет', 'other': 'лаги'})}";

  static String m114(hops) => "Достигнуто за хопов: ${hops}";

  static String m115(round, count) => "Раунд ${round} / ${count}";

  static String m116(name) =>
      "На адаптере «${name}» включена пересылка IPv4 (обычно из-за включённого мобильного хот-спота Windows), поэтому в режиме TUN IPv4-подключения, вероятно, не будут работать. Сначала отключите мобильный хот-спот; если не поможет, выполните в PowerShell от имени администратора:";

  static String m117(reason) => "Не удалось запустить адаптер TUN: ${reason}";

  static String m118(appName) =>
      "Пакет новой версии готов. Для корректной работы перед обновлением запущенный ${appName} будет закрыт. Подтвердите, чтобы начать установку.";

  static String m119(label) => "${label} должен быть URL";

  static String m120(name) =>
      "Введите данные WebDAV вашего хранилища. Резервные копии сохраняются в папке ${name}, рекомендуется включить их шифрование AES";

  static String m121(count) =>
      "${Intl.plural(count, one: 'год', few: 'года', many: 'лет', other: 'лет')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("О программе"),
    "accessControl": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация приложений",
    ),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Только выбранные приложения используют VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Белый и чёрный списки приложений",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Выбранные приложения исключены из VPN",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "action": MessageLookupByLibrary.simpleMessage("Действие"),
    "actionStyle": MessageLookupByLibrary.simpleMessage("Стиль кнопок"),
    "actionStyleCapsule": MessageLookupByLibrary.simpleMessage("Капсула"),
    "actionStyleCircle": MessageLookupByLibrary.simpleMessage("Круги"),
    "actionStyleGroup": MessageLookupByLibrary.simpleMessage("Группа"),
    "action_mode": MessageLookupByLibrary.simpleMessage("Переключить режим"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "action_start": MessageLookupByLibrary.simpleMessage("Запуск/Остановка"),
    "action_tun": MessageLookupByLibrary.simpleMessage("Режим TUN"),
    "action_view": MessageLookupByLibrary.simpleMessage("Показать/Скрыть"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Горутины"),
    "add": MessageLookupByLibrary.simpleMessage("Добавить"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage(
      "Добавить участников",
    ),
    "addItemsSkippedTip": m0,
    "addItemsTip": m1,
    "addNode": MessageLookupByLibrary.simpleMessage("Добавить узел"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Добавьте из буфера обмена, QR-кода, файла или вручную либо зарегистрируйте WARP",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "addRegion": MessageLookupByLibrary.simpleMessage("Добавить регион"),
    "addRoute": MessageLookupByLibrary.simpleMessage("Управление маршрутами"),
    "addRule": MessageLookupByLibrary.simpleMessage("Добавить правило"),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("Добавить набор правил"),
    "addTunnel": MessageLookupByLibrary.simpleMessage(
      "Добавить перенаправление",
    ),
    "addUser": MessageLookupByLibrary.simpleMessage("Добавить пользователя"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "Добавить к исходным правилам",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Адрес"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Введите корректный адрес WebDAV",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "Автозапуск от администратора",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Автозапуск с правами администратора",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage(
      "Расширенные настройки",
    ),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "Шифртекст (-----BEGIN AGE ENCRYPTED FILE-----)",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "Ошибка расшифровки",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "Ошибка шифрования",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "Файл слишком большой (макс. 8 МБ)",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage(
      "Новая пара ключей",
    ),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "Введите текст или выберите файл",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "Инструмент ключей Age",
    ),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "Постквантовый гибридный ключ. Надёжнее, но открытый ключ намного длиннее и требует age v1.3 или новее.",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "Пара ключей X25519 создана, сохраните её в надёжном месте",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("Тип ключа"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage(
      "Содержимое не зашифровано Age",
    ),
    "ageOutput": MessageLookupByLibrary.simpleMessage("Результат"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("Открытый текст"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage(
      "Приватный ключ",
    ),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, сначала введите корректный приватный ключ Age",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Публичный ключ"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "Укажите хотя бы один открытый ключ",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage(
      "Открытые ключи получателей",
    ),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "Можно несколько, по одному ключу age1… на строку",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите корректный приватный ключ Age (должен начинаться с AGE-SECRET-KEY-)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Приватный ключ Age (необязательно)",
    ),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("Расшифровать"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("Зашифровать"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("Ключи"),
    "ageTool": MessageLookupByLibrary.simpleMessage(
      "Шифрование и расшифровка Age",
    ),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "Ключи, шифрование и расшифровка текста и конфигов",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "Всё выполняется локально, закрытые ключи не сохраняются и не передаются.",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage(
      "Использовать для шифрования",
    ),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage(
      "Ключ текущего профиля",
    ),
    "ago": MessageLookupByLibrary.simpleMessage(" назад"),
    "agree": MessageLookupByLibrary.simpleMessage("Согласен"),
    "allApps": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("Выделено"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("Разрешить обход VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Некоторые приложения смогут обходить VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN доступ"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить доступ из локальной сети",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "Уже в белом списке",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage(
      "Кнопки заголовка",
    ),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "Всегда показывать кнопки в правом верхнем углу",
    ),
    "analyzeLogPrompt": m2,
    "app": MessageLookupByLibrary.simpleMessage("Приложение"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация приложений",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("Настройки приложения"),
    "appIconStyle": MessageLookupByLibrary.simpleMessage("Стиль иконок"),
    "appIconStyleDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка визуального стиля иконок приложения",
    ),
    "appNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Приложение не установлено",
    ),
    "application": MessageLookupByLibrary.simpleMessage("Приложение"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Настройки приложения",
    ),
    "applyManaged": MessageLookupByLibrary.simpleMessage(
      "Применить к управляемым профилям",
    ),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Одновременно действует для всех профилей в управляемом режиме",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("Авторизован"),
    "auto": MessageLookupByLibrary.simpleMessage("Авто"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("Автоматический бэкап"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматический бэкап при изменении профилей",
    ),
    "autoBackupFailed": m3,
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "Резервная копия автоматически сохранена в WebDAV",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Проверка обновлений после запуска сервиса",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Автозакрытие соединений",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Закрывать соединения при смене узла",
    ),
    "autoDownloadUpdate": MessageLookupByLibrary.simpleMessage(
      "Автозагрузка обновлений",
    ),
    "autoDownloadUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Загружать новые версии в фоновом режиме",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Автозапуск"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск при старте системы",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Автоподключение"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Подключаться при запуске приложения",
    ),
    "autoScroll": MessageLookupByLibrary.simpleMessage("Автопрокрутка"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("Закрепить"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал автообновления (минуты)",
    ),
    "autoUpdateIntervalMin": m4,
    "autoUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "Подписка автоматически проверяется и обновляется при открытии приложения или возврате в него",
    ),
    "availability": MessageLookupByLibrary.simpleMessage("Доступно"),
    "back": MessageLookupByLibrary.simpleMessage("Назад"),
    "backgroundDownload": MessageLookupByLibrary.simpleMessage(
      "Загрузить в фоне",
    ),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage(
      "Значки на карточках",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Создать копию"),
    "backupAll": MessageLookupByLibrary.simpleMessage("Все данные"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Синхронизация данных через WebDAV или локально",
    ),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "Резервная копия зашифрована AES-256",
    ),
    "backupFileInvalid": MessageLookupByLibrary.simpleMessage(
      "Файл резервной копии повреждён или недействителен",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage(
      "Пароль резервной копии",
    ),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "Шифрование AES-256 (пусто — без пароля)",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "Эта резервная копия зашифрована, введите пароль",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются только латинские буквы, цифры и символы",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "Неверный пароль резервной копии",
    ),
    "backupProfiles": MessageLookupByLibrary.simpleMessage("Только профили"),
    "backupScopeAllDesc": MessageLookupByLibrary.simpleMessage(
      "Профили и все настройки приложения",
    ),
    "backupScopeProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "Подписки, скрипты переопределения, узлы и управляемый режим",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование успешно",
    ),
    "basicConfig": MessageLookupByLibrary.simpleMessage("Конфигурация ядра"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "Глобальное изменение конфигурации ядра",
    ),
    "batchDelete": MessageLookupByLibrary.simpleMessage("Массовое удаление"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Оптимизация батареи",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Запросить добавление в белый список энергосбережения",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Привязать"),
    "blacklist": MessageLookupByLibrary.simpleMessage("Чёрный список"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage(
      "Режим чёрного списка",
    ),
    "blockComment": MessageLookupByLibrary.simpleMessage("Комментарий"),
    "builtIn": MessageLookupByLibrary.simpleMessage("Встроенный"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("Ссылка на подписку"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "Импортировать как новую подписку и добавить",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage(
      "Свернуть участников",
    ),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "При включении в списке отображается только информация об объединённой подписке; нажмите в правом нижнем углу карточки, чтобы развернуть или свернуть",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "Одинаковые узлы сохраняются один раз, приоритет у первых участников",
    ),
    "bundleExpand": MessageLookupByLibrary.simpleMessage("Развернуть"),
    "bundleFailures": m5,
    "bundleMemberFailed": m6,
    "bundleMemberLimit": m7,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("Участники"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "Нажмите, чтобы изменить префикс узлов, перетащите для порядка",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы одного участника",
    ),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage(
      "Ожидает импорта",
    ),
    "bundleProxies": m8,
    "bundleReportDesc": m9,
    "bundleSummary": m10,
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Исключить домены"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Работает только при включённом системном прокси",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Исключить локальные сети (LAN)",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Направлять локальные IP-адреса в обход прокси",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "Алгоритм кэширования",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Кэш повреждён. Очистить?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Доступ к камере запрещён",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Для сканирования QR-кода требуется доступ к камере. Пожалуйста, предоставьте разрешение в настройках.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Показать системные приложения",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Отменить выбор"),
    "cancelSelectAllConfirm": MessageLookupByLibrary.simpleMessage(
      "Снять выбор с выбранных приложений?",
    ),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("Все"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("Китай (прямой)"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("Криптовалюта"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage(
      "Для разработчиков",
    ),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("Игровой центр"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("Сообщество"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("Стриминг"),
    "change": MessageLookupByLibrary.simpleMessage("Сменить"),
    "chasingDots": MessageLookupByLibrary.simpleMessage("Догоняющие точки"),
    "checkError": MessageLookupByLibrary.simpleMessage("Ошибка проверки"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("Timeout"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "Добавьте профиль",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Проверить обновления"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "Установлена последняя версия",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage(
      "Проверьте правильность URL",
    ),
    "checking": MessageLookupByLibrary.simpleMessage("Проверка..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage(
      "Выбрать узел или группу",
    ),
    "circle": MessageLookupByLibrary.simpleMessage("Круг"),
    "clear": MessageLookupByLibrary.simpleMessage("Очистить"),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("Очистить кэш"),
    "clearData": MessageLookupByLibrary.simpleMessage("Очистить данные"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "Это действие сбросит настройки приложения. Пожалуйста, сделайте резервную копию. Вы уверены, что хотите продолжить?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage(
      "Опасная операция",
    ),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage(
      "Очистить историю",
    ),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "История задержки всех профилей будет удалена. Это действие необратимо",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("Сбросить фильтры"),
    "clipboard": MessageLookupByLibrary.simpleMessage("Буфер обмена"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Распознаёт ссылки подписок и узлов",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("Экспорт в буфер"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("Импорт из буфера"),
    "close": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "closeAll": MessageLookupByLibrary.simpleMessage("Закрыть все"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage(
      "Условия использования Cloudflare",
    ),
    "collapse": MessageLookupByLibrary.simpleMessage("Свернуть"),
    "color": MessageLookupByLibrary.simpleMessage("Цвет"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Цветовые схемы"),
    "columns": MessageLookupByLibrary.simpleMessage("Колонки"),
    "compatible": MessageLookupByLibrary.simpleMessage("Режим совместимости"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Включает полную поддержку Clash с потерей некоторых функций",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage(
      "Лимит параллелизма",
    ),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "Максимальное количество параллельных тестов задержки",
    ),
    "configInfo": MessageLookupByLibrary.simpleMessage("Конфигурация"),
    "configShareYaml": MessageLookupByLibrary.simpleMessage(
      "Поделиться конфигурацией (YAML)",
    ),
    "configViewEdit": MessageLookupByLibrary.simpleMessage(
      "Просмотр конфигурации (правка)",
    ),
    "configViewReadOnly": MessageLookupByLibrary.simpleMessage(
      "Просмотр конфигурации (только чтение)",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Подтвердить"),
    "connection": MessageLookupByLibrary.simpleMessage("Соединения"),
    "connections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("Активные"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("Закрытые"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр активных и закрытых соединений",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage(
      "Сортировка соединений",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("Подключение: "),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("Проверка связи"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "Проверить доступность маршрута этого узла",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("Связаться со мной"),
    "content": MessageLookupByLibrary.simpleMessage("Содержимое"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Контентная тема"),
    "continent": MessageLookupByLibrary.simpleMessage("Континент"),
    "contributors": MessageLookupByLibrary.simpleMessage(
      "Участники (в случайном порядке)",
    ),
    "controlSecret": MessageLookupByLibrary.simpleMessage("Пароль управления"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "Пароль для доступа к RESTful API",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "Скопировано в буфер обмена",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Копировать"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Копировать переменные окружения",
    ),
    "copyLink": MessageLookupByLibrary.simpleMessage("Копировать ссылку"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "core": MessageLookupByLibrary.simpleMessage("Ядро"),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "Авторизация ядра не применилась: у запущенного ядра нет CAP_NET_ADMIN, TUN может не работать",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("Информация о ядре"),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "Ядро находится на файловой системе, смонтированной с nosuid, поэтому file capabilities и setuid не действуют",
    ),
    "coreMountNosuidAppImage": MessageLookupByLibrary.simpleMessage(
      "Ядро находится на файловой системе, смонтированной с nosuid, поэтому AppImage не может включить TUN. Установите пакет deb или rpm",
    ),
    "coreMountReadOnly": MessageLookupByLibrary.simpleMessage(
      "Приложение запущено из расположения только для чтения, поэтому TUN включить нельзя. Переместите его в папку «Программы» и откройте снова",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Статус ядра"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("Приостановлено"),
    "country": MessageLookupByLibrary.simpleMessage("Регион"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("Страна / Регион"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Тест сбоя"),
    "create": MessageLookupByLibrary.simpleMessage("Создать"),
    "creationTime": MessageLookupByLibrary.simpleMessage("Время создания"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("Сетка кубов"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("Текущий выбор"),
    "custom": MessageLookupByLibrary.simpleMessage("Пользовательский"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "Пользовательский заголовок",
    ),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage(
      "Пользовательский URL набора правил",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("Свои правила"),
    "customUrl": MessageLookupByLibrary.simpleMessage("Пользовательский URL"),
    "cut": MessageLookupByLibrary.simpleMessage("Вырезать"),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("Танцующий квадрат"),
    "dark": MessageLookupByLibrary.simpleMessage("Тёмная"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Главная"),
    "dashboardAverage": m11,
    "dashboardPanel": MessageLookupByLibrary.simpleMessage("Панель"),
    "dashboardPanelHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "Открывать зашифрованную онлайн-панель по умолчанию",
    ),
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("Всего"),
    "days": m12,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("Шлюз"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "DNS по умолчанию",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешение DNS-серверов",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "defaultText": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "delay": MessageLookupByLibrary.simpleMessage("Задержка"),
    "delayAllFailed": MessageLookupByLibrary.simpleMessage(
      "Все тесты неудачны",
    ),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("Анимация задержки"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка анимации при тестировании",
    ),
    "delayChartMode": m13,
    "delayChartNow": MessageLookupByLibrary.simpleMessage("Сейчас"),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage("Записей нет"),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage(
      "История задержки отключена",
    ),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "При включении результаты тестов хранятся локально до 7 дней для графиков и оценки здоровья",
    ),
    "delayHistorySettings": MessageLookupByLibrary.simpleMessage(
      "Настройки здоровья",
    ),
    "delayHistorySummary": m14,
    "delayHistoryUsage": m15,
    "delaySort": MessageLookupByLibrary.simpleMessage("По задержке"),
    "delayStability": MessageLookupByLibrary.simpleMessage("Стабильность"),
    "delayStabilityHint": MessageLookupByLibrary.simpleMessage(
      "Оценка — после 3 проверок; далее не чаще раза в минуту\nДанные хранятся до 7 дней; прошедшие часы объединяются в одну запись\nРазброс: насколько самые медленные 10% проверок медленнее медианы",
    ),
    "delaySwing": MessageLookupByLibrary.simpleMessage("Разброс"),
    "delayTrend": MessageLookupByLibrary.simpleMessage("Динамика"),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteItemsTip": m16,
    "deleteLocalNodesTip": m17,
    "deleteMemberTip": m18,
    "deleteMultipTip": m19,
    "deleteNodeRulesTip": m20,
    "deleteTip": m21,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage(
      "Удалить перенаправление",
    ),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Bettbox глубоко проработан на базе мощного и гибкого ядра Mihomo и ориентирован на лучший клиентский опыт. Наше видение: Connecting Open Source and AI, Accelerating Innovation",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Адрес назначения"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Геолокация назначения",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "IP ASN назначения",
    ),
    "details": MessageLookupByLibrary.simpleMessage("Подробности"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Зависит от сторонних API, только для справки",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Режим разработчика"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Режим разработчика включён.",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "Включить преобразование IP4P",
    ),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "Преобразование IP4P в диалере",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Напрямую"),
    "directModeNoProxy": MessageLookupByLibrary.simpleMessage(
      "Прямой режим, прокси не используются",
    ),
    "directNameserver": MessageLookupByLibrary.simpleMessage(
      "DNS для прямого подключения",
    ),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешение прямых доменов",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "Прямой DNS учитывает политики DNS",
    ),
    "directUpdate": MessageLookupByLibrary.simpleMessage(
      "Обновлять через прямое подключение",
    ),
    "disableDelayHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Отключить и удалить записи?",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("Отключить QUIC"),
    "disableQuicBypassDirect": MessageLookupByLibrary.simpleMessage(
      "Обходить напрямую",
    ),
    "disableQuicBypassDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматически пропускать прямой трафик QUIC",
    ),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "Отключить QUIC для устранения сетевых проблем",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "При включённом скрипте отключение QUIC не действует",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("Отключено"),
    "disclaimer": MessageLookupByLibrary.simpleMessage(
      "Ответственность и конфиденциальность",
    ),
    "disclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "Нажимая «Согласен», вы подтверждаете, что ознакомились с изложенным выше",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Это бесплатное ПО с открытым исходным кодом только для личного использования: обучения, тестирования и отладки сети. Действия прокси-провайдеров и серверов-узлов никак не связаны с этим ПО",
    ),
    "disclaimerTitle": MessageLookupByLibrary.simpleMessage(
      "Отказ от ответственности",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Доступна новая версия",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("Доступно обновление"),
    "display": MessageLookupByLibrary.simpleMessage("Отображение"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Кэш FakeIP и DNS очищен",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("Настройки DNS"),
    "dnsFakeIpAssign": MessageLookupByLibrary.simpleMessage(
      "выдаётся виртуальный адрес",
    ),
    "dnsFakeIpPool": m22,
    "dnsFakeIpReal": MessageLookupByLibrary.simpleMessage(
      "возвращается реальный адрес",
    ),
    "dnsFallbackDomain": m23,
    "dnsFallbackGeoip": m24,
    "dnsFallbackIpcidr": m25,
    "dnsFilterBlack": m26,
    "dnsFilterRule": m27,
    "dnsFilterWhite": m28,
    "dnsHijack": MessageLookupByLibrary.simpleMessage("Перехват DNS"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Перехватывать системный DNS и передавать его ядру",
    ),
    "dnsHostsAnswered": MessageLookupByLibrary.simpleMessage("Ответ из Hosts"),
    "dnsHostsBoth": MessageLookupByLibrary.simpleMessage(
      "Hosts профиля и системы",
    ),
    "dnsHostsDial": m29,
    "dnsHostsMapped": m30,
    "dnsHostsProfile": MessageLookupByLibrary.simpleMessage("Hosts профиля"),
    "dnsMatchedRule": MessageLookupByLibrary.simpleMessage("Совпавшее правило"),
    "dnsMiss": MessageLookupByLibrary.simpleMessage("Нет совпадения"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "dnsMoreItems": m31,
    "dnsNotConfigured": MessageLookupByLibrary.simpleMessage("Не настроено"),
    "dnsNotEnabled": MessageLookupByLibrary.simpleMessage(
      "DNS не включён в текущем профиле",
    ),
    "dnsOutbound": MessageLookupByLibrary.simpleMessage("Исходящий"),
    "dnsPolicyHit": m32,
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("Сравнение"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "Параллельно через правила, системный DNS и сервер — для выявления подмены и различий маршрутизации",
    ),
    "dnsQueryFakeIpOff": m33,
    "dnsQueryFakeIpOn": m34,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage(
      "в чёрном списке",
    ),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "нет в чёрном списке",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "правило: fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "правило: real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage(
      "в белом списке",
    ),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "нет в белом списке",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("Домен"),
    "dnsQueryHostsHit": m35,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("Записей нет"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal: будет возвращён реальный IP, правила сопоставляются по IP",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host: будет возвращён реальный IP, домен восстанавливается при подключении",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS-сервер"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "например 1.1.1.1, https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Неверный DNS-сервер",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "Прокси не запущен, «По правилам» недоступно",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("Системный DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "Итоговый выход — DIRECT, ядро разрешает локально и подключается напрямую",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "Итоговый выход — DIRECT, прямое подключение к адресу из Hosts",
    ),
    "dnsQueryViaProxy": m36,
    "dnsQueryViaProxyHosts": m37,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage(
      "Отклонено правилами",
    ),
    "dnsRemoteResolve": MessageLookupByLibrary.simpleMessage(
      "Разрешается удалённо прокси-узлом",
    ),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("Разрешение DNS"),
    "dnsResolveFlow": MessageLookupByLibrary.simpleMessage(
      "Порядок разрешения",
    ),
    "dnsRouting": MessageLookupByLibrary.simpleMessage("Маршрутизация"),
    "dnsRuleIndex": m38,
    "dnsRuntimeConfig": MessageLookupByLibrary.simpleMessage(
      "Просмотр текущей конфигурации DNS",
    ),
    "dnsStageFakeIp": MessageLookupByLibrary.simpleMessage("Фильтр Fake-IP"),
    "dnsStageFallback": MessageLookupByLibrary.simpleMessage("Резервный DNS"),
    "dnsStageMain": MessageLookupByLibrary.simpleMessage("DNS по умолчанию"),
    "dnsStagePolicy": MessageLookupByLibrary.simpleMessage(
      "Серверы по доменам",
    ),
    "dnsTestDomain": MessageLookupByLibrary.simpleMessage("Тестовый домен"),
    "dnsTrace": MessageLookupByLibrary.simpleMessage("Трассировка разрешения"),
    "dnsTraceDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр рабочей конфигурации и трассировка разрешения домена",
    ),
    "dnsUnused": MessageLookupByLibrary.simpleMessage("Не используется"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "domain": MessageLookupByLibrary.simpleMessage("Домен"),
    "domainRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "Один домен в строке: +. включает все поддомены, * только один уровень",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("Двойной отскок"),
    "download": MessageLookupByLibrary.simpleMessage("Загрузка"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("Поддержка Doze"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "Синхронизация с режимом сна Android",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("Двойное кольцо"),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("Цвет обоев"),
    "easytierDesc": MessageLookupByLibrary.simpleMessage(
      "Подключиться к сети EasyTier по имени и секрету",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editRoute": MessageLookupByLibrary.simpleMessage("Изменить маршрут"),
    "editTunnel": MessageLookupByLibrary.simpleMessage(
      "Изменить перенаправление",
    ),
    "editUser": MessageLookupByLibrary.simpleMessage(
      "Редактировать пользователя",
    ),
    "emptyTip": m39,
    "enable": MessageLookupByLibrary.simpleMessage("Включить"),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("Анализ сбоев"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "Отправка отчётов о сбоях при необходимости",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение",
    ),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("Скорость в трее"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать скорость в строке меню",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("Включено"),
    "entries": MessageLookupByLibrary.simpleMessage(" записей"),
    "example": MessageLookupByLibrary.simpleMessage("Пример"),
    "exclude": MessageLookupByLibrary.simpleMessage("Скрыть из недавних"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "Скрыть приложение из недавних задач",
    ),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("Выход"),
    "expand": MessageLookupByLibrary.simpleMessage("Максимальная"),
    "experimental": MessageLookupByLibrary.simpleMessage("Экспериментальное"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Экспериментальные настройки, используйте с осторожностью",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("Срок действия"),
    "expired": MessageLookupByLibrary.simpleMessage("Истёк"),
    "export": MessageLookupByLibrary.simpleMessage("Экспорт"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Экспорт файла"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Экспорт логов"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Экспорт успешен"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Экспрессивный"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "Внешнее управление",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Управление ядром через REST API",
    ),
    "externalControllerPort": MessageLookupByLibrary.simpleMessage(
      "Порт внешнего управления",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("Внешняя ссылка"),
    "externalResources": MessageLookupByLibrary.simpleMessage(
      "Внешние ресурсы",
    ),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("Затухающий круг"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("Затухающий куб"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("Затухающие точки"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("Затухающая сетка"),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage(
      "Режим фильтрации FakeIP",
    ),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "Указать режим фильтрации FakeIP",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Фильтр FakeIP"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Диапазон FakeIP"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("Диапазон FakeIPv6"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("Время жизни FakeIP"),
    "fallback": MessageLookupByLibrary.simpleMessage("Резервный DNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "Параллельный опрос резервного DNS",
    ),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Одновременный опрос основного и резервного DNS",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Обычно используются зарубежные DNS",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("Быстро"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      " Из-за ограничений системных разрешений на Android может потребоваться отключить \'Разрешить обход VPN\' в настройках сети для более точных результатов",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("Оптимизация FCM"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Повышает стабильность FCM при прямом подключении",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) — кроссплатформенное решение для обмена сообщениями. Поддержка подключения зависит от устройства и сети, поэтому результаты носят справочный характер.",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Высокая точность"),
    "file": MessageLookupByLibrary.simpleMessage("Файл"),
    "fileDesc": MessageLookupByLibrary.simpleMessage(
      "Загрузить файл конфигурации",
    ),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "Файл изменён. Сохранить изменения?",
    ),
    "fileNotFound": MessageLookupByLibrary.simpleMessage(
      "Файл больше не существует",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Скрыть системные приложения",
    ),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("Всегда"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "Всегда включено, в списке соединений видны значки приложений",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage(
      "Определение процессов",
    ),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "Включить определение процессов",
    ),
    "findProcessOff": MessageLookupByLibrary.simpleMessage("Выключено"),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "Правила процессов не действуют — выше производительность",
    ),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage("По требованию"),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "Включается только при наличии правил процессов (оптимально)",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("Помечен"),
    "fluctuation": MessageLookupByLibrary.simpleMessage("Высокая"),
    "foldingCube": MessageLookupByLibrary.simpleMessage("Складывающийся куб"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Шрифт"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Принудительное DNS-отображение",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Принудительно отображать результаты DNS на соединение",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage(
      "Принудительный сниффинг доменов",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("Очистка кеша ядра"),
    "formatError": MessageLookupByLibrary.simpleMessage("Проверьте формат"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4 колонки"),
    "frontMissing": m41,
    "frontProxy": MessageLookupByLibrary.simpleMessage("Входной прокси"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "Текущий входной узел не поддерживает UDP. Проверьте настройки",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Фруктовый микс"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("Холодный перезапуск"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро полностью перезапускается, память освобождается полнее",
    ),
    "fullRulesTip": MessageLookupByLibrary.simpleMessage(
      "Обнаружены полные правила: вместо отсутствующей цели берётся цель MATCH",
    ),
    "general": MessageLookupByLibrary.simpleMessage("Общие"),
    "generalDesc": MessageLookupByLibrary.simpleMessage(
      "Изменить глобальные настройки",
    ),
    "generate": MessageLookupByLibrary.simpleMessage("Создать"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "Создать из приватного ключа",
    ),
    "generateQrCode": MessageLookupByLibrary.simpleMessage("Создать QR-код"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("Сгенерировать"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage(
      "Встроенные ресурсы GEO",
    ),
    "geoData": MessageLookupByLibrary.simpleMessage("Геоданные"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Экономия памяти GEO",
    ),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать загрузчик GEO с низким потреблением памяти",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("Загрузка GEO"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("Код GeoIP"),
    "global": MessageLookupByLibrary.simpleMessage("Глобально"),
    "go": MessageLookupByLibrary.simpleMessage("Перейти"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Перейти к загрузке"),
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "Перетащите, чтобы изменить порядок групп; изменения вступят в силу после подтверждения и сохранения",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("Исправление шрифта"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "Встроенный шрифт для исправления отображения",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Кэшировать изменения?",
    ),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage(
      "Таймаут проверки",
    ),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Таймаут проверки работоспособности узлов",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("Объекты кучи"),
    "helpAbout": m42,
    "helpAboutRules": MessageLookupByLibrary.simpleMessage("Справка: правила"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Скрыть недоступные узлы",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("Высокий приоритет"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Повысить приоритет приложения и ядра",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("Здоровье узлов"),
    "hitCount": m43,
    "host": MessageLookupByLibrary.simpleMessage("Хост"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage(
      "Добавить hosts к текущей конфигурации",
    ),
    "hotReload": MessageLookupByLibrary.simpleMessage("Горячая перезагрузка"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро продолжает работать, подписки переключаются быстрее",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage(
      "Конфликт горячих клавиш",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Управление горячими клавишами",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "Управление приложением с клавиатуры",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("Песочные часы"),
    "hours": m44,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage(
      "HTTP порты сниффера",
    ),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("Пересылка ICMP"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Включить поддержку ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("Иконка"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage(
      "Настройки значков",
    ),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка значков ICON групп прокси",
    ),
    "iconCount": m45,
    "iconSets": MessageLookupByLibrary.simpleMessage("Наборы значков"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Стиль иконок"),
    "iconStyleCupertino": MessageLookupByLibrary.simpleMessage("Cupertino"),
    "iconStyleCupertinoDesc": MessageLookupByLibrary.simpleMessage(
      "Классический стиль Apple iOS / SF Symbols",
    ),
    "iconStyleMaterial": MessageLookupByLibrary.simpleMessage("Material"),
    "iconStyleMaterialDesc": MessageLookupByLibrary.simpleMessage(
      "Официальный стиль Google Material Design",
    ),
    "iconStylePhosphor": MessageLookupByLibrary.simpleMessage("Phosphor"),
    "iconStylePhosphorDesc": MessageLookupByLibrary.simpleMessage(
      "Современный геометрический минималистичный стиль",
    ),
    "iconUrl": MessageLookupByLibrary.simpleMessage("URL значка"),
    "import": MessageLookupByLibrary.simpleMessage("Импорт"),
    "importFailed": MessageLookupByLibrary.simpleMessage("Ошибка импорта"),
    "importFile": MessageLookupByLibrary.simpleMessage("Импорт из файла"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("Импорт из кода"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Импорт из URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "inUse": MessageLookupByLibrary.simpleMessage("Текущий"),
    "inbound": MessageLookupByLibrary.simpleMessage("Входящее"),
    "inboundWithUser": m46,
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Бессрочно"),
    "infoGroups": MessageLookupByLibrary.simpleMessage("Группы"),
    "infoNodes": MessageLookupByLibrary.simpleMessage("Узлы"),
    "infoRules": MessageLookupByLibrary.simpleMessage("Правила"),
    "init": MessageLookupByLibrary.simpleMessage("Инициализация"),
    "injectNode": MessageLookupByLibrary.simpleMessage(
      "Внедрить в этот профиль",
    ),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Вне управляемого режима и режима скрипта действует только для текущего профиля",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "Группы прокси можно выбрать после загрузки текущего профиля",
    ),
    "injectNodeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "В управляемом режиме и режиме скрипта по умолчанию действует глобально",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "Введите корректное сочетание клавиш",
    ),
    "install": MessageLookupByLibrary.simpleMessage("Установить"),
    "installTime": MessageLookupByLibrary.simpleMessage("Время установки"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("Умный выбор"),
    "intelligentSelectedConfirm": MessageLookupByLibrary.simpleMessage(
      "Выбрать автоматически по предустановленным правилам?",
    ),
    "internalTraffic": MessageLookupByLibrary.simpleMessage(
      "Внутренний трафик",
    ),
    "internet": MessageLookupByLibrary.simpleMessage("Интернет"),
    "interval": MessageLookupByLibrary.simpleMessage("Интервал"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("LAN и шлюз"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Локальный IP"),
    "invalidCidrTip": m47,
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Недопустимый набор значков",
    ),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "Неверный формат IP или CIDR",
    ),
    "ip": MessageLookupByLibrary.simpleMessage("IP"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP-адрес"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Режим отображения",
    ),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage(
      "Прямой локальный IP",
    ),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP или домен"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите корректный IP или домен",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("Локальная сеть"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("Мой IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage(
      "IP узла по умолчанию",
    ),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось разрешить домен",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("Результаты"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("Скрывать IP"),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("Индикатор риска IP"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("Высокий"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("Низкий"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("Средний"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("Анонимный VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage(
      "Отметки в чёрных списках",
    ),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("Проверить чистоту IP"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage(
      "Коммерческий сервер",
    ),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("Дата-центр"),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("Высокий риск"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage(
      "Введите IP для проверки",
    ),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage(
      "Премиальный резидентный IP",
    ),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage(
      "Хостинг или прокси",
    ),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("Имя хоста"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите действительный публичный IP",
    ),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("Низкий риск"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("Средний риск"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage(
      "Наблюдаемый трафик",
    ),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage(
      "Трафик оператора",
    ),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage(
      "Тип подключения",
    ),
    "ipRiskNoteDirect": m48,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "Оценка касается только веб-трафика; риск для другого трафика может отличаться.",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "Оценка мошенничества (0–100) отражает долю веб-трафика с этого IP, которую Scamalytics подозревает в мошенничестве.",
    ),
    "ipRiskNoteIndirect": m49,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("Владелец"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "Может проксировать трафик из других регионов; реальный пользователь может находиться где угодно",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage(
      "Подозрение на мошенничество",
    ),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Об оценке мошенничества",
    ),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "Веб-трафик с этого IP, вероятно, связан с мошенниками.",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "Веб-трафик с этого IP с очень высокой вероятностью связан с мошенниками.",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("Тип прокси"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage(
      "Публичный прокси",
    ),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage(
      "Резидентный прокси",
    ),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("Индекс риска"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage(
      "Поисковый робот",
    ),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("Сервер"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("Почти весь"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage(
      "Очень малая часть",
    ),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("Часть"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("Источник"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Выходной узел Tor"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage(
      "Очень высокий риск",
    ),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Веб-прокси"),
    "ipRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "Одна подсеть с маской в строке, IPv4 или IPv6",
    ),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP/CIDR"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "Адрес сервера, например 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "Введите адрес сервера",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("Адреса устройства"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("Скорость отправки"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("Оба"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("Клиент"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("Команды iperf3"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("Подключение…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("Направление"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("Тест завершён"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("Длительность"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "Сервер занят другим тестом. Повторите позже",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "Тест прерван",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить сервер",
    ),
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "Неожиданный ответ. Возможно, это не сервер iPerf3",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "Подключение отклонено. Убедитесь, что сервер iPerf3 запущен",
    ),
    "iperfErrorServer": m50,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Время подключения истекло. Проверьте адрес и сеть",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "Ошибка UDP-рукопожатия. Возможно, его блокирует брандмауэр",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "Не удаётся связаться с сервером",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "Если другие устройства не могут подключиться, разрешите входящие подключения для ядра Bettbox в брандмауэре.",
    ),
    "iperfLostPackets": m51,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес в локальной сети не найден. Проверьте подключение к Wi-Fi или Ethernet",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("Потоки"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("Узел"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("Порт"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите порт от 1 до 65535",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("Протокол"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "Введите адрес сервера или отсканируйте QR-код",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("Приём"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("Результат"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("Повторить"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("Повторы"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("Задержка RTT"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("Идёт тест"),
    "iperfScan": MessageLookupByLibrary.simpleMessage(
      "Сканировать для подключения",
    ),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "Отсканируйте в Bettbox на другом устройстве, чтобы подключиться одним касанием",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "Это не QR-код подключения iPerf3",
    ),
    "iperfScanned": m52,
    "iperfSeconds": m53,
    "iperfSend": MessageLookupByLibrary.simpleMessage("Передача"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("Сервер"),
    "iperfServerListening": m54,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("Сервер не запущен"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "После запуска другие устройства смогут подключиться по QR-коду или по адресу этого устройства",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage(
      "Запустить сервер",
    ),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage(
      "Остановить сервер",
    ),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "Сервер работает, только пока открыта эта страница, и останавливается при выходе. Пока он работает, экран не гаснет.",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("Начать тест"),
    "iperfStreams": m55,
    "iperfTest": MessageLookupByLibrary.simpleMessage("Инструмент iPerf3"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "Пропускная способность между устройствами в локальной сети, совместимо с iperf3",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("Скорость"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("Объём"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP-порт занят, доступны только тесты TCP.",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("Ожидание клиента"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("Включить поддержку IPv6"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить входящие IPv6",
    ),
    "isp": MessageLookupByLibrary.simpleMessage("Провайдер"),
    "itemPerLineCommaTip": MessageLookupByLibrary.simpleMessage(
      "По одному в строке или через запятую",
    ),
    "itemPerLineTip": MessageLookupByLibrary.simpleMessage(
      "По одному в строке",
    ),
    "itemsCount": m56,
    "joinGroups": MessageLookupByLibrary.simpleMessage(
      "Добавить в группы прокси",
    ),
    "just": MessageLookupByLibrary.simpleMessage("Только что"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Интервал TCP keep-alive",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("Закрепить в Dock"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage(
      "Сохранять иконку приложения в Dock",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Ключ"),
    "keywordMultiple": MessageLookupByLibrary.simpleMessage("Несколько слов"),
    "keywordSingle": MessageLookupByLibrary.simpleMessage("Одно слово"),
    "keywords": MessageLookupByLibrary.simpleMessage("Ключевые слова"),
    "lanFirewallTip": MessageLookupByLibrary.simpleMessage(
      "Устройства в локальной сети не смогут подключиться к ядру Bettbox, пока это не разрешит брандмауэр. Добавить правило, разрешающее доступ только устройствам локальной подсети? Потребуются права администратора.",
    ),
    "lanSharing": MessageLookupByLibrary.simpleMessage("Общий доступ в LAN"),
    "landingNode": MessageLookupByLibrary.simpleMessage("Выходной узел"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Подключается через выбранный предшествующий прокси и добавляется в выбранные группы прокси",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "Большие наборы правил занимают больше памяти",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage(
      "Последнее редактирование",
    ),
    "lastGenerated": MessageLookupByLibrary.simpleMessage(
      "Последняя генерация",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Ширина"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("Действие ЛКМ"),
    "light": MessageLookupByLibrary.simpleMessage("Светлая"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("Только Originals"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("Перенос строк"),
    "list": MessageLookupByLibrary.simpleMessage("Список"),
    "listen": MessageLookupByLibrary.simpleMessage("Прослушивание"),
    "local": MessageLookupByLibrary.simpleMessage("Локальное хранилище"),
    "localAutoGroup": MessageLookupByLibrary.simpleMessage("Автовыбор"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("Бэкап в файл"),
    "localFile": MessageLookupByLibrary.simpleMessage("Локальный файл"),
    "localNetworkPermissionTip": MessageLookupByLibrary.simpleMessage(
      "Для доступа из LAN нужно разрешение «Локальная сеть». Включите его для Bettbox в настройках системы.",
    ),
    "localNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Прямое подключение, узел автоматически попадает в группы этого профиля",
    ),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("Средняя"),
    "localPingBytes": m57,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("Порт закрыт"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("Количество"),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping завершён"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "Система запрещает ICMP. Используйте TCP или UDP Ping",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Не удалось отправить пакеты Ping",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "Не удалось разрешить домен",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage("Ошибка отправки"),
    "localPingFrom": m58,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("Шлюз"),
    "localPingListLimit": m59,
    "localPingMax": MessageLookupByLibrary.simpleMessage("Макс."),
    "localPingMin": MessageLookupByLibrary.simpleMessage("Мин."),
    "localPingReady": MessageLookupByLibrary.simpleMessage(
      "Выберите цель для запуска",
    ),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("Получено"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage(
      "Разрешение имени",
    ),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Результат Ping"),
    "localPingRttSummary": m60,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("Идёт проверка"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("Отправлено"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("Размер пакета"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("Начать Ping"),
    "localPingStats": m61,
    "localPingSummary": m62,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage(
      "Домен или IP-адрес",
    ),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping измеряет время установки соединения. Отказ в соединении тоже означает, что узел доступен",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage(
      "Превышено время ожидания",
    ),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "На порт 53 отправляется DNS-запрос с ожиданием ответа. Большинство других портов не отвечают, поэтому тайм-аут не означает недоступность",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage(
      "Узел недоступен",
    ),
    "localProfile": MessageLookupByLibrary.simpleMessage("Мой профиль"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Восстановление из файла",
    ),
    "localSelectGroup": MessageLookupByLibrary.simpleMessage("Выбор узла"),
    "locate": MessageLookupByLibrary.simpleMessage("Найти"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("Закрепить узел"),
    "log": MessageLookupByLibrary.simpleMessage("Лог"),
    "logAiSearch": MessageLookupByLibrary.simpleMessage("Поиск с ИИ"),
    "logLevel": MessageLookupByLibrary.simpleMessage("Уровень логов"),
    "logLevelDebugHint": m63,
    "logcat": MessageLookupByLibrary.simpleMessage("Сбор логов"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("Показать раздел логов"),
    "logs": MessageLookupByLibrary.simpleMessage("Логи"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("Просмотр логов"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Тест логов"),
    "lookupDnsGuide": MessageLookupByLibrary.simpleMessage(
      "DNS переводит доменные имена в IP-адреса. Выберите способ разрешения и тип записи, затем выполните поиск. Включите «Сравнение», чтобы увидеть ответы нескольких DNS сразу",
    ),
    "lookupDnsGuideTitle": MessageLookupByLibrary.simpleMessage("Проверка DNS"),
    "lookupDnsHelp": MessageLookupByLibrary.simpleMessage(
      "DNS переводит доменные имена в IP-адреса, и разные серверы могут давать разные ответы",
    ),
    "lookupHelpAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес IPv4 / IPv6 этого домена",
    ),
    "lookupHelpAsn": MessageLookupByLibrary.simpleMessage(
      "Номер сети, по которому видно, какой организации принадлежит IP",
    ),
    "lookupHelpBundle": MessageLookupByLibrary.simpleMessage(
      "Путь к набору внутри встроенного пакета. Его можно указать в конфигурации без изменений",
    ),
    "lookupHelpChain": MessageLookupByLibrary.simpleMessage(
      "Все шаги от группы прокси до конкретного узла",
    ),
    "lookupHelpCname": MessageLookupByLibrary.simpleMessage(
      "Псевдоним: домен указывает на другой домен",
    ),
    "lookupHelpCustom": MessageLookupByLibrary.simpleMessage(
      "Используется указанный вами DNS-сервер",
    ),
    "lookupHelpDomesticIp": MessageLookupByLibrary.simpleMessage(
      "IP, который видят сайты в материковом Китае",
    ),
    "lookupHelpFollow": MessageLookupByLibrary.simpleMessage(
      "Используются настройки DNS из текущей конфигурации. Прокси должен быть запущен",
    ),
    "lookupHelpGeoip": MessageLookupByLibrary.simpleMessage(
      "Наборы из диапазонов IP. Например, telegram содержит IP серверов Telegram",
    ),
    "lookupHelpGeosite": MessageLookupByLibrary.simpleMessage(
      "Наборы из доменов. Например, youtube содержит домены, связанные с YouTube",
    ),
    "lookupHelpLocal": MessageLookupByLibrary.simpleMessage(
      "IP этого устройства в локальной сети",
    ),
    "lookupHelpMatch": MessageLookupByLibrary.simpleMessage(
      "Правила проверяются сверху вниз, после первого совпадения проверка прекращается",
    ),
    "lookupHelpNodeIp": MessageLookupByLibrary.simpleMessage(
      "IP, который видят сайты при подключении через прокси",
    ),
    "lookupHelpOutbound": MessageLookupByLibrary.simpleMessage(
      "Узел, через который в итоге пойдёт сайт. «Напрямую» означает, что прокси не используется",
    ),
    "lookupHelpPort": MessageLookupByLibrary.simpleMessage(
      "Некоторые правила учитывают протокол и порт. Для обычных сайтов подойдёт TCP 443",
    ),
    "lookupHelpReferenced": MessageLookupByLibrary.simpleMessage(
      "Этот набор уже используется в текущей конфигурации",
    ),
    "lookupHelpResolve": MessageLookupByLibrary.simpleMessage(
      "Домен преобразуется в IP, только если это нужно для проверки правила по IP",
    ),
    "lookupHelpRisk": MessageLookupByLibrary.simpleMessage(
      "Нажмите значок щита, чтобы узнать, отмечен ли IP как прокси или рискованный",
    ),
    "lookupHelpSystem": MessageLookupByLibrary.simpleMessage(
      "Используется DNS, настроенный на этом устройстве",
    ),
    "lookupHelpTap": MessageLookupByLibrary.simpleMessage(
      "Нажатие на результат",
    ),
    "lookupHelpTapDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию открывается список правил. В настройках вверху страницы можно выбрать копирование ссылки",
    ),
    "lookupHelpTtl": MessageLookupByLibrary.simpleMessage(
      "Сколько секунд можно хранить ответ в кэше",
    ),
    "lookupIpHelp": MessageLookupByLibrary.simpleMessage(
      "Показывает местоположение и провайдера IP. Домен сначала преобразуется в IP, а при пустом поле отображается ваш IP",
    ),
    "lookupMrsGuide": MessageLookupByLibrary.simpleMessage(
      "MRS (Mihomo Rule Set) — это набор правил, где собраны однотипные сайты или IP. Введите домен или IP, чтобы узнать, в какие наборы он входит, и ссылайтесь на них в своих правилах",
    ),
    "lookupMrsGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Поиск наборов правил",
    ),
    "lookupMrsHelp": MessageLookupByLibrary.simpleMessage(
      "MRS (Mihomo Rule Set) — это набор правил. Однотипные сайты или IP собраны в один файл, поэтому одно правило охватывает всю группу",
    ),
    "lookupRuleGuide": MessageLookupByLibrary.simpleMessage(
      "Имитирует подключение, по очереди проверяет правила текущей конфигурации и показывает, через какой узел пойдёт сайт и какое правило это определило. Это только имитация, сам сайт не открывается",
    ),
    "lookupRuleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Проверка маршрута",
    ),
    "lookupRuleHelp": MessageLookupByLibrary.simpleMessage(
      "Имитирует подключение и по очереди проверяет правила текущей конфигурации, не открывая сам сайт",
    ),
    "loopback": MessageLookupByLibrary.simpleMessage("Разблокировка UWP"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "Инструмент для разблокировки UWP loopback",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Максимальная"),
    "managedMode": MessageLookupByLibrary.simpleMessage("Управляемый режим"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "Группы прокси и правила создаются встроенным скриптом",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "Если входного прокси нет, узел используется как обычный.",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage(
      "Параметры по умолчанию",
    ),
    "managedOptionsDesc": m64,
    "manualInput": MessageLookupByLibrary.simpleMessage("Ручной ввод"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("Обновить IP"),
    "matchRuleTip": MessageLookupByLibrary.simpleMessage(
      "Есть MATCH: правила после него не будут применяться",
    ),
    "maximize": MessageLookupByLibrary.simpleMessage("Развернуть"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("Все узлы"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "Все узлы, кроме DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("Тест"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage(
      "Нет узлов для проверки",
    ),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage(
      "Выберите, что проверить",
    ),
    "mediaBatchSummary": m65,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage(
      "Пакетная проверка узлов",
    ),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("Проверка доступности"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "Показывать цветные значки по умолчанию",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage(
      "Детали проверки доступности",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage(
      "Настройки отображения",
    ),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "Показывать больше сведений об IP",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage(
      "Прочие настройки",
    ),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "Больше платформ стриминга",
    ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Закрепить до 3 элементов в виджете",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "Обновлять только текущую категорию",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "Автообновление при смене узла",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "Можно выбрать максимум 3 элемента",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("Разблокировано"),
    "medianDelay": MessageLookupByLibrary.simpleMessage("Медиана"),
    "medianValue": m66,
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage(
      "Память уже в норме",
    ),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage(
      "Память и среда выполнения",
    ),
    "memoryFreed": m67,
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Память"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Текущее значение памяти — это динамическое потребление стека ядра во время выполнения, а не полная статистика памяти приложения, только для справки.",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("Слияние подписок"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Объединяет несколько подписок и управляет маршрутизацией в одном месте",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "Для объединения нужно не менее двух профилей",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("Объединён"),
    "mergedSubscriptionName": m68,
    "messageTest": MessageLookupByLibrary.simpleMessage("Тест сообщения"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "Это тестовое сообщение.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Минимальная"),
    "minimize": MessageLookupByLibrary.simpleMessage("Свернуть"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Сворачивать при выходе",
    ),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Изменить поведение при выходе",
    ),
    "minutes": m69,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "mixedRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "Одно правило в строке: приложения, домены, IP, порты и другое",
    ),
    "mixedRuleSetWarning": MessageLookupByLibrary.simpleMessage(
      "IP-правила нарушают порядок «сначала домены, затем IP», не рекомендуется",
    ),
    "mixedRules": MessageLookupByLibrary.simpleMessage("Смешанные правила"),
    "mode": MessageLookupByLibrary.simpleMessage("Режим"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Монохром"),
    "months": m70,
    "more": MessageLookupByLibrary.simpleMessage("Подробности"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage(
      "Подробная информация об IP",
    ),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("Копировать URL"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage(
      "Встроенный BundleMRS не найден",
    ),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("Совпадений нет"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить наборы правил",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("Используется"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage(
      "Разрешать домен по правилам DNS",
    ),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Если включено, домены разрешаются в IP по текущей настройке DNS, и эти IP тоже проверяются",
    ),
    "mrsRules": m71,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage(
      "Действие при нажатии",
    ),
    "mrsVia": m72,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("Список правил"),
    "name": MessageLookupByLibrary.simpleMessage("Имя"),
    "nameSort": MessageLookupByLibrary.simpleMessage("По имени"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Основной DNS"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешение доменов",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("Политика DNS"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Указать политику DNS для конкретных доменов",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage(
      "Копировать результат",
    ),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "Ответ STUN не получен: UDP может блокироваться файрволом, провайдером или узлом.",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "Большинство P2P-приложений и онлайн-игр будут работать нормально. Этот сервер не может точно определить тип среди NAT1–3 — для точного результата попробуйте другой сервер.",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: любой внешний узел может подключиться. Лучший вариант для P2P, игр и звонков.",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "NAT отсутствует, внешние узлы могут подключаться напрямую — идеально для P2P и игр.",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: отвечать может только тот адрес и порт, к которому вы обращались. Для части P2P и игр нужен релей.",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: отвечать могут только адреса, к которым вы обращались. Большинство P2P и игр работают.",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: для каждого адреса выделяется свой порт. Прямой P2P почти невозможен, нужен релей.",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "Не удалось определить тип NAT.",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться к STUN-серверу",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "Выбранный выход не поддерживает UDP",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("Внешний IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("Внешний порт"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("Фильтрация"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("Локальный IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("Сопоставление"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage(
      "Зависит от адреса",
    ),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage(
      "Зависит от адреса и порта",
    ),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage(
      "Зависит от назначения",
    ),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage(
      "Не зависит от адреса",
    ),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("Привязка"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("Фильтрация"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("Сопоставление"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("Сохранение порта"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("Сохраняется"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "При проверке через прокси результат показывает NAT на стороне узла, а не вашей локальной сети.",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("Случайный"),
    "natReady": MessageLookupByLibrary.simpleMessage(
      "Нажмите кнопку ниже, чтобы начать",
    ),
    "natResult": MessageLookupByLibrary.simpleMessage("Результат"),
    "natRetest": MessageLookupByLibrary.simpleMessage("Проверить снова"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN-сервер"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("Свой сервер"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "хост:порт, например stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите корректный хост:порт",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("Начать проверку"),
    "natTest": MessageLookupByLibrary.simpleMessage("Проверка NAT"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "Тип NAT, внешний адрес и доступность UDP",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("Тип NAT"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP заблокирован"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("Cone NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("Full Cone NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("Прямое подключение"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "Port Restricted Cone NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage(
      "Restricted Cone NAT",
    ),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage(
      "Симметричный NAT",
    ),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("Неизвестно"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "Анимация и отклик",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "Больше анимаций и тактильной отдачи",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "navTools": MessageLookupByLibrary.simpleMessage("Еще"),
    "network": MessageLookupByLibrary.simpleMessage("Сеть"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("Настройки сети"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("IP сети"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "Ошибка сети, попробуйте позже",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("Исправление сети"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "Исправляет значок сети в системе",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage(
      "Сетевой интерфейс",
    ),
    "networkLookup": MessageLookupByLibrary.simpleMessage("Проверка адреса"),
    "networkLookupDesc": MessageLookupByLibrary.simpleMessage(
      "Правила, DNS, наборы правил и сведения об IP",
    ),
    "networkMatch": MessageLookupByLibrary.simpleMessage("Сопоставление сети"),
    "networkMatchCellular": MessageLookupByLibrary.simpleMessage(
      "Мобильная сеть (Android)",
    ),
    "networkMatchCidr": MessageLookupByLibrary.simpleMessage(
      "Локальная подсеть",
    ),
    "networkMatchExampleDesc": MessageLookupByLibrary.simpleMessage(
      "Прокси остановится, если IP устройства входит в 192.168.10.0/24 или шлюз — 192.168.60.1",
    ),
    "networkMatchGateway": MessageLookupByLibrary.simpleMessage("IP шлюза"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "Введите IP, CIDR или Gateway:IP/CIDR",
    ),
    "networkMatchIp": MessageLookupByLibrary.simpleMessage("Локальный IP"),
    "networkMatchRule": MessageLookupByLibrary.simpleMessage(
      "Записи разделяются запятыми, не более 5. Достаточно совпадения с любой из них. Регистр в Gateway и Cellular не важен",
    ),
    "networkMatchTip": MessageLookupByLibrary.simpleMessage(
      "Прокси останавливается при подключении к подходящей сети и автоматически возобновляется после выхода из неё. Подходит для сетей, где прокси уже есть, например на роутере",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Скорость сети"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage(
      "Скорость в уведомлениях",
    ),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать скорость и подписку в панели уведомлений",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Тип сети"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Нейтральный"),
    "newLogsCount": m73,
    "noAnimation": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "Файл резервной копии не найден",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("Нет данных"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("Нет горячих клавиш"),
    "noIcon": MessageLookupByLibrary.simpleMessage("Без иконок"),
    "noInfo": MessageLookupByLibrary.simpleMessage("Нет информации"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage(
      "Нет подходящих логов",
    ),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Нет дополнительной информации",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("Приложения без сети"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("Без префикса"),
    "noProxy": MessageLookupByLibrary.simpleMessage("Нет прокси"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Создайте или добавьте профиль",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("Не резолвить IP"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "Статус недоступен",
    ),
    "noUsageData": MessageLookupByLibrary.simpleMessage("Нет статистики"),
    "node": MessageLookupByLibrary.simpleMessage("Узел"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются ссылки, Base64 и фрагменты YAML",
    ),
    "nodeDns": MessageLookupByLibrary.simpleMessage("Частный DNS узлов"),
    "nodeDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Сохранять политику частного DNS из профиля",
    ),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("Исключение узлов"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "Исключить все узлы, соответствующие шаблону",
    ),
    "nodeExclusionExample": MessageLookupByLibrary.simpleMessage(
      "Трафик|Срок|剩余|到期",
    ),
    "nodeExclusionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "Убирает узлы, которыми подписка показывает трафик и срок действия",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|Гонконг|🇭🇰",
    ),
    "nodeExclusionRule": MessageLookupByLibrary.simpleMessage(
      "Разделяйте слова знаком |, а не запятой. Можно использовать регулярные выражения. Регистр важен: HK не совпадает с hk",
    ),
    "nodeExclusionTip": MessageLookupByLibrary.simpleMessage(
      "Скрывает узлы, в названии которых есть ключевое слово, во всех профилях",
    ),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage(
      "Прочитать узлы из файла",
    ),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage(
      "Действительные узлы не найдены",
    ),
    "nodeImportFullConfig": MessageLookupByLibrary.simpleMessage(
      "Используйте стандартные ссылки или YAML для импорта",
    ),
    "nodeImportInnerFormat": MessageLookupByLibrary.simpleMessage(
      "Используйте стандартную URI-ссылку для импорта",
    ),
    "nodeImportSkipped": m74,
    "nodeImportSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Импортируйте обычные ссылки подписок на странице «Профили»",
    ),
    "nodeImportUnsupportedScheme": m75,
    "nodeImportUnsupportedTransport": m76,
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются ссылки, Base64 и YAML",
    ),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("Префикс узлов"),
    "nodePrefixValue": m77,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Сканировать QR-код узла",
    ),
    "nodeRole": MessageLookupByLibrary.simpleMessage("Назначение узла"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage(
      "Поделиться узлом (URI)",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("Недоступен"),
    "nodesAdded": m78,
    "nodesSort": MessageLookupByLibrary.simpleMessage("Сортировка узлов"),
    "nonManagedRuleTip": MessageLookupByLibrary.simpleMessage(
      "Правило добавлено только в текущий профиль",
    ),
    "none": MessageLookupByLibrary.simpleMessage("Нет"),
    "normalRange": MessageLookupByLibrary.simpleMessage("Норма"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("Не рекомендуется"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Невозможно выбрать эту группу прокси",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("Заблокировано"),
    "notification": MessageLookupByLibrary.simpleMessage("Уведомления"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage(
      "Высокий приоритет",
    ),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Постоянное уведомление с высоким приоритетом",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "Уведомления с высоким приоритетом могут решить проблемы работы в фоне на некоторых кастомных прошивках. Если ваш VPN работает нормально, рекомендуется оставить выключенным. Включить?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать службу времени NTP",
    ),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("Интервал обновления"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("Порт NTP"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("Сервер NTP"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("Статус NTP"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Включить службу времени NTP",
    ),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Узлов нет, сначала добавьте узел",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Нет профиля, добавьте его",
    ),
    "nullTip": m79,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage(
      "Нет UDP-соединений",
    ),
    "numberRangeInvalid": m80,
    "numberTip": m81,
    "oneColumn": MessageLookupByLibrary.simpleMessage("1 колонка"),
    "onePerLineTip": MessageLookupByLibrary.simpleMessage(
      "По одному в строке, можно вставить полные правила",
    ),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("Онлайн-панель"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Только иконки"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("Только сторонние"),
    "onlyShow": m82,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Только прокси-трафик",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Считать только трафик через прокси",
    ),
    "openDashboard": m83,
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("Открыть шлюз"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Открыть настройки"),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("Организация / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("Опции"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage(
      "Организация / Домен",
    ),
    "other": MessageLookupByLibrary.simpleMessage("Другое"),
    "otherSettings": MessageLookupByLibrary.simpleMessage(
      "Расширенные инструменты",
    ),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка расширенных функций",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Маршрутизация"),
    "overlayAddRoutingRules": MessageLookupByLibrary.simpleMessage(
      "Добавить правила маршрутизации",
    ),
    "overlayAutoConnect": MessageLookupByLibrary.simpleMessage(
      "Подключать при запуске",
    ),
    "overlayAutoConnectDesc": MessageLookupByLibrary.simpleMessage(
      "Входить в сеть сразу после запуска прокси или перезагрузки конфигурации",
    ),
    "overlayCommentEasytierDhcp": MessageLookupByLibrary.simpleMessage(
      "Автоназначение IPv4-адреса (или задайте ipv4 вручную)",
    ),
    "overlayCommentEasytierNetwork": MessageLookupByLibrary.simpleMessage(
      "Обязательно: общие с другими устройствами имя и секрет сети",
    ),
    "overlayCommentEasytierPeers": MessageLookupByLibrary.simpleMessage(
      "Входной узел, можно заменить на собственный сервер",
    ),
    "overlayCommentHostname": MessageLookupByLibrary.simpleMessage(
      "Имя устройства в сети",
    ),
    "overlayCommentTailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "Принимать маршруты подсетей от других устройств",
    ),
    "overlayCommentTailscaleAuthKey": MessageLookupByLibrary.simpleMessage(
      "Необязательно: оставьте пустым для входа в карточке состояния",
    ),
    "overlayCommentZerotierNetwork": MessageLookupByLibrary.simpleMessage(
      "Обязательно: скопируйте 16-символьный ID сети из консоли ZeroTier",
    ),
    "overlayConnect": MessageLookupByLibrary.simpleMessage("Подключить"),
    "overlayConnected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "overlayDevice": MessageLookupByLibrary.simpleMessage("Это устройство"),
    "overlayError": MessageLookupByLibrary.simpleMessage("Ошибка"),
    "overlayHelp": MessageLookupByLibrary.simpleMessage("Справка"),
    "overlayHelpEasytier1": MessageLookupByLibrary.simpleMessage(
      "Укажите одинаковые с другими устройствами network-name, network-secret и peers, сохраните и нажмите «Подключить»",
    ),
    "overlayHelpEasytier2": MessageLookupByLibrary.simpleMessage(
      "Веб-вход и одобрение не требуются — после подключения появятся IP и узлы сети",
    ),
    "overlayHelpEasytier3": MessageLookupByLibrary.simpleMessage(
      "Нажмите «Добавить правила маршрутизации», чтобы направить подсети на этот узел (только IPv4)",
    ),
    "overlayHelpTailscale1": MessageLookupByLibrary.simpleMessage(
      "Сохраните, затем нажмите «Подключить» в карточке состояния (auth-key можно оставить пустым)",
    ),
    "overlayHelpTailscale2": MessageLookupByLibrary.simpleMessage(
      "Нажмите «Войти» и авторизуйтесь в браузере; при необходимости одобрите устройство в панели управления",
    ),
    "overlayHelpTailscale3": MessageLookupByLibrary.simpleMessage(
      "После подключения нажмите «Добавить правила маршрутизации», чтобы направить подсети Tailnet на этот узел",
    ),
    "overlayHelpTitle": m84,
    "overlayHelpZerotier1": MessageLookupByLibrary.simpleMessage(
      "Укажите 16-символьный ID сети, сохраните и нажмите «Подключить» в карточке состояния",
    ),
    "overlayHelpZerotier2": MessageLookupByLibrary.simpleMessage(
      "Для приватной сети одобрите показанный ID устройства в консоли ZeroTier",
    ),
    "overlayHelpZerotier3": MessageLookupByLibrary.simpleMessage(
      "После одобрения и подключения нажмите «Добавить правила маршрутизации», чтобы направить подсети на этот узел",
    ),
    "overlayIdle": MessageLookupByLibrary.simpleMessage(
      "Не запущено, подключится при первом использовании",
    ),
    "overlayLogin": MessageLookupByLibrary.simpleMessage("Войти"),
    "overlayNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "Ожидает одобрения администратора",
    ),
    "overlayNeedsLogin": MessageLookupByLibrary.simpleMessage("Требуется вход"),
    "overlayOffline": MessageLookupByLibrary.simpleMessage("Не в сети"),
    "overlayOnline": MessageLookupByLibrary.simpleMessage("В сети"),
    "overlayPeers": MessageLookupByLibrary.simpleMessage("Узлы сети"),
    "overlayRelay": MessageLookupByLibrary.simpleMessage("Через ретранслятор"),
    "overlayRoutes": MessageLookupByLibrary.simpleMessage("Подсети"),
    "overlayRoutingTip": MessageLookupByLibrary.simpleMessage(
      "Чтобы обращаться к устройствам этой сети, добавьте правило, направляющее их адреса на этот узел",
    ),
    "overlayRulesExist": MessageLookupByLibrary.simpleMessage(
      "Правила маршрутизации уже добавлены",
    ),
    "overlayStarting": MessageLookupByLibrary.simpleMessage("Подключение"),
    "overlayStatus": MessageLookupByLibrary.simpleMessage("Состояние сети"),
    "overlayUnloaded": MessageLookupByLibrary.simpleMessage(
      "Не загружено, вступит в силу после сохранения и внедрения",
    ),
    "overlayUnsupported": MessageLookupByLibrary.simpleMessage(
      "Поддерживается только в версии Standard",
    ),
    "override": MessageLookupByLibrary.simpleMessage("Переопределение"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "Переопределение конфигурации прокси",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Переопределить назначение",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать результаты сниффинга для переопределения целевого адреса",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Переопределить DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек DNS в конфигурации",
    ),
    "overrideDnsInactive": MessageLookupByLibrary.simpleMessage(
      "При управляемом режиме или включённом скрипте переопределения используется собственный DNS, параметры переопределения ниже не применяются",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "Переопределить экспериментальное",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение экспериментальных настроек в конфигурации",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("Переопределить NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек NTP в конфигурации",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage(
      "Переопределить сниффер",
    ),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек сниффера в конфигурации",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage(
      "Переопределить конфигурацию",
    ),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage(
      "Переопределить туннель",
    ),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек туннеля в конфигурации",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Разрешение отклонено. Без доступа невозможно получить список приложений.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Эта функция требует доступа к списку установленных приложений. Предоставить разрешение?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("Палитра"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Сниффинг прямых IP"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Разбирать соединения по чистому IP",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Пароль"),
    "paste": MessageLookupByLibrary.simpleMessage("Вставить"),
    "phosphorIcons": MessageLookupByLibrary.simpleMessage("Иконки Phosphor"),
    "phosphorIconsDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать современные минималистичные иконки Phosphor",
    ),
    "pianoWave": MessageLookupByLibrary.simpleMessage("Фортепианная волна"),
    "pick": MessageLookupByLibrary.simpleMessage("Выбрать"),
    "pin": MessageLookupByLibrary.simpleMessage("Закрепить"),
    "pingTrace": MessageLookupByLibrary.simpleMessage("Ping и путь"),
    "pingTraceDesc": MessageLookupByLibrary.simpleMessage(
      "Прямая проверка задержки, потерь и маршрута",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Привяжите WebDAV",
    ),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала отключите системный прокси",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала отключите режим TUN",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Введите название скрипта",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "Введите пароль администратора",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("Загрузите файл"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Загрузите корректный QR-код",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Порт"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Введите разные порты",
    ),
    "portInUse": m85,
    "portTip": m86,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("Сыплющиеся часы"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage(
      "Точные песочные часы",
    ),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("Запуск"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Приоритет HTTP/3 для DoH",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("Нажмите клавиши"),
    "preview": MessageLookupByLibrary.simpleMessage("Предпросмотр"),
    "privacyDesc": MessageLookupByLibrary.simpleMessage(
      "Bettbox не собирает личные данные, все ваши данные хранятся на этом устройстве. Приложение может обращаться к следующим сторонним сервисам",
    ),
    "privacyNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Определяет местоположение и сведения о текущем IP через бесплатные общедоступные сторонние API (сервисы могут меняться, актуальны фактические запросы)\nКак отключить: меню на экране «Главная» → «Редактировать», затем удалите «IP сети»",
    ),
    "privacyTitle": MessageLookupByLibrary.simpleMessage("Конфиденциальность"),
    "privacyUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Используется официальный открытый репозиторий GitHub, проверка выполняется только после запуска сервиса. Принудительных обновлений нет",
    ),
    "privateIp": MessageLookupByLibrary.simpleMessage(
      "Частный / локальный IP-адрес",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Процесс"),
    "processPath": MessageLookupByLibrary.simpleMessage("Путь процесса"),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage(
      "Профиль и правила",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Введите корректный формат интервала",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("Введите интервал автообновления"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Конфигурация изменена. Отключить автообновление?",
    ),
    "profileImportFailed": m87,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите имя профиля",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "Ошибка чтения профиля",
    ),
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage(
      "Переключение конфигурации",
    ),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите корректный URL профиля",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите URL профиля",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Сортировка профилей"),
    "progress": MessageLookupByLibrary.simpleMessage("Процесс"),
    "project": MessageLookupByLibrary.simpleMessage("Проект"),
    "providers": MessageLookupByLibrary.simpleMessage("Провайдеры"),
    "providersCount": m88,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage(
      "Провинция / Город",
    ),
    "proxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("Настройки прокси"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Цепочка прокси"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Группа прокси"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("Группы"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("DNS для прокси"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешение доменов прокси",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("Порт прокси"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "Установить порт прослушивания Clash",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Провайдеры прокси"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Наборы прокси",
    ),
    "pulse": MessageLookupByLibrary.simpleMessage("Пульсация"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("Пульсирующая сетка"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("Бьющееся сердце"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR-код"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Сканировать QR-код подписки или узла",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage(
      "Отключить ECN QUIC",
    ),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "Отключить ECN для QUIC",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage(
      "Отключить GSO QUIC",
    ),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "Отключить GSO для QUIC",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage(
      "QUIC порты сниффера",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("Быстрый отклик"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "Закрывать соединения при смене сети или узла",
    ),
    "quickScore": MessageLookupByLibrary.simpleMessage("Быстрая оценка"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Радуга"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("Текущая скорость"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("К возврату"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage(
      "Записывать историю задержки",
    ),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "Результаты тестов хранятся локально до 7 дней для оценки здоровья. Отключение удаляет все записи",
    ),
    "recoveredProfiles": m89,
    "recoveredProfilesNoUrl": MessageLookupByLibrary.simpleMessage(
      "В резервной копии нет URL профилей. Для автообновления добавьте URL, отредактировав профили",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("Все данные"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "Расшифровано и восстановлено с текущим паролем",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("Только профили"),
    "recoverySkipInvalidProfiles": MessageLookupByLibrary.simpleMessage(
      "Следующие профили не прошли проверку. Подтвердите, чтобы пропустить их и восстановить остальное:",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "Режим восстановления",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "Сохранить локальные данные и объединить по ID",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "Очистить локальные данные и заменить из копии",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Совместимость",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Перезаписать",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage(
      "Восстановление успешно",
    ),
    "redirPort": MessageLookupByLibrary.simpleMessage("Порт перенаправления"),
    "redo": MessageLookupByLibrary.simpleMessage("Повторить"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage(
      "Обновить список приложений",
    ),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "Обновить список приложений?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("Регулярное выражение"),
    "regenerate": MessageLookupByLibrary.simpleMessage("Пересоздать"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage(
      "Неверный формат регулярного выражения",
    ),
    "regionExample": MessageLookupByLibrary.simpleMessage("Турция|Turkey|🇹🇷"),
    "regionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "«Турция 01» и «Turkey 02» попадут в Турцию",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("Региональные группы"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "Регионы без подходящих узлов не создаются; узлы без региона попадают в 其他节点 (прочие узлы)",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("Название региона"),
    "regionRule": MessageLookupByLibrary.simpleMessage(
      "Разделяйте слова знаком |, а не запятой. Можно использовать регулярные выражения. Регистр не важен",
    ),
    "regionTip": MessageLookupByLibrary.simpleMessage(
      "Узлы, в названии которых есть хотя бы одно из ключевых слов, попадут в этот регион",
    ),
    "registerWarp": MessageLookupByLibrary.simpleMessage("WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "Создать выходной узел Cloudflare WireGuard",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось зарегистрировать WARP",
    ),
    "registerWarpTip": m90,
    "regularNode": MessageLookupByLibrary.simpleMessage("Обычный узел"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Подключается напрямую и добавляется в выбранные группы прокси",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("Блокировать"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("Осталось"),
    "remote": MessageLookupByLibrary.simpleMessage("Удалённый сервер"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование на WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Удалённое назначение",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Восстановление с WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Удалить"),
    "rename": MessageLookupByLibrary.simpleMessage("Переименовать"),
    "replace": MessageLookupByLibrary.simpleMessage("Заменить"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Заменить все"),
    "request": MessageLookupByLibrary.simpleMessage("Запрос"),
    "reset": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage(
      "Сбросить кэш значков",
    ),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Сбросить локальный кэш значков? Это безопасно: приложение автоматически загрузит их заново по удалённым ссылкам.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("Сбросить настройки?"),
    "resources": MessageLookupByLibrary.simpleMessage("Внешние ресурсы"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр внешних ресурсов и наборов правил",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Следовать правилам"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS-запросы следуют правилам маршрутизации",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Перезапуск"),
    "restartApp": MessageLookupByLibrary.simpleMessage("Перезапустить"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "Перезапустить ядро вручную?",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("Перезапуск ядра"),
    "restartTip": MessageLookupByLibrary.simpleMessage(
      "Изменения вступят в силу после перезапуска TUN",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage(
      "Вернуть встроенную версию",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("Действие ПКМ"),
    "ring": MessageLookupByLibrary.simpleMessage("Кольцо"),
    "ripple": MessageLookupByLibrary.simpleMessage("Рябь"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("Вращающийся круг"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage(
      "Вращающаяся плоскость",
    ),
    "routeAddCount": m91,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("ИИ"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage(
      "Разработка",
    ),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("Финансы"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("Игры"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("Соцсети"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("Стриминг"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("Технологии"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "Имя не может содержать запятые и переносы строк",
    ),
    "routeRemoveCount": m92,
    "routeTarget": MessageLookupByLibrary.simpleMessage("Выход по умолчанию"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("Цепочка прокси"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage(
      "Проверенные правила",
    ),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("Разрешение DNS"),
    "routeTraceDnsBy": m93,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage(
      "Цель — IP, разрешение не требуется",
    ),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "При сопоставлении разрешение IP не понадобилось",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("Итоговый выход"),
    "routeTraceHostsHit": m94,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("Цель"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "Прямой режим: весь трафик напрямую",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "Глобальный режим: весь трафик через GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "Нет совпадений, используется DIRECT",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage(
      "Сопоставление правил",
    ),
    "routeTraceRulesSummary": m95,
    "routeTraceRulesTotal": m96,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage(
      "Пропущено: цель не найдена",
    ),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage(
      "Пропущено (PASS)",
    ),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage(
      "Пропущено: нет UDP",
    ),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "Прокси не запущен, трассировка недоступна",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage(
      "Запущено разрешение",
    ),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage(
      "Показаны только первые 3000",
    ),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "Этот выход не поддерживает UDP",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage(
      "Показать проверенные правила",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("По правилам"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("Правило добавлено"),
    "ruleCount": m97,
    "ruleCountIncluded": m98,
    "ruleHits": MessageLookupByLibrary.simpleMessage("Срабатывания правил"),
    "ruleLinesIgnored": m99,
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Провайдеры правил"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("Наборы правил"),
    "ruleScope": MessageLookupByLibrary.simpleMessage("Область"),
    "ruleSets": MessageLookupByLibrary.simpleMessage("Наборы правил"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("Порядок групп"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Цель правила"),
    "ruleTypeDesc": m100,
    "ruleTypeName": m101,
    "rulesCount": MessageLookupByLibrary.simpleMessage("Правила"),
    "runTime": MessageLookupByLibrary.simpleMessage("Время работы"),
    "runningMode": MessageLookupByLibrary.simpleMessage("Режим работы"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage(
      "Рантайм-конфигурация",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "saveImage": MessageLookupByLibrary.simpleMessage("Сохранить изображение"),
    "saveTip": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "scopeGlobal": MessageLookupByLibrary.simpleMessage("Все"),
    "scopeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "Для всех профилей независимо от «Включить переопределение». MATCH следует выходу по умолчанию текущей подписки",
    ),
    "scopeManaged": MessageLookupByLibrary.simpleMessage("Управл."),
    "scopeManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Для всех профилей в управляемом режиме",
    ),
    "scopeProfile": MessageLookupByLibrary.simpleMessage("Этот"),
    "scopeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Только для этого профиля, нужно «Включить переопределение»",
    ),
    "scoredCount": m102,
    "script": MessageLookupByLibrary.simpleMessage("Скрипт переопределения"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка скриптов переопределения на JavaScript",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage(
      "Другие настройки",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Поиск"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("Поиск значков"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage(
      "Поиск наборов правил",
    ),
    "searchServices": MessageLookupByLibrary.simpleMessage("Поиск сервисов"),
    "seconds": MessageLookupByLibrary.simpleMessage("секунд"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "Пароль скопирован в буфер обмена",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "Выберите версию резервной копии",
    ),
    "selectIcon": MessageLookupByLibrary.simpleMessage("Выбрать значок"),
    "selected": MessageLookupByLibrary.simpleMessage("Выбрано"),
    "selectedCountTitle": m103,
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage(
      "Отправлять HWID",
    ),
    "serviceReady": MessageLookupByLibrary.simpleMessage("Служба готова"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("Служба запущена"),
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "Не удалось выдать file capabilities, выполнен откат на setuid",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap не установлен, выполнен откат на setuid",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "share": MessageLookupByLibrary.simpleMessage("Поделиться"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("Общий адрес"),
    "show": MessageLookupByLibrary.simpleMessage("Показать"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage(
      "Показать скрытые группы",
    ),
    "showMenu": MessageLookupByLibrary.simpleMessage("Открыть меню"),
    "showPanel": MessageLookupByLibrary.simpleMessage("Показать окно"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage(
      "Тумблер запуска на главной",
    ),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Отдельная кнопка на главной",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("Стандарт"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("Всплывающая панель"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage(
      "Задержка появления",
    ),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage(
      "Быстрые настройки при наведении на боковую панель",
    ),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage(
      "Пункты панели",
    ),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "Показывать только вне страницы «Инструменты»",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Тихий запуск"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск в фоне без открытия окна",
    ),
    "singleNode": MessageLookupByLibrary.simpleMessage("Отдельные узлы"),
    "size": MessageLookupByLibrary.simpleMessage("Высота"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Пропустить проверку сертификата",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Пропустить домены"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Пропустить IP назначения",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage(
      "Пропустить локальную аутентификацию",
    ),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "Доступ без пароля для локального устройства",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Пропустить IP источника",
    ),
    "slow": MessageLookupByLibrary.simpleMessage("Медленно"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("Умная остановка"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "Останавливать прокси при подключении к заданной сети",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Служба умной остановки работает",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("Умная задержка"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск после успешного подключения к сети",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("Учёт по сети"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Если включено, записи разделяются по типу текущей сети для более точного переключения Smart",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage(
      "Чувствительность переключения",
    ),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("Активный"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "Быстрее переключаться на более производительные узлы",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage(
      "Сбалансированный",
    ),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "Баланс между стабильностью и скоростью",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("Ленивый"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "Держаться текущего узла и переключаться только при явном ухудшении",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("Smart-управление"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "Если включено, переключением url-test в ядре управляет Smart по оценке здоровья",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("Хост сниффинга"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Сниффер"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage(
      "Один адрес на строку",
    ),
    "snifferDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка сниффинга доменов",
    ),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage(
      "Один домен на строку",
    ),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("Порты"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "Например: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("Статус сниффера"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Включить службу сниффинга",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Порт Socks"),
    "sort": MessageLookupByLibrary.simpleMessage("Сортировка"),
    "source": MessageLookupByLibrary.simpleMessage("Источник"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP источника"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Специальный прокси"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Специальные правила"),
    "speedTest": MessageLookupByLibrary.simpleMessage("Тест скорости"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("Повторить"),
    "speedTestAverage": MessageLookupByLibrary.simpleMessage("Сред."),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage(
      "Сменить выход",
    ),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "Очистить всю историю тестов?",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("Подключение"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "speedTestConnectionsDesc": m104,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage(
      "Не запущен · Прямой тест",
    ),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "Серверы для теста скорости предоставлены публичными сторонними сервисами. Особая благодарность Apple, Cloudflare и Speedtest by Ookla.",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("Трафик"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("Длительность"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "Тест скорости недоступен",
    ),
    "speedTestErrorBlockedDesc": m105,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Проверьте доступность выхода и повторите.",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "Заблокировано правилами",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "Текущие правила направляют домен теста в REJECT. Выберите другой выход и повторите.",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Время ожидания истекло",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удаётся подключиться к сервису",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("Выходной узел"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("По правилам"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("История тестов"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "История пуста",
    ),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "Хранится 14 дней",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("Джиттер"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage(
      "Задержка под нагрузкой",
    ),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("Вручную"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "Используются мобильные данные. Один тест может потратить сотни МБ. Продолжить?",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("Несколько"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("Выход"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("Потери"),
    "speedTestPeak": MessageLookupByLibrary.simpleMessage("Пик"),
    "speedTestPickNode": MessageLookupByLibrary.simpleMessage("Выбор узла"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage(
      "Определение выхода…",
    ),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("Протокол"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 работает поверх QUIC (UDP); если он недоступен — откат на HTTP/2, а если недоступен и HTTP/2 — на HTTP/1.1",
    ),
    "speedTestProtocolFallback": m106,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("Качество сети"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("Готово"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage(
      "Скорость в реальном времени",
    ),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage(
      "Отзывчивость",
    ),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("Правило"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("Сервер теста"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматически выбирать сервер Speedtest",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки теста",
    ),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("Одно"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("Начать тест"),
    "speedTestStreams": m107,
    "speedTestSwitchProvider": m108,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "Разрешать через системный DNS",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Если включено, выбранный сервер теста всегда разрешается через системный DNS — полезно для особых тестов прямого подключения",
    ),
    "spikeRate": MessageLookupByLibrary.simpleMessage("Высокая"),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("Вращающийся диск"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("Вращающиеся линии"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("Квадратный круг"),
    "stability": MessageLookupByLibrary.simpleMessage("Здоровье"),
    "stabilityAvailabilityNote": m109,
    "stabilityGrade": m110,
    "stabilityNoRankHint": MessageLookupByLibrary.simpleMessage(
      "Проверяйте дальше",
    ),
    "stabilityPendingHint": m111,
    "stabilityRank": m112,
    "stabilityScore": MessageLookupByLibrary.simpleMessage("Оценка"),
    "stabilityVariationNote": m113,
    "stackMode": MessageLookupByLibrary.simpleMessage("Режим стека"),
    "standard": MessageLookupByLibrary.simpleMessage("Стандарт"),
    "start": MessageLookupByLibrary.simpleMessage("Запуск"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage(
      "Текст при выключении",
    ),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage(
      "Текст при включении",
    ),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("С контуром"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage(
      "Персонализация",
    ),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("Стиль"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("Тональный"),
    "startTest": MessageLookupByLibrary.simpleMessage("Тест задержки"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Запуск VPN"),
    "startup": MessageLookupByLibrary.simpleMessage("Запуск"),
    "status": MessageLookupByLibrary.simpleMessage("Статус"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать системный DNS при выключении",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Остановка"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Остановка VPN"),
    "storeFix": MessageLookupByLibrary.simpleMessage("Исправление Google Play"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Исправляет проблемы загрузки Google Play",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage(
      "Строгая маршрутизация",
    ),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать строгий режим маршрутизации TUN",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Стиль"),
    "subRule": MessageLookupByLibrary.simpleMessage("Подправило"),
    "subdomains": MessageLookupByLibrary.simpleMessage("Поддомены"),
    "submit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "success": MessageLookupByLibrary.simpleMessage("Успех"),
    "supportedFormats": MessageLookupByLibrary.simpleMessage("Форматы"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("Переключатель"),
    "sync": MessageLookupByLibrary.simpleMessage("Синхронизировать"),
    "syncAll": MessageLookupByLibrary.simpleMessage("Синхронизировать всё"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "Синхронизировать анимацию с другими страницами",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("Ошибка синхронизации"),
    "system": MessageLookupByLibrary.simpleMessage("Система"),
    "systemApp": MessageLookupByLibrary.simpleMessage("Системные приложения"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("Системный шрифт"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Настроить системный прокси",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Вкладки"),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage(
      "Подключиться к tailnet; вход — в карточке статуса после сохранения",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage(
      "Параллельные TCP-соединения",
    ),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить параллельные TCP-соединения",
    ),
    "testFailed": MessageLookupByLibrary.simpleMessage("Сбой"),
    "testInterval": MessageLookupByLibrary.simpleMessage("Интервал проверки"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Как часто автогруппы проверяют задержку узлов",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("Допуск задержки"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка допуска переключения автогрупп",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("URL теста"),
    "testing": MessageLookupByLibrary.simpleMessage("Проверка"),
    "textScale": MessageLookupByLibrary.simpleMessage("Масштаб текста"),
    "theme": MessageLookupByLibrary.simpleMessage("Тема"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Цвет темы"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка темы и цветов",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Режим темы"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("Месяц"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("Неделя"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("Прыгающие точки"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3 колонки"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("Три точки"),
    "tight": MessageLookupByLibrary.simpleMessage("Минимальная"),
    "time": MessageLookupByLibrary.simpleMessage("Время"),
    "tip": MessageLookupByLibrary.simpleMessage("Подсказка"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage(
      "Слишком длинный, максимум 20 символов",
    ),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage(
      "TLS порты сниффера",
    ),
    "today": MessageLookupByLibrary.simpleMessage("Сегодня"),
    "toggle": MessageLookupByLibrary.simpleMessage("Переключить"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Тональный акцент"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("Максимум 5 правил"),
    "toolConnectivityDesc": MessageLookupByLibrary.simpleMessage(
      "Доступность сервисов и пакетная проверка узлов",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage(
      "Очистить историю",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "Скорость загрузки, отдачи и задержка",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage(
      "Диагностика и отладка сети, утилиты",
    ),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "Нажмите на карточку, чтобы изменить размер; удерживайте и перетащите, чтобы переместить",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "Нажмите на карточку, чтобы изменить размер; перетащите, чтобы переместить",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage(
      "Выберите карточку и нажмите OK, чтобы изменить размер",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Общий трафик"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Порт Tproxy"),
    "traceroute": MessageLookupByLibrary.simpleMessage("Трассировка"),
    "tracerouteContinuous": MessageLookupByLibrary.simpleMessage("Непрерывно"),
    "tracerouteDone": MessageLookupByLibrary.simpleMessage(
      "Трассировка завершена",
    ),
    "tracerouteHops": MessageLookupByLibrary.simpleMessage("Хопы"),
    "tracerouteNoReply": MessageLookupByLibrary.simpleMessage("Нет ответа"),
    "tracerouteNotReached": MessageLookupByLibrary.simpleMessage(
      "Цель не достигнута",
    ),
    "traceroutePrivate": MessageLookupByLibrary.simpleMessage("Частный адрес"),
    "tracerouteQuick": MessageLookupByLibrary.simpleMessage("Быстро"),
    "tracerouteReached": m114,
    "tracerouteReady": MessageLookupByLibrary.simpleMessage(
      "Введите цель, чтобы начать трассировку",
    ),
    "tracerouteResult": MessageLookupByLibrary.simpleMessage(
      "Результат трассировки",
    ),
    "tracerouteRound": m115,
    "tracerouteRounds": MessageLookupByLibrary.simpleMessage("Раундов"),
    "tracerouteRunning": MessageLookupByLibrary.simpleMessage(
      "Идёт трассировка",
    ),
    "tracerouteShort": MessageLookupByLibrary.simpleMessage("Маршрут"),
    "tracerouteStandard": MessageLookupByLibrary.simpleMessage("Стандарт"),
    "tracerouteStart": MessageLookupByLibrary.simpleMessage(
      "Начать трассировку",
    ),
    "tracerouteTip": MessageLookupByLibrary.simpleMessage(
      "Трассировка идёт мимо прокси: ICMP отправляется напрямую с сетевого интерфейса устройства и показывает реальный путь локальной сети. Хоп без ответа обычно означает, что маршрутизатор не отвечает на запросы, а не потерю пакетов",
    ),
    "trafficDailyAvg": MessageLookupByLibrary.simpleMessage("В день"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("Рейтинг"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "Очистить всю статистику трафика?",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Куда именно уходит трафик по дням, неделям и месяцам",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage(
      "Записывать детали",
    ),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "Записывать домены, процессы, узлы и правила. Если выключено, сохраняются только итоги",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. После включения данные записываются только на этом устройстве",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage(
      "Статистика трафика",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage(
      "Хранение данных",
    ),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage(
      "Значки сайтов",
    ),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "Сначала загружать значки с сайтов, а если чёткого значка нет — через сервис значков Google, и хранить локально",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("Динамика"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Трафик"),
    "trafficViewDay": MessageLookupByLibrary.simpleMessage("Открыть день"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Действие при нажатии на значок",
    ),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("Улучшение трея"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "Управление группами прокси в трее",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage(
      "Инвертировать значок трея",
    ),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "Инвертировать цвет текущего значка в трее",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "Обновите вручную",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("Режим TUN"),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать TUN для перехвата трафика устройства",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "Для включения режима TUN требуются права администратора или ROOT.",
    ),
    "tunForwardingConflict": m116,
    "tunStartFailed": m117,
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес виртуального сетевого адаптера TUN",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("Туннель"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес прослушивания",
    ),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "Например: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать туннель перенаправления трафика",
    ),
    "tunnelList": MessageLookupByLibrary.simpleMessage(
      "Список перенаправлений",
    ),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("Сетевой протокол"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage(
      "Например: tcp, udp",
    ),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("Имя прокси"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage(
      "Например: proxy (опционально)",
    ),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("Целевой адрес"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "Например: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage(
      "Сканирование / Импорт по LAN",
    ),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "Сканируйте QR или отправьте профиль на ТВ через LAN",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "Или введите адрес в браузере телефона:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "Доступная локальная сеть не найдена, проверьте Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "Убедитесь, что телефон и TV подключены к одной сети Wi-Fi",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "Отсканируйте QR-код через камеру или браузер",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "На веб-странице вставьте URL подписки или загрузите профиль и отправьте",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "Профиль получен, выполняется импорт...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "Ожидание отправки профиля с телефона...",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2 колонки"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Невозможно обновить текущий профиль",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("Не авторизован"),
    "undo": MessageLookupByLibrary.simpleMessage("Отменить"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage(
      "Унифицированная задержка",
    ),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Убрать задержку рукопожатия и разбора",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Неизвестно"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("Открепить"),
    "unlocked": MessageLookupByLibrary.simpleMessage("Завершено"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Без имени"),
    "unpin": MessageLookupByLibrary.simpleMessage("Открепить"),
    "update": MessageLookupByLibrary.simpleMessage("Обновить"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить обновление",
    ),
    "updateDownloaded": MessageLookupByLibrary.simpleMessage(
      "Обновление загружено",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "Обновление загружается",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось установить обновление",
    ),
    "updateReadyAppTip": m118,
    "updateTime": MessageLookupByLibrary.simpleMessage("Время обновления"),
    "updateTip": MessageLookupByLibrary.simpleMessage("Обновление"),
    "upload": MessageLookupByLibrary.simpleMessage("Отправка"),
    "uriShareUnsupported": MessageLookupByLibrary.simpleMessage(
      "Этим узлом нельзя поделиться в виде URI",
    ),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("Получить профиль по URL"),
    "urlTip": m119,
    "usageStyle": MessageLookupByLibrary.simpleMessage("Стиль трафика"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("Полосы"),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage(
      "Концентрические кольца",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("Кольца"),
    "usageStyleSingle": MessageLookupByLibrary.simpleMessage("В строку"),
    "useCustomUa": MessageLookupByLibrary.simpleMessage(
      "Использовать указанный UA",
    ),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "Скрипт для профилей",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Использовать hosts"),
    "useHttpsLink": MessageLookupByLibrary.simpleMessage(
      "Использовать ссылки HTTPS",
    ),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Использовать системные hosts",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage(
      "Аутентификация пользователей",
    ),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "Пользователи аутентификации не настроены, подключение по LAN не требует учетных данных",
    ),
    "username": MessageLookupByLibrary.simpleMessage("Имя пользователя"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "Имя пользователя не может содержать двоеточие",
    ),
    "value": MessageLookupByLibrary.simpleMessage("Значение"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Яркий"),
    "view": MessageLookupByLibrary.simpleMessage("Просмотр"),
    "viewChangelog": MessageLookupByLibrary.simpleMessage("Список изменений"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage(
      "Посмотреть подробные данные IP",
    ),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("Настройки VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация через VpnService",
    ),
    "vpnRouteTip": MessageLookupByLibrary.simpleMessage(
      "Внимание: на Android диапазоны IP из этого списка идут через VPN Service, остальные автоматически идут в обход",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить VPN, попробуйте позже",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Добавить HTTP-прокси к VPN",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "Перезапустите VPN для применения изменений",
    ),
    "wakelock": MessageLookupByLibrary.simpleMessage("Блокировка сна"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "Эта функция не требует специальных разрешений, так как использует только блокировку пробуждения экрана, а не CPU. Приложение остаётся активным в фоне, экран не гаснет автоматически, что полезно в некоторых сценариях.",
    ),
    "wallpaper": MessageLookupByLibrary.simpleMessage("Свой фон"),
    "wallpaperAdjust": MessageLookupByLibrary.simpleMessage(
      "Настройка изображения",
    ),
    "wallpaperBlur": MessageLookupByLibrary.simpleMessage("Размытие"),
    "wallpaperCards": MessageLookupByLibrary.simpleMessage("Карточки"),
    "wallpaperClear": MessageLookupByLibrary.simpleMessage("Чёткий"),
    "wallpaperDecodeFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать изображение",
    ),
    "wallpaperDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка фона и обоев приложения",
    ),
    "wallpaperEditor": MessageLookupByLibrary.simpleMessage("Редактор"),
    "wallpaperEffect": MessageLookupByLibrary.simpleMessage("Эффект"),
    "wallpaperEmpty": MessageLookupByLibrary.simpleMessage("Обои не заданы"),
    "wallpaperFade": MessageLookupByLibrary.simpleMessage("Затенение обоев"),
    "wallpaperFadeOut": MessageLookupByLibrary.simpleMessage("Затухание"),
    "wallpaperFocus": MessageLookupByLibrary.simpleMessage("Кадрирование"),
    "wallpaperFocusDesc": MessageLookupByLibrary.simpleMessage(
      "Перетащите рамку, чтобы выбрать кадр",
    ),
    "wallpaperFollow": MessageLookupByLibrary.simpleMessage("Как у карточек"),
    "wallpaperGallery": MessageLookupByLibrary.simpleMessage("Галерея"),
    "wallpaperImages": MessageLookupByLibrary.simpleMessage("Изображения"),
    "wallpaperLegible": MessageLookupByLibrary.simpleMessage(
      "Адаптивная подложка",
    ),
    "wallpaperLegibleDesc": MessageLookupByLibrary.simpleMessage(
      "Подстраивает подложку под цвета обоев",
    ),
    "wallpaperMuted": MessageLookupByLibrary.simpleMessage("Мягкий"),
    "wallpaperNavBar": MessageLookupByLibrary.simpleMessage(
      "Нижняя панель навигации",
    ),
    "wallpaperOpacity": MessageLookupByLibrary.simpleMessage("Непрозрачность"),
    "wallpaperOriginal": MessageLookupByLibrary.simpleMessage("Оригинал"),
    "wallpaperPages": MessageLookupByLibrary.simpleMessage(
      "Область применения",
    ),
    "wallpaperPick": MessageLookupByLibrary.simpleMessage(
      "Выбрать изображение",
    ),
    "wallpaperProfilePages": MessageLookupByLibrary.simpleMessage(
      "Подстраницы профилей",
    ),
    "wallpaperProxyPages": MessageLookupByLibrary.simpleMessage(
      "Подстраницы прокси",
    ),
    "wallpaperRemove": MessageLookupByLibrary.simpleMessage("Удалить обои"),
    "wallpaperSeparate": MessageLookupByLibrary.simpleMessage(
      "Настройки для каждого изображения",
    ),
    "wallpaperSeparateDesc": MessageLookupByLibrary.simpleMessage(
      "Запоминать настройки и эффект для каждых обоев",
    ),
    "wallpaperSettingPages": MessageLookupByLibrary.simpleMessage(
      "Настройки приложения",
    ),
    "wallpaperShownPages": MessageLookupByLibrary.simpleMessage(
      "Где показывать",
    ),
    "wallpaperSidebar": MessageLookupByLibrary.simpleMessage("Боковая панель"),
    "wallpaperSidebarCard": MessageLookupByLibrary.simpleMessage(
      "Парящая карточка",
    ),
    "wallpaperSidebarFade": MessageLookupByLibrary.simpleMessage(
      "Мягкая дымка",
    ),
    "wallpaperSidebarStyle": MessageLookupByLibrary.simpleMessage(
      "Стиль боковой панели",
    ),
    "wallpaperSidebarTitleBar": MessageLookupByLibrary.simpleMessage(
      "Боковая панель и заголовок окна",
    ),
    "wallpaperTitleFade": MessageLookupByLibrary.simpleMessage(
      "Затенение сверху",
    ),
    "wallpaperTooLarge": MessageLookupByLibrary.simpleMessage(
      "Изображение слишком большое: выберите файл до 50 Мпикс или JPEG",
    ),
    "wallpaperToolPages": MessageLookupByLibrary.simpleMessage(
      "Подстраницы инструментов",
    ),
    "wallpaperTop": MessageLookupByLibrary.simpleMessage("Только верх"),
    "wallpaperVeil": MessageLookupByLibrary.simpleMessage("Затенение страниц"),
    "wallpaperVeilDesc": MessageLookupByLibrary.simpleMessage(
      "Улучшает читаемость страниц с текстом",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("Блуждающие кубы"),
    "wave": MessageLookupByLibrary.simpleMessage("Волна"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("Волновой спиннер"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "Настройки WebDAV",
    ),
    "webDAVTip": m120,
    "whitelist": MessageLookupByLibrary.simpleMessage("Белый список"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage(
      "Режим белого списка",
    ),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("Записать в систему"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Требуются права администратора",
    ),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "Файловая система не поддерживает file capabilities (xattr), выполнен откат на setuid",
    ),
    "years": m121,
    "zerotierDesc": MessageLookupByLibrary.simpleMessage(
      "Подключиться к сети ZeroTier по ID сети",
    ),
  };
}
