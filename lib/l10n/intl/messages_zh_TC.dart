// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_TC locale. All the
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
  String get localeName => 'zh_TC';

  static String m0(count, skipped) => "將新增 ${count} 條，略過 ${skipped} 條已存在的";

  static String m1(count) => "將新增 ${count} 條";

  static String m2(log) => "分析Bettbox(Mihomo)日誌:${log}";

  static String m3(error) => "自動備份失敗：${error}";

  static String m4(minutes) => "更新間隔不能少於 ${minutes} 分鐘";

  static String m5(count) => "${count} 個失敗";

  static String m6(message) => "上次生成失敗：${message}";

  static String m7(count) => "最多合併 ${count} 個訂閱";

  static String m8(count) => "${count} 個節點";

  static String m9(proxies, duplicates, time) =>
      "${proxies} 個節點 · 去重 ${duplicates} 個 · ${time}";

  static String m10(count) => "合併 ${count} 個配置";

  static String m11(value) => "均值 ${value}";

  static String m12(count) => "${Intl.plural(count, other: '天')}";

  static String m13(mode) =>
      "${Intl.select(mode, {'bars': '細柱', 'other': '散點'})}";

  static String m14(count, start, end) => "最近 ${count} 次 · ${start} – ${end}";

  static String m15(size, count) => "本機佔用 ${size} · 目前設定檔 ${count} 筆";

  static String m16(count) => "確定刪除選取的 ${count} 條嗎？";

  static String m17(count) => "將同時刪除其中的 ${count} 個節點";

  static String m18(label) => "該配置已合併到「${label}」，刪除後會從合併訂閱中移除。";

  static String m19(label) => "確定刪除選取的 ${label} 嗎？";

  static String m20(count) => "同時刪除關聯的 ${count} 條分流規則";

  static String m21(label) => "確定刪除目前的 ${label} 嗎？";

  static String m22(range) => "虛擬位址段 ${range}";

  static String m23(domains) => "${domains} 直接使用";

  static String m24(code) => "結果不屬於 ${code} 時採用";

  static String m25(cidr) => "結果屬於 ${cidr} 時採用";

  static String m26(count) => "黑名單 ${count} 條";

  static String m27(count) => "規則 ${count} 條";

  static String m28(count) => "白名單 ${count} 條";

  static String m29(ips) => "連線直接使用 Hosts 位址 ${ips}";

  static String m30(domain) => "對應到 ${domain}";

  static String m31(count) => "等 ${count} 條";

  static String m32(match) => "命中 ${match}";

  static String m33(reason) => "Fake-IP · ${reason}：將返回真實 IP";

  static String m34(reason, range) => "Fake-IP · ${reason}：將返回 ${range} 段虛擬位址";

  static String m35(ips) => "命中 Hosts：將返回 ${ips}";

  static String m36(outbound) => "最終走「${outbound}」出口，由節點解析網域";

  static String m37(outbound) => "最終走「${outbound}」出口，節點直接連線 Hosts 位址";

  static String m38(index) => "第 ${index} 條";

  static String m39(label) => "${label}不能為空";

  static String m40(label) => "${label}目前已存在";

  static String m41(name) => "前置 ${name} 不存在，已直連";

  static String m42(name) => "關於 ${name}";

  static String m43(count) => "${Intl.plural(count, other: '${count} 次')}";

  static String m44(count) => "${Intl.plural(count, other: '小時')}";

  static String m45(count) => "${count} 個圖示";

  static String m46(inbound, user) => "${inbound}（使用者 ${user}）";

  static String m47(value) => "不是有效的 IP 或網段：${value}";

  static String m48(score) =>
      "Scamalytics 能直接觀測到該 IP 的網頁流量，欺詐值 ${score} 代表其中疑似欺詐流量所佔的比例。";

  static String m49(score, isp) =>
      "Scamalytics 無法直接觀測該 IP 的網頁流量，欺詐值 ${score} 是依據 ${isp} 旗下 IP 的整體風險估算的。";

  static String m50(code) => "伺服器拒絕了本次測試（錯誤碼 ${code}）";

  static String m51(lost, total) => "${lost}/${total} 個封包";

  static String m52(name) => "已掃碼：${name}";

  static String m53(value) => "${value} 秒";

  static String m54(port) => "正在監聽連接埠 ${port}";

  static String m55(count) => "${count} 條串流";

  static String m56(count) => "${count}";

  static String m57(count) => "${count} 位元組";

  static String m58(address) => "來自 ${address}";

  static String m59(count) => "僅顯示最近 ${count} 筆，複製結果可查看全部";

  static String m60(min, avg, max, jitter) =>
      "往返時間：最短 ${min} / 平均 ${avg} / 最長 ${max} / 抖動 ${jitter} ms";

  static String m61(target) => "${target} 的 Ping 統計";

  static String m62(sent, received, lost, loss) =>
      "已傳送 ${sent}，已接收 ${received}，遺失 ${lost}（${loss}% 遺失）";

  static String m63(level) => "${level}模式適合網路偵錯，日常使用建議關閉";

  static String m64(enabled, total) => "已開啟 ${enabled} / ${total} 項";

  static String m65(done, total, unlocked) =>
      "已檢測 ${done}/${total} · 可用 ${unlocked}";

  static String m66(value) => "中位 ${value}ms";

  static String m67(size) => "已釋放 ${size}";

  static String m68(index) => "合併訂閱${index}";

  static String m69(count) => "${Intl.plural(count, other: '分鐘')}";

  static String m70(count) => "${Intl.plural(count, other: '月')}";

  static String m71(count) => "${count} 條";

  static String m72(ip) => "經 ${ip} 比對";

  static String m73(count) => "${count} 則新日誌";

  static String m74(count) => "已略過 ${count} 個無效節點";

  static String m75(scheme) => "暫不支援 ${scheme}:// 連結";

  static String m76(name) => "目前核心不支援 ${name}";

  static String m77(prefix) => "節點前綴：${prefix}";

  static String m78(count, label) => "已新增 ${count} 個節點到「${label}」";

  static String m79(label) => "暫無 ${label}";

  static String m80(min, max) => "請輸入 ${min}–${max} 之間的整數";

  static String m81(label) => "${label}必須為數字";

  static String m82(label) => "只看 ${label}";

  static String m83(name) => "打開 ${name}";

  static String m84(name) => "${name} 使用說明";

  static String m85(port) => "連接埠 ${port} 已被佔用，請更換連接埠或關閉佔用它的應用程式";

  static String m86(label) => "${label} 必須在 1024 到 49151 之間，0 為關閉";

  static String m87(statusCode) =>
      "配置導入失敗，請檢查網路狀況或嘗試重置訂閱連結( HTTP錯誤代碼: ${statusCode} )";

  static String m88(count) => "${count} 個提供者";

  static String m89(count) => "已還原 ${count} 個設定檔";

  static String m90(terms) => "將向 Cloudflare 註冊一個新的 WARP 裝置，繼續即表示你同意${terms}。";

  static String m91(count) => "新增 ${count} 項";

  static String m92(count) => "移除 ${count} 項";

  static String m93(index, time) => "第 ${index} 條規則觸發解析 · ${time} ms";

  static String m94(ips) => "命中 Hosts：${ips}";

  static String m95(total, index) => "共 ${total} 條規則，命中第 ${index} 條";

  static String m96(total) => "共 ${total} 條規則";

  static String m97(count) => "${count} 條規則";

  static String m98(count, group) => "${count} 條規則，已包含在 ${group} 策略組";

  static String m99(count) => "忽略 ${count} 行：類型不支援或規則集不存在";

  static String m100(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': '比對該網域及其所有子網域，如 google.com 也比對 www.google.com', 'DOMAIN': '僅比對完全相同的網域，如 google.com 不比對 www.google.com', 'DOMAIN_KEYWORD': '網域中包含該關鍵字即比對，如 google', 'DOMAIN_WILDCARD': '用萬用字元比對網域，* 比對任意字元，? 比對單一字元，如 *.google.com', 'DOMAIN_REGEX': '用正規表示式比對網域', 'GEOSITE': '比對 GeoSite 資料庫中的網域分類，如 google、cn', 'IP_CIDR': '比對目標 IP 所在網段，如 192.168.1.0/24；單一 IP 用 /32，IPv6 用 /128', 'IP_SUFFIX': '比對末尾若干位元相同的 IP，如 8.8.8.8/24 比較末尾 24 位元', 'IP_ASN': '比對目標 IP 所屬的自治系統編號，如 13335', 'GEOIP': '比對目標 IP 所屬的國家或地區代碼，如 CN', 'SRC_IP_CIDR': '比對連線來源 IP 所在網段，如 192.168.1.0/24', 'SRC_IP_SUFFIX': '比對末尾若干位元相同的來源 IP', 'SRC_IP_ASN': '比對來源 IP 所屬的自治系統編號', 'SRC_GEOIP': '比對來源 IP 所屬的國家或地區代碼', 'PROCESS_NAME': '依處理程序名稱比對，Android 上為應用程式套件名稱', 'PROCESS_NAME_WILDCARD': '用萬用字元比對處理程序名稱，* 比對任意字元，? 比對單一字元', 'PROCESS_NAME_REGEX': '用正規表示式比對處理程序名稱', 'PROCESS_PATH': '依處理程序執行檔的完整路徑比對', 'PROCESS_PATH_WILDCARD': '用萬用字元比對處理程序路徑，* 比對任意字元，? 比對單一字元', 'PROCESS_PATH_REGEX': '用正規表示式比對處理程序路徑', 'UID': '依處理程序的 Linux 使用者 ID 比對，可填範圍，如 1000-1999', 'DST_PORT': '比對目標連接埠，多個用 / 分隔，範圍用 -，如 80/443/8000-9000', 'SRC_PORT': '比對來源連接埠，多個用 / 分隔，範圍用 -', 'NETWORK': '比對傳輸協定，填 tcp 或 udp', 'IN_PORT': '比對本機入站監聽連接埠', 'IN_TYPE': '比對入站類型，如 HTTP、SOCKS5、TUN，多個用 / 分隔', 'IN_NAME': '比對入站監聽器名稱，多個用 / 分隔', 'IN_USER': '比對入站驗證使用的使用者名稱，多個用 / 分隔', 'DSCP': '比對 IP 封包標頭中的 DSCP 標記，範圍 0 到 63', 'RULE_SET': '比對規則提供者中的內容', 'AND': '所有子規則都符合時比對，如 ((DOMAIN,baidu.com),(NETWORK,UDP))', 'OR': '任一子規則符合時比對，如 ((NETWORK,UDP),(DST-PORT,443))', 'NOT': '子規則不符合時比對，如 ((DOMAIN,baidu.com))', 'SUB_RULE': '條件符合時轉入所選子規則繼續比對，如 (NETWORK,TCP)', 'MATCH': '比對所有流量，其後的規則將不再生效', 'other': '${type}'})}";

  static String m101(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': '網域後綴', 'DOMAIN': '完整網域', 'DOMAIN_KEYWORD': '網域關鍵字', 'DOMAIN_WILDCARD': '網域萬用字元', 'DOMAIN_REGEX': '網域正規表示式', 'GEOSITE': 'GeoSite', 'IP_CIDR': 'IP 網段', 'IP_SUFFIX': 'IP 後綴', 'IP_ASN': 'IP ASN', 'GEOIP': 'GeoIP', 'SRC_IP_CIDR': '來源 IP 網段', 'SRC_IP_SUFFIX': '來源 IP 後綴', 'SRC_IP_ASN': '來源 IP ASN', 'SRC_GEOIP': '來源 GeoIP', 'PROCESS_NAME': '處理程序名稱', 'PROCESS_NAME_WILDCARD': '處理程序名稱萬用字元', 'PROCESS_NAME_REGEX': '處理程序名稱正規表示式', 'PROCESS_PATH': '處理程序路徑', 'PROCESS_PATH_WILDCARD': '處理程序路徑萬用字元', 'PROCESS_PATH_REGEX': '處理程序路徑正規表示式', 'UID': '使用者 ID', 'DST_PORT': '目標連接埠', 'SRC_PORT': '來源連接埠', 'NETWORK': '網路類型', 'IN_PORT': '入站連接埠', 'IN_TYPE': '入站類型', 'IN_NAME': '入站名稱', 'IN_USER': '入站使用者', 'DSCP': 'DSCP', 'RULE_SET': '規則集', 'AND': '邏輯與', 'OR': '邏輯或', 'NOT': '邏輯非', 'SUB_RULE': '子規則', 'MATCH': '全部比對', 'other': '${type}'})}";

  static String m102(count, total) => "已評分 ${count} / ${total}";

  static String m103(count) => "已選擇 ${count} 項";

  static String m104(count) => "多執行緒會並行 ${count} 條連線以跑滿頻寬";

  static String m105(provider) => "出站節點可能封鎖了 ${provider} 測速，可切換測速源或更換出站";

  static String m106(protocol, fallback) => "${protocol} 不可用，已回退到 ${fallback}";

  static String m107(count) => "${count} 條連線";

  static String m108(provider) => "切換到 ${provider}";

  static String m109(kind) =>
      "${Intl.select(kind, {'high': '可用率高', 'low': '偶發失敗', 'other': '頻繁失敗'})}";

  static String m110(grade) =>
      "${Intl.select(grade, {'excellent': '優秀', 'good': '良好', 'fair': '一般', 'poor': '較差', 'other': '樣本不足'})}";

  static String m111(count) =>
      "${Intl.plural(count, other: '再測 ${count} 次後評分')}";

  static String m112(rank, total) => "組內排名 ${rank} / ${total}";

  static String m113(kind) =>
      "${Intl.select(kind, {'steady': '波動小', 'jittery': '波動偏大', 'other': '高延遲偏多'})}";

  static String m114(hops) => "${hops} 跳到達目標";

  static String m115(round, count) => "第 ${round} / ${count} 輪";

  static String m116(name) =>
      "網卡「${name}」已開啟 IPv4 轉發（通常為開啟 Windows 行動熱點），TUN 模式下 IPv4 連線預期失敗。請先關閉行動熱點，如無法生效，請在管理員 PowerShell 中執行：";

  static String m117(reason) => "虛擬網卡啟動失敗：${reason}";

  static String m118(appName) =>
      "新版本安裝包已下載就緒，為保障服務正常，升級前將會主動關閉正在執行中的 ${appName}，點擊確認後開始安裝";

  static String m119(label) => "${label}必須為 URL";

  static String m120(name) =>
      "填寫網路硬碟提供的 WebDAV 資訊，備份會存到其中的 ${name} 資料夾，建議開啟 AES 加密備份";

  static String m121(count) => "${Intl.plural(count, other: '年')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("關於"),
    "accessControl": MessageLookupByLibrary.simpleMessage("分應用代理"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "只允許選取的應用進入 VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("設定應用存取黑白名單"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選取的應用將被排除在 VPN 之外",
    ),
    "account": MessageLookupByLibrary.simpleMessage("帳號"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "actionStyle": MessageLookupByLibrary.simpleMessage("按鈕樣式"),
    "actionStyleCapsule": MessageLookupByLibrary.simpleMessage("膠囊"),
    "actionStyleCircle": MessageLookupByLibrary.simpleMessage("圓形"),
    "actionStyleGroup": MessageLookupByLibrary.simpleMessage("分組"),
    "action_mode": MessageLookupByLibrary.simpleMessage("切換模式"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("系統代理"),
    "action_start": MessageLookupByLibrary.simpleMessage("啟動 / 停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("虛擬網卡"),
    "action_view": MessageLookupByLibrary.simpleMessage("顯示 / 隱藏"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("協程數"),
    "add": MessageLookupByLibrary.simpleMessage("新增"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("添加成員"),
    "addItemsSkippedTip": m0,
    "addItemsTip": m1,
    "addNode": MessageLookupByLibrary.simpleMessage("新增節點"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "從剪貼簿、QR 碼、檔案或手動輸入新增，也可註冊 WARP",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("新增配置"),
    "addRegion": MessageLookupByLibrary.simpleMessage("新增地區"),
    "addRoute": MessageLookupByLibrary.simpleMessage("分流管理"),
    "addRule": MessageLookupByLibrary.simpleMessage("新增規則"),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("新增規則集"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("新增轉發"),
    "addUser": MessageLookupByLibrary.simpleMessage("新增用戶"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("附加到原始規則"),
    "address": MessageLookupByLibrary.simpleMessage("地址"),
    "addressTip": MessageLookupByLibrary.simpleMessage("請輸入有效的 WebDAV 位址"),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理員自啟動"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "使用管理員模式開機自動啟動",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("進階設定"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "密文（-----BEGIN AGE ENCRYPTED FILE-----）",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage("解密失敗"),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage("加密失敗"),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage("檔案過大（上限 8 MB）"),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("產生新金鑰對"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage("請輸入內容或選擇檔案"),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 工具"),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "後量子混合金鑰，安全性更強，但公鑰較長，需要 age v1.3 及以上版本支援。",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "已生成 X25519 金鑰對，請妥善保存",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("金鑰類型"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage("內容不是 Age 加密格式"),
    "ageOutput": MessageLookupByLibrary.simpleMessage("結果"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("明文"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 私鑰"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "請先輸入正確的 Age 私鑰",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 公鑰"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "請至少填寫一個接收者公鑰",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage("接收者公鑰"),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "可填寫多個，每行一個 age1… 公鑰",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入有效的 Age 私鑰（必須以 AGE-SECRET-KEY- 開頭）",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage("Age 私鑰（可選）"),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("解密"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("加密"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("金鑰"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age 加解密"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage("產生金鑰，加密或解密文字與設定檔"),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "所有操作都在本機完成，私鑰不會被儲存或上傳。",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("用於加密"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage("使用目前設定的私鑰"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApps": MessageLookupByLibrary.simpleMessage("所有應用程式"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("已分配"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允許繞過 VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("開啟後部分應用可繞過 VPN"),
    "allowLan": MessageLookupByLibrary.simpleMessage("區域網路代理"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("允許透過區域網路存取代理"),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage("目前應用程式已在白名單內"),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("標題按鈕"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "始終顯示右上角的標題欄按鈕",
    ),
    "analyzeLogPrompt": m2,
    "app": MessageLookupByLibrary.simpleMessage("應用"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("分應用代理"),
    "appDesc": MessageLookupByLibrary.simpleMessage("處理應用相關設定"),
    "appIconStyle": MessageLookupByLibrary.simpleMessage("圖示風格"),
    "appIconStyleDesc": MessageLookupByLibrary.simpleMessage("自訂全域應用程式圖示視覺風格"),
    "appNotInstalled": MessageLookupByLibrary.simpleMessage("應用程式未安裝"),
    "application": MessageLookupByLibrary.simpleMessage("應用程式"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("修改應用程式設定"),
    "applyManaged": MessageLookupByLibrary.simpleMessage("套用到託管設定"),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "所有託管模式下的設定將會同時生效",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("已授權"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("自動備份"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage("設定檔新增或修改後自動備份"),
    "autoBackupFailed": m3,
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage("已自動備份到 WebDAV"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自動檢查更新"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "服務啟動成功後自動檢查更新",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("自動關閉連線"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "切換節點後自動關閉連線",
    ),
    "autoDownloadUpdate": MessageLookupByLibrary.simpleMessage("自動下載更新"),
    "autoDownloadUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "發現新版本後在背景自動下載",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("開機啟動"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("跟隨系統自動啟動"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自動連線"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("應用打開後自動連線"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("自動滾動"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("展開組吸頂"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔（分鐘）"),
    "autoUpdateIntervalMin": m4,
    "autoUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "當開啟應用或切回前景狀態時，自動檢查並更新訂閱",
    ),
    "availability": MessageLookupByLibrary.simpleMessage("可用率"),
    "back": MessageLookupByLibrary.simpleMessage("返回"),
    "backgroundDownload": MessageLookupByLibrary.simpleMessage("背景下載"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage("卡片浮水印"),
    "backup": MessageLookupByLibrary.simpleMessage("備份"),
    "backupAll": MessageLookupByLibrary.simpleMessage("備份所有資料"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("備份與還原"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "透過 WebDAV 或本地同步資料",
    ),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "已使用 AES-256 加密備份",
    ),
    "backupFileInvalid": MessageLookupByLibrary.simpleMessage("備份檔案已損毀或無效"),
    "backupPassword": MessageLookupByLibrary.simpleMessage("備份密碼"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "使用 AES-256 加密備份，留空則不加密",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "該備份已加密，請輸入密碼",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage("僅支援英文字母、數字和符號"),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage("備份密碼錯誤"),
    "backupProfiles": MessageLookupByLibrary.simpleMessage("僅備份設定檔"),
    "backupScopeAllDesc": MessageLookupByLibrary.simpleMessage("設定檔及全部應用程式設定"),
    "backupScopeProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "訂閱、覆寫腳本、單節點與託管設定",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("備份成功"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("內核配置"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("全域修改內核配置"),
    "batchDelete": MessageLookupByLibrary.simpleMessage("批次刪除"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("電池優化"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "請求 Android 電池最佳化白名單權限",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("綁定"),
    "blacklist": MessageLookupByLibrary.simpleMessage("黑名單"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("黑名單模式"),
    "blockComment": MessageLookupByLibrary.simpleMessage("註解"),
    "builtIn": MessageLookupByLibrary.simpleMessage("內建"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("訂閱連結"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage("匯入為新訂閱並加入成員"),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("收起成員訂閱"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後配置列表中只顯示合併後的訂閱資訊，點按卡片右下角可展開或收起",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "內容相同的節點只保留一份，按成員順序優先",
    ),
    "bundleExpand": MessageLookupByLibrary.simpleMessage("展開"),
    "bundleFailures": m5,
    "bundleMemberFailed": m6,
    "bundleMemberLimit": m7,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("成員配置"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "點按修改節點前綴，拖動調整順序",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage("請至少添加一個成員"),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage("待匯入"),
    "bundleProxies": m8,
    "bundleReportDesc": m9,
    "bundleSummary": m10,
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除網域"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("僅在系統代理啟用時生效"),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("繞過私有網路"),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "自動繞過私有網路 IP 位址",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("快取演算法"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("快取已損壞，是否清空？"),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage("相機權限被拒絕"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "掃描二維碼需要相機權限，請在設定中授予相機權限。",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage("取消過濾系統應用程式"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("取消全選"),
    "cancelSelectAllConfirm": MessageLookupByLibrary.simpleMessage(
      "是否取消目前已選應用？",
    ),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("全部"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("國內直連"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("加密貨幣"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("開發者"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("遊戲中心"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("社群平台"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("串流媒體"),
    "change": MessageLookupByLibrary.simpleMessage("更換"),
    "chasingDots": MessageLookupByLibrary.simpleMessage("雙星追逐"),
    "checkError": MessageLookupByLibrary.simpleMessage("檢測失敗"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("Timeout"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage("請先新增配置"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("檢查更新"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("目前的應用程式已經是最新版了"),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage("請檢查 URL 是否正確"),
    "checking": MessageLookupByLibrary.simpleMessage("檢測中..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("選擇節點或代理群組"),
    "circle": MessageLookupByLibrary.simpleMessage("圓環流轉"),
    "clear": MessageLookupByLibrary.simpleMessage("清空"),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("清理快取"),
    "clearData": MessageLookupByLibrary.simpleMessage("清除資料"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "此操作將會重置應用程式, 請注意備份, 確定要繼續嗎？",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("危險操作"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("清除歷史記錄"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "將刪除所有設定檔的延遲歷史記錄，此操作無法復原",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("清除篩選"),
    "clipboard": MessageLookupByLibrary.simpleMessage("剪貼簿"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage("識別訂閱連結或節點分享連結"),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("匯出剪貼簿"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("剪貼簿匯入"),
    "close": MessageLookupByLibrary.simpleMessage("關閉"),
    "closeAll": MessageLookupByLibrary.simpleMessage("關閉全部"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage("Cloudflare 的服務條款"),
    "collapse": MessageLookupByLibrary.simpleMessage("收起"),
    "color": MessageLookupByLibrary.simpleMessage("顏色"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("配色方案"),
    "columns": MessageLookupByLibrary.simpleMessage("列數"),
    "compatible": MessageLookupByLibrary.simpleMessage("相容模式"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "開啟將失去部分應用能力，獲得全量的 Clash 支援",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("並發限制"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage("延遲測試的最大並發數量"),
    "configInfo": MessageLookupByLibrary.simpleMessage("配置資訊"),
    "configShareYaml": MessageLookupByLibrary.simpleMessage("配置分享(YAML)"),
    "configViewEdit": MessageLookupByLibrary.simpleMessage("配置查看(編輯)"),
    "configViewReadOnly": MessageLookupByLibrary.simpleMessage("配置查看(唯讀)"),
    "confirm": MessageLookupByLibrary.simpleMessage("確定"),
    "connection": MessageLookupByLibrary.simpleMessage("活躍連線"),
    "connections": MessageLookupByLibrary.simpleMessage("連線"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("活動"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("已關閉"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("查看活動和已關閉的連線"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("連接排序"),
    "connectivity": MessageLookupByLibrary.simpleMessage("連通性："),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("連通檢測"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "檢測目前節點線路是否正常",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("聯絡我"),
    "content": MessageLookupByLibrary.simpleMessage("內容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("內容主題"),
    "continent": MessageLookupByLibrary.simpleMessage("大洲"),
    "contributors": MessageLookupByLibrary.simpleMessage("貢獻者(隨機排序)"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("控制密碼"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API 的存取密碼",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("已複製到剪貼簿"),
    "copy": MessageLookupByLibrary.simpleMessage("複製"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("複製環境變數"),
    "copyLink": MessageLookupByLibrary.simpleMessage("複製連結"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("複製成功"),
    "core": MessageLookupByLibrary.simpleMessage("內核"),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "核心授權未生效：執行中的核心缺少 CAP_NET_ADMIN，TUN 可能無法運作",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("已連線"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("內核資訊"),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "核心所在檔案系統以 nosuid 掛載，檔案能力與 setuid 均無法生效",
    ),
    "coreMountNosuidAppImage": MessageLookupByLibrary.simpleMessage(
      "核心所在檔案系統以 nosuid 掛載，AppImage 無法開啟 TUN，請改用 deb 或 rpm 安裝包",
    ),
    "coreMountReadOnly": MessageLookupByLibrary.simpleMessage(
      "應用程式正在唯讀位置執行，無法啟用 TUN。請將其移到「應用程式」檔案夾後重新開啟",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("核心負載詳情"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("已掛起"),
    "country": MessageLookupByLibrary.simpleMessage("區域"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("國家 / 地區"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩潰測試"),
    "create": MessageLookupByLibrary.simpleMessage("建立"),
    "creationTime": MessageLookupByLibrary.simpleMessage("建立時間"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("九宮爍影"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("目前選擇"),
    "custom": MessageLookupByLibrary.simpleMessage("自訂"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("個性標題"),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage("自訂規則集位址"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("自訂規則開關"),
    "customUrl": MessageLookupByLibrary.simpleMessage("自訂 URL"),
    "cut": MessageLookupByLibrary.simpleMessage("剪下"),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("方塊起舞"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "dashboard": MessageLookupByLibrary.simpleMessage("首頁"),
    "dashboardAverage": m11,
    "dashboardPanel": MessageLookupByLibrary.simpleMessage("面板"),
    "dashboardPanelHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "預設存取加密後的線上面板",
    ),
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("合計"),
    "days": m12,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("閘道"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("預設網域名稱伺服器"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用於解析 DNS 伺服器",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("按預設排序"),
    "defaultText": MessageLookupByLibrary.simpleMessage("預設"),
    "delay": MessageLookupByLibrary.simpleMessage("延遲"),
    "delayAllFailed": MessageLookupByLibrary.simpleMessage("測速均失敗"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("延遲動畫"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage("自訂測試過程中的動畫顯示"),
    "delayChartMode": m13,
    "delayChartNow": MessageLookupByLibrary.simpleMessage("現在"),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "暫無延遲記錄，測速後會自動記錄",
    ),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("延遲歷史記錄未開啟"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後會在本機記錄每次測速結果，用於繪製走勢和計算健康度，最多保留 7 天",
    ),
    "delayHistorySettings": MessageLookupByLibrary.simpleMessage("健康度設定"),
    "delayHistorySummary": m14,
    "delayHistoryUsage": m15,
    "delaySort": MessageLookupByLibrary.simpleMessage("按延遲排序"),
    "delayStability": MessageLookupByLibrary.simpleMessage("延遲穩定性"),
    "delayStabilityHint": MessageLookupByLibrary.simpleMessage(
      "滿 3 次後開始評分，之後每分鐘最多記一次\n資料最多保留 7 天，已結束的每小時合併為一條\n波動：最慢的一成測速比中位延遲慢多少",
    ),
    "delaySwing": MessageLookupByLibrary.simpleMessage("波動"),
    "delayTrend": MessageLookupByLibrary.simpleMessage("延遲走勢"),
    "delete": MessageLookupByLibrary.simpleMessage("刪除"),
    "deleteItemsTip": m16,
    "deleteLocalNodesTip": m17,
    "deleteMemberTip": m18,
    "deleteMultipTip": m19,
    "deleteNodeRulesTip": m20,
    "deleteTip": m21,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("刪除轉發"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Bettbox 基於強大靈活的 Mihomo 核心深度打造，致力於更好的客戶端體驗，我們的願景: Connecting Open Source and AI，Accelerating Innovation",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("目標地址"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("目標地理定位"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("目標 IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("詳情"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依賴第三方 API，僅供參考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("開發者模式"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("開發者模式已啟用。"),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("啟用撥號 IP4P 位址轉換"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "啟用撥號器的 IP4P 地址轉換功能",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("直連"),
    "directModeNoProxy": MessageLookupByLibrary.simpleMessage("直連模式，暫無代理"),
    "directNameserver": MessageLookupByLibrary.simpleMessage("直連網域名稱伺服器"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析直連出口的網域"),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "直連 DNS 遵循規則",
    ),
    "directUpdate": MessageLookupByLibrary.simpleMessage("透過直連更新"),
    "disableDelayHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "關閉並刪除記錄？",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("禁用 QUIC"),
    "disableQuicBypassDirect": MessageLookupByLibrary.simpleMessage("繞過直連"),
    "disableQuicBypassDirectDesc": MessageLookupByLibrary.simpleMessage(
      "自動放行網路中的直連 QUIC 流量",
    ),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "停用 QUIC 以緩解特定網路問題",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "啟用腳本時停用 QUIC 功能不生效",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("已關閉"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責與隱私聲明"),
    "disclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "點擊「同意」即表示你已知曉以上內容",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本軟體為開源免費軟體，僅供學習測試和網路除錯等個人用途，代理服務商或節點伺服器的行為均與本軟體無關",
    ),
    "disclaimerTitle": MessageLookupByLibrary.simpleMessage("免責聲明"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage("發現新版本"),
    "discovery": MessageLookupByLibrary.simpleMessage("發現新版本"),
    "display": MessageLookupByLibrary.simpleMessage("顯示"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "已清理 FakeIP 與 DNS 快取",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("更新 DNS 相關設定"),
    "dnsFakeIpAssign": MessageLookupByLibrary.simpleMessage("分配虛擬位址"),
    "dnsFakeIpPool": m22,
    "dnsFakeIpReal": MessageLookupByLibrary.simpleMessage("返回真實位址"),
    "dnsFallbackDomain": m23,
    "dnsFallbackGeoip": m24,
    "dnsFallbackIpcidr": m25,
    "dnsFilterBlack": m26,
    "dnsFilterRule": m27,
    "dnsFilterWhite": m28,
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS 劫持"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage("接管系統 DNS 並導入到內核處理"),
    "dnsHostsAnswered": MessageLookupByLibrary.simpleMessage("已由 Hosts 回應"),
    "dnsHostsBoth": MessageLookupByLibrary.simpleMessage("設定 Hosts 與系統 Hosts"),
    "dnsHostsDial": m29,
    "dnsHostsMapped": m30,
    "dnsHostsProfile": MessageLookupByLibrary.simpleMessage("設定 Hosts"),
    "dnsMatchedRule": MessageLookupByLibrary.simpleMessage("匹配規則"),
    "dnsMiss": MessageLookupByLibrary.simpleMessage("未命中"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS 模式"),
    "dnsMoreItems": m31,
    "dnsNotConfigured": MessageLookupByLibrary.simpleMessage("未設定"),
    "dnsNotEnabled": MessageLookupByLibrary.simpleMessage("目前設定檔未啟用 DNS"),
    "dnsOutbound": MessageLookupByLibrary.simpleMessage("出站"),
    "dnsPolicyHit": m32,
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("對比解析"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "同時以跟隨規則、系統 DNS 與指定伺服器解析，便於發現污染與分流差異",
    ),
    "dnsQueryFakeIpOff": m33,
    "dnsQueryFakeIpOn": m34,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage("黑名單已命中"),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage("黑名單未命中"),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "規則判定為 fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "規則判定為 real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage("白名單已命中"),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage("白名單未命中"),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("輸入網域"),
    "dnsQueryHostsHit": m35,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("沒有記錄"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal：將返回真實 IP，規則依 IP 比對",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host：將返回真實 IP，連線時還原為網域",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS 伺服器"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "如 223.5.5.5、https://dns.alidns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "DNS 伺服器格式無效",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage("代理未啟動，「跟隨規則」不可用"),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("系統 DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "最終走 DIRECT 出口，由核心本機解析後直連",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "最終走 DIRECT 出口，直連 Hosts 位址",
    ),
    "dnsQueryViaProxy": m36,
    "dnsQueryViaProxyHosts": m37,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage("被規則拒絕"),
    "dnsRemoteResolve": MessageLookupByLibrary.simpleMessage("由代理節點在遠端解析"),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "dnsResolveFlow": MessageLookupByLibrary.simpleMessage("解析流程"),
    "dnsRouting": MessageLookupByLibrary.simpleMessage("路由"),
    "dnsRuleIndex": m38,
    "dnsRuntimeConfig": MessageLookupByLibrary.simpleMessage("查看目前 DNS 執行時設定"),
    "dnsStageFakeIp": MessageLookupByLibrary.simpleMessage("Fake-IP 過濾"),
    "dnsStageFallback": MessageLookupByLibrary.simpleMessage("備用 DNS"),
    "dnsStageMain": MessageLookupByLibrary.simpleMessage("預設 DNS"),
    "dnsStagePolicy": MessageLookupByLibrary.simpleMessage("依網域分流"),
    "dnsTestDomain": MessageLookupByLibrary.simpleMessage("測試網域"),
    "dnsTrace": MessageLookupByLibrary.simpleMessage("解析追蹤"),
    "dnsTraceDesc": MessageLookupByLibrary.simpleMessage("查看執行時設定，追蹤網域的解析過程"),
    "dnsUnused": MessageLookupByLibrary.simpleMessage("未使用"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("是否要通過"),
    "domain": MessageLookupByLibrary.simpleMessage("網域"),
    "domainRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "每行一個網域，+. 含所有子網域，* 只含一級",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("雙重彈奏"),
    "download": MessageLookupByLibrary.simpleMessage("下載"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("休眠支援"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後同步系統 Doze 休眠模式",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("雙環迴旋"),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("莫奈取色"),
    "easytierDesc": MessageLookupByLibrary.simpleMessage(
      "填寫網路名稱與金鑰加入 EasyTier 網路",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("編輯"),
    "editRoute": MessageLookupByLibrary.simpleMessage("編輯分流"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("編輯轉發"),
    "editUser": MessageLookupByLibrary.simpleMessage("編輯用戶"),
    "emptyTip": m39,
    "enable": MessageLookupByLibrary.simpleMessage("開啟"),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("應用崩潰分析"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "必要時上傳應用崩潰日誌",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("啟用覆寫"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("網速顯示"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "在選單欄顯示上傳和下載速率",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("已開啟"),
    "entries": MessageLookupByLibrary.simpleMessage("個項目"),
    "example": MessageLookupByLibrary.simpleMessage("範例"),
    "exclude": MessageLookupByLibrary.simpleMessage("背景隱藏"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("從最近任務中隱藏應用程式"),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "expand": MessageLookupByLibrary.simpleMessage("標準"),
    "experimental": MessageLookupByLibrary.simpleMessage("Experimental"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage("實驗性配置請謹慎使用"),
    "expirationTime": MessageLookupByLibrary.simpleMessage("到期時間"),
    "expired": MessageLookupByLibrary.simpleMessage("已過期"),
    "export": MessageLookupByLibrary.simpleMessage("匯出"),
    "exportFile": MessageLookupByLibrary.simpleMessage("匯出檔案"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("匯出日誌"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("匯出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表現力"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部控制"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "透過線上連接埠控制內核",
    ),
    "externalControllerPort": MessageLookupByLibrary.simpleMessage("外部控制連接埠"),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部連結"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部資源"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("環影隱漸"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("方影微漾"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("四方爍動"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("柵格隱現"),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIP 過濾模式"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "指定 FakeIP 過濾模式",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP 過濾列表"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP 範圍"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 範圍"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP 有效時間"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("Fallback 併發"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "使用預設 DNS 和 Fallback 同步查詢",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("一般情況下使用境外 DNS"),
    "fast": MessageLookupByLibrary.simpleMessage("快"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      "因系統權限原因，Android 端您可能需要關閉網路中的“允許繞過 VPN”選項，以獲得更加準確的結果",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM 優化"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "增強 FCM 直連時的網路穩定性",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) 是一種跨平台訊息傳遞解決方案，其連接支援取決於裝置和網路本身，顯示結果僅供參考。",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "file": MessageLookupByLibrary.simpleMessage("檔案"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("直接上傳設定檔"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("檔案有修改，是否儲存修改"),
    "fileNotFound": MessageLookupByLibrary.simpleMessage("檔案已不存在"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("過濾系統應用程式"),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("始終開啟"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "始終開啟，連線列表可顯示應用程式圖示",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("尋找處理程序"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後可以匹配尋找處理程序",
    ),
    "findProcessOff": MessageLookupByLibrary.simpleMessage("關閉尋找"),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "關閉後處理程序規則不再生效，更加高效",
    ),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage("按需開啟"),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "僅在有相關處理程序規則時開啟，更智慧",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("已標記"),
    "fluctuation": MessageLookupByLibrary.simpleMessage("高延遲"),
    "foldingCube": MessageLookupByLibrary.simpleMessage("魔方翻折"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("字體"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("強制 DNS 映射"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "強制將 DNS 查詢結果映射到連線",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("強制嗅探網域"),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("強制垃圾回收"),
    "formatError": MessageLookupByLibrary.simpleMessage("請檢查格式是否正確"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("四列"),
    "frontMissing": m41,
    "frontProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "目前前置節點不支援UDP，請檢查設定",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果繽紛"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("冷重啟"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage("完整重啟內核，記憶體釋放更加徹底"),
    "fullRulesTip": MessageLookupByLibrary.simpleMessage(
      "已識別整條規則，目標不存在時使用 MATCH 的目標",
    ),
    "general": MessageLookupByLibrary.simpleMessage("一般"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("修改全域一般設定"),
    "generate": MessageLookupByLibrary.simpleMessage("生成"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "從 Age 私鑰生成",
    ),
    "generateQrCode": MessageLookupByLibrary.simpleMessage("生成二維碼"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("產生"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage("GEO 內建資源"),
    "geoData": MessageLookupByLibrary.simpleMessage("地理資料"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO 節能"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage("使用 GEO 低記憶體載入器"),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO載入"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP 代碼"),
    "global": MessageLookupByLibrary.simpleMessage("全域"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goDownload": MessageLookupByLibrary.simpleMessage("前往下載"),
    "groupOrderTip": MessageLookupByLibrary.simpleMessage("拖曳調整分組順序，確認並儲存後生效"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("字體修復"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage("使用內建字體解決顯示異常問題"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否快取修改"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("超時時間"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "節點健康檢查超時時間",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("堆積物件"),
    "helpAbout": m42,
    "helpAboutRules": MessageLookupByLibrary.simpleMessage("關於規則"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("隱藏失效節點"),
    "highPriority": MessageLookupByLibrary.simpleMessage("高優先級"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "提升主程式和核心處理程序的優先級",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("節點健康度"),
    "hitCount": m43,
    "host": MessageLookupByLibrary.simpleMessage("主機"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加目前設定 Hosts"),
    "hotReload": MessageLookupByLibrary.simpleMessage("熱重載"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage("保持內核運行，訂閱切換更加快速"),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("快捷鍵衝突"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("快捷鍵管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage("使用鍵盤控制應用程式"),
    "hourGlass": MessageLookupByLibrary.simpleMessage("沙漏翻轉"),
    "hours": m44,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTP 連接埠嗅探"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP 轉發"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將支援 ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("圖示"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("圖示設定"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "自訂代理組 ICON 圖示",
    ),
    "iconCount": m45,
    "iconSets": MessageLookupByLibrary.simpleMessage("圖示集"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("圖示樣式"),
    "iconStyleCupertino": MessageLookupByLibrary.simpleMessage("Cupertino"),
    "iconStyleCupertinoDesc": MessageLookupByLibrary.simpleMessage(
      "蘋果 iOS / SF Symbols 經典視覺風格",
    ),
    "iconStyleMaterial": MessageLookupByLibrary.simpleMessage("Material"),
    "iconStyleMaterialDesc": MessageLookupByLibrary.simpleMessage(
      "Google Material Design 官方視覺風格",
    ),
    "iconStylePhosphor": MessageLookupByLibrary.simpleMessage("Phosphor"),
    "iconStylePhosphorDesc": MessageLookupByLibrary.simpleMessage("現代幾何極簡視覺風格"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("圖示 URL"),
    "import": MessageLookupByLibrary.simpleMessage("匯入"),
    "importFailed": MessageLookupByLibrary.simpleMessage("匯入失敗"),
    "importFile": MessageLookupByLibrary.simpleMessage("透過檔案匯入"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("透過程式碼匯入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("從 URL 匯入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("透過 URL 匯入"),
    "inUse": MessageLookupByLibrary.simpleMessage("當前使用"),
    "inbound": MessageLookupByLibrary.simpleMessage("入站"),
    "inboundWithUser": m46,
    "infiniteTime": MessageLookupByLibrary.simpleMessage("長期有效"),
    "infoGroups": MessageLookupByLibrary.simpleMessage("代理組"),
    "infoNodes": MessageLookupByLibrary.simpleMessage("節點"),
    "infoRules": MessageLookupByLibrary.simpleMessage("規則"),
    "init": MessageLookupByLibrary.simpleMessage("初始化"),
    "injectNode": MessageLookupByLibrary.simpleMessage("注入到此設定"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage("非託管或腳本模式下僅目前設定生效"),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage("目前設定載入後可選擇代理群組"),
    "injectNodeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "託管或腳本模式下預設全域生效",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage("請輸入正確的快捷鍵"),
    "install": MessageLookupByLibrary.simpleMessage("安裝"),
    "installTime": MessageLookupByLibrary.simpleMessage("安裝時間"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("智慧選擇"),
    "intelligentSelectedConfirm": MessageLookupByLibrary.simpleMessage(
      "是否使用預置規則自動選擇？",
    ),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("內部流量"),
    "internet": MessageLookupByLibrary.simpleMessage("網際網路"),
    "interval": MessageLookupByLibrary.simpleMessage("間隔"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("內網與閘道"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("內網 IP"),
    "invalidCidrTip": m47,
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("不是有效的圖示集"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage("無效的 IP 或 CIDR 格式"),
    "ip": MessageLookupByLibrary.simpleMessage("IP"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 位址"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("顯示切換"),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage("國內本地 IP"),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("輸入 IP 或網域"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage("請輸入有效的 IP 或網域"),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("本機網路"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("我的 IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("預設節點 IP"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage("無法解析該網域"),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("查詢結果"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("保護 IP 顯示"),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP 風險提示"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("較多"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("較少"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("中等"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("匿名 VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("黑名單標記"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("純淨度檢測"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage("商業伺服器"),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("資料中心"),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("高風險"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("輸入要查詢的 IP"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage("優質原生 IP"),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage("機房或代理"),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("主機名稱"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage("請輸入有效的公網 IP"),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("低風險"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("中風險"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage("觀測流量"),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage("營運商流量"),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("連線類型"),
    "ipRiskNoteDirect": m48,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "以上評估僅針對網頁流量，其他類型流量的風險可能不同。",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "欺詐值代表 Scamalytics 認為來自該 IP 的網頁流量中疑似欺詐流量所佔的比例，範圍為 0–100。",
    ),
    "ipRiskNoteIndirect": m49,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("擁有者"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "可能在代理來自其他地區的流量，實際使用者可能位於任何地方",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("疑似欺詐"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage("欺詐值說明"),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "如果看到來自該 IP 的網頁流量，很可能是欺詐分子在活動。",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "如果看到來自該 IP 的網頁流量，極有可能是欺詐分子在活動。",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("代理類型"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("公共代理"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage("住宅代理"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("欺詐值"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage("搜尋引擎爬蟲"),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("伺服器"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("幾乎全部"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("極少"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("部分"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("資料來源"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor 出口節點"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("極高風險"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Web 代理"),
    "ipRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "每行一個網段，必須帶遮罩，IPv4 和 IPv6 均可",
    ),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / 遮罩"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "伺服器位址，例如 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage("請輸入伺服器位址"),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("本機位址"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("傳送速率"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("雙向"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("用戶端"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("官方 iperf3 指令"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("正在連線…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("方向"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("測試完成"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("時長"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "伺服器正忙，正在進行其他測試，請稍後再試",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage("測試被中斷"),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage("無法啟動伺服端"),
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "通訊異常，對方可能不是 iPerf3 伺服端",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "連線被拒絕，請確認對方已啟動 iPerf3 伺服端",
    ),
    "iperfErrorServer": m50,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage("連線逾時，請檢查位址和網路"),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage("UDP 交握失敗，可能被防火牆攔截"),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage("無法連線到伺服器"),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "如果其他裝置無法連線，請在系統防火牆中允許 Bettbox 核心的傳入連線。",
    ),
    "iperfLostPackets": m51,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "未偵測到區域網路位址，請確認已連線 Wi-Fi 或有線網路",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("並行"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("對端"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("連接埠"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "請輸入 1–65535 之間的連接埠",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("協定"),
    "iperfReady": MessageLookupByLibrary.simpleMessage("輸入伺服器位址或掃碼後開始測試"),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("接收"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("測試結果"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("重新測試"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("重傳"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("往返延遲"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("測試中"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("掃碼連線"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "在另一台裝置的 Bettbox 中掃碼，即可一鍵連線",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "這不是 iPerf3 連線 QR 碼",
    ),
    "iperfScanned": m52,
    "iperfSeconds": m53,
    "iperfSend": MessageLookupByLibrary.simpleMessage("傳送"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("伺服端"),
    "iperfServerListening": m54,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("伺服端未啟動"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "啟動後，其他裝置掃碼或輸入本機位址即可連線",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("啟動伺服端"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("停止伺服端"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "伺服端只在本頁面開啟時執行，離開頁面後會自動停止；執行期間螢幕保持常亮。",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("開始測試"),
    "iperfStreams": m55,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 工具"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "測試區域網路內裝置之間的頻寬，相容官方 iperf3",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("吞吐"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("傳輸量"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP 連接埠已被佔用，只能進行 TCP 測試。",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("等待用戶端連線"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("開啟後將可以接收 IPv6 流量"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("允許 IPv6 入站"),
    "isp": MessageLookupByLibrary.simpleMessage("電信業者"),
    "itemPerLineCommaTip": MessageLookupByLibrary.simpleMessage("每行一條，也可用逗號分隔"),
    "itemPerLineTip": MessageLookupByLibrary.simpleMessage("每行一條"),
    "itemsCount": m56,
    "joinGroups": MessageLookupByLibrary.simpleMessage("加入代理群組"),
    "just": MessageLookupByLibrary.simpleMessage("剛剛"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage("TCP 保持活動間隔"),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("常駐 DOCK"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage("在 Dock 欄保留應用圖標"),
    "key": MessageLookupByLibrary.simpleMessage("鍵"),
    "keywordMultiple": MessageLookupByLibrary.simpleMessage("多個關鍵詞"),
    "keywordSingle": MessageLookupByLibrary.simpleMessage("一個關鍵詞"),
    "keywords": MessageLookupByLibrary.simpleMessage("關鍵詞"),
    "lanFirewallTip": MessageLookupByLibrary.simpleMessage(
      "系統防火牆放行後，區域網路裝置才能連線 Bettbox 核心。是否新增僅允許本機子網路裝置存取的防火牆規則？需要系統管理員授權。",
    ),
    "lanSharing": MessageLookupByLibrary.simpleMessage("區域網路共享"),
    "landingNode": MessageLookupByLibrary.simpleMessage("落地節點"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "經由所選前置代理連線，並加入所選代理群組",
    ),
    "language": MessageLookupByLibrary.simpleMessage("語言"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage("規則集較大，會佔用更多記憶體"),
    "lastEdit": MessageLookupByLibrary.simpleMessage("上次編輯"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("上次生成"),
    "layout": MessageLookupByLibrary.simpleMessage("版面配置"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("左鍵點擊"),
    "light": MessageLookupByLibrary.simpleMessage("淺色"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("僅自製"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("自動換行"),
    "list": MessageLookupByLibrary.simpleMessage("清單"),
    "listen": MessageLookupByLibrary.simpleMessage("監聽"),
    "local": MessageLookupByLibrary.simpleMessage("本機"),
    "localAutoGroup": MessageLookupByLibrary.simpleMessage("自動選擇"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("備份資料到本機"),
    "localFile": MessageLookupByLibrary.simpleMessage("本地檔案"),
    "localNetworkPermissionTip": MessageLookupByLibrary.simpleMessage(
      "區域網路代理需要「本機網路」權限，請在系統設定中為 Bettbox 開啟。",
    ),
    "localNodeDesc": MessageLookupByLibrary.simpleMessage("直接連線，自動加入此配置的代理組"),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("平均延遲"),
    "localPingBytes": m57,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("連接埠關閉"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("次數"),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping 完成"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "系統不允許傳送 ICMP，請改用 TCP 或 UDP Ping",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "無法傳送 Ping 封包",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage("無法解析該網域"),
    "localPingFailed": MessageLookupByLibrary.simpleMessage("傳送失敗"),
    "localPingFrom": m58,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("閘道"),
    "localPingListLimit": m59,
    "localPingMax": MessageLookupByLibrary.simpleMessage("最長"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("最短"),
    "localPingReady": MessageLookupByLibrary.simpleMessage("選擇目標後開始 Ping"),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("已接收"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("正在解析"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping 結果"),
    "localPingRttSummary": m60,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("正在 Ping"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("已傳送"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("封包大小"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("開始 Ping"),
    "localPingStats": m61,
    "localPingSummary": m62,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage("網域或 IP 位址"),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping 測量建立連線的耗時；連接埠關閉時對方會立即拒絕，同樣代表主機可達",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage("請求逾時"),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "連接埠 53 會傳送 DNS 查詢並等待回應；其他連接埠大多不會回應，逾時不代表不通",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage("目標無法連線"),
    "localProfile": MessageLookupByLibrary.simpleMessage("我的配置"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("透過檔案還原資料"),
    "localSelectGroup": MessageLookupByLibrary.simpleMessage("節點選擇"),
    "locate": MessageLookupByLibrary.simpleMessage("定位"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("鎖定節點"),
    "log": MessageLookupByLibrary.simpleMessage("日誌"),
    "logAiSearch": MessageLookupByLibrary.simpleMessage("AI 搜尋"),
    "logLevel": MessageLookupByLibrary.simpleMessage("日誌等級"),
    "logLevelDebugHint": m63,
    "logcat": MessageLookupByLibrary.simpleMessage("日誌捕獲"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("開啟後將會顯示日誌入口"),
    "logs": MessageLookupByLibrary.simpleMessage("日誌"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("查看日誌擷取記錄"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日誌測試"),
    "lookupDnsGuide": MessageLookupByLibrary.simpleMessage(
      "DNS 負責把網域翻譯成 IP 位址。選好解析方式和記錄類型後即可查詢，開啟「對比解析」可以同時查看多個 DNS 的結果",
    ),
    "lookupDnsGuideTitle": MessageLookupByLibrary.simpleMessage("查詢網域解析"),
    "lookupDnsHelp": MessageLookupByLibrary.simpleMessage(
      "DNS 負責把網域翻譯成 IP 位址，不同 DNS 給出的結果可能不同",
    ),
    "lookupHelpAddress": MessageLookupByLibrary.simpleMessage(
      "網域對應的 IPv4 / IPv6 位址",
    ),
    "lookupHelpAsn": MessageLookupByLibrary.simpleMessage(
      "網路的編號，可以看出這個 IP 屬於哪家機構",
    ),
    "lookupHelpBundle": MessageLookupByLibrary.simpleMessage(
      "規則集在內建規則包裡的路徑，寫設定時可以直接填寫",
    ),
    "lookupHelpChain": MessageLookupByLibrary.simpleMessage(
      "從策略組到具體節點，依序經過的每一層",
    ),
    "lookupHelpCname": MessageLookupByLibrary.simpleMessage("網域的別名，表示它指向另一個網域"),
    "lookupHelpCustom": MessageLookupByLibrary.simpleMessage(
      "使用你指定的 DNS 伺服器解析",
    ),
    "lookupHelpDomesticIp": MessageLookupByLibrary.simpleMessage(
      "造訪國內網站時，網站看到的 IP",
    ),
    "lookupHelpFollow": MessageLookupByLibrary.simpleMessage(
      "依目前設定中的 DNS 設定解析，需要先啟動代理",
    ),
    "lookupHelpGeoip": MessageLookupByLibrary.simpleMessage(
      "依 IP 段整理的規則集，例如 telegram 收錄了 Telegram 的伺服器 IP",
    ),
    "lookupHelpGeosite": MessageLookupByLibrary.simpleMessage(
      "依網域整理的規則集，例如 youtube 收錄了 YouTube 的相關網域",
    ),
    "lookupHelpLocal": MessageLookupByLibrary.simpleMessage("這台裝置在區域網路裡的 IP"),
    "lookupHelpMatch": MessageLookupByLibrary.simpleMessage(
      "規則由上到下逐條檢查，命中後就不再往下比對",
    ),
    "lookupHelpNodeIp": MessageLookupByLibrary.simpleMessage(
      "經過代理造訪時，網站看到的 IP",
    ),
    "lookupHelpOutbound": MessageLookupByLibrary.simpleMessage(
      "這個網站最終使用的節點，顯示「直連」表示不經過代理",
    ),
    "lookupHelpPort": MessageLookupByLibrary.simpleMessage(
      "部分規則區分協定和連接埠，一般網頁用 TCP 443 即可",
    ),
    "lookupHelpReferenced": MessageLookupByLibrary.simpleMessage(
      "目前設定已經引用了這個規則集",
    ),
    "lookupHelpResolve": MessageLookupByLibrary.simpleMessage(
      "遇到需要按 IP 判斷的規則時，才會先把網域解析成 IP",
    ),
    "lookupHelpRisk": MessageLookupByLibrary.simpleMessage(
      "點按盾牌圖示，查看這個 IP 是否被標記為代理或存在風險",
    ),
    "lookupHelpSystem": MessageLookupByLibrary.simpleMessage(
      "使用這台裝置本身的 DNS 解析",
    ),
    "lookupHelpTap": MessageLookupByLibrary.simpleMessage("點按結果"),
    "lookupHelpTapDesc": MessageLookupByLibrary.simpleMessage(
      "預設檢視規則清單，可在右上角設定中改為複製連結",
    ),
    "lookupHelpTtl": MessageLookupByLibrary.simpleMessage("解析結果可以快取的時間，單位為秒"),
    "lookupIpHelp": MessageLookupByLibrary.simpleMessage(
      "查詢 IP 的歸屬地和電信業者，輸入網域時會先解析再查詢，留空則顯示你自己的 IP",
    ),
    "lookupMrsGuide": MessageLookupByLibrary.simpleMessage(
      "MRS 全稱 Mihomo Rule Set，即規則集，把同一類網站或 IP 整理在一起。輸入網域或 IP，查看它被哪些規則集收錄，寫分流規則時可以直接引用",
    ),
    "lookupMrsGuideTitle": MessageLookupByLibrary.simpleMessage("查詢所屬規則集"),
    "lookupMrsHelp": MessageLookupByLibrary.simpleMessage(
      "MRS 全稱 Mihomo Rule Set，即規則集。它把同一類網站或 IP 打包成一個檔案，寫一條規則就能比對整組位址",
    ),
    "lookupRuleGuide": MessageLookupByLibrary.simpleMessage(
      "模擬一次連線，依目前設定逐條比對規則，查看這個網站最終走哪個節點、由哪條規則決定。只做模擬，不會真的造訪該網站",
    ),
    "lookupRuleGuideTitle": MessageLookupByLibrary.simpleMessage("查詢分流結果"),
    "lookupRuleHelp": MessageLookupByLibrary.simpleMessage(
      "模擬一次連線，依目前設定逐條比對規則，不會真的造訪目標網站",
    ),
    "loopback": MessageLookupByLibrary.simpleMessage("迴環解鎖工具"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("用於 UWP 迴環解鎖"),
    "loose": MessageLookupByLibrary.simpleMessage("寬鬆"),
    "managedMode": MessageLookupByLibrary.simpleMessage("託管模式"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage("使用內建腳本產生代理組與規則"),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage("前置代理不存在時按一般節點使用"),
    "managedOptions": MessageLookupByLibrary.simpleMessage("預設選項"),
    "managedOptionsDesc": m64,
    "manualInput": MessageLookupByLibrary.simpleMessage("手動輸入"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("重新取得 IP"),
    "matchRuleTip": MessageLookupByLibrary.simpleMessage(
      "包含 MATCH，排在它之後的規則不再生效",
    ),
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("全部節點"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "檢測所有節點，不含 DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("檢測"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage("沒有可檢測的節點"),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage("選擇檢測範圍"),
    "mediaBatchSummary": m65,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("節點批次檢測"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("連通性測試"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "預設顯示彩色 ICON 圖示",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage("連通性測試詳情"),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("顯示設定"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "返回更多 IP 詳細資訊",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("雜項設定"),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "更多串流媒體解鎖項目",
    ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "可選 3 個在小組件常駐展示的項目",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "根據當前分組狀態局部重新整理",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "節點變化時自動重新整理檢測",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "最多只能選擇 3 個項目",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("已解鎖"),
    "medianDelay": MessageLookupByLibrary.simpleMessage("中位延遲"),
    "medianValue": m66,
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage("記憶體已處於最佳狀態"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("記憶體與執行時"),
    "memoryFreed": m67,
    "memoryInfo": MessageLookupByLibrary.simpleMessage("記憶體資訊"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "目前記憶體資訊數值顯示為核心運作時的動態堆疊記憶體佔用，非完整 App 記憶體統計，僅供參考。",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("訂閱合併"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "將多個訂閱合併，統一管理分流設定",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "至少需要兩個配置才能合併",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("已合併"),
    "mergedSubscriptionName": m68,
    "messageTest": MessageLookupByLibrary.simpleMessage("訊息測試"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("這是一條訊息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("退出最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("修改系統預設退出事件"),
    "minutes": m69,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合連接埠"),
    "mixedRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "每行一條規則，應用、網域、IP、連接埠等可混用",
    ),
    "mixedRuleSetWarning": MessageLookupByLibrary.simpleMessage(
      "混入 IP 會打亂先網域後 IP 的分流設計，不推薦",
    ),
    "mixedRules": MessageLookupByLibrary.simpleMessage("混合規則"),
    "mode": MessageLookupByLibrary.simpleMessage("模式"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("單色"),
    "months": m70,
    "more": MessageLookupByLibrary.simpleMessage("查看"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("更多 IP 資訊"),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("複製連結 URL"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage("未找到內建的 BundleMRS"),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("未比對到任何規則集"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage("規則集資料載入失敗"),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("使用中"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage("使用 DNS 規則解析網域"),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後，針對網域依目前 DNS 設定解析出 IP 並進行比對",
    ),
    "mrsRules": m71,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("自訂點擊行為"),
    "mrsVia": m72,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("檢視規則清單"),
    "name": MessageLookupByLibrary.simpleMessage("名稱"),
    "nameSort": MessageLookupByLibrary.simpleMessage("按名稱排序"),
    "nameserver": MessageLookupByLibrary.simpleMessage("網域名稱伺服器"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析網域"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("網域名稱伺服器策略"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "指定對應網域名稱伺服器策略",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("複製結果"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "沒有收到 STUN 回應：UDP 可能被防火牆、電信商或出站節點阻斷。",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "大部分 P2P 和連線遊戲都能正常使用。目前伺服器無法細分是 NAT1–3 中的哪一種，換個伺服器可以測得更準。",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1：任何外部主機都可以連入，P2P、連線遊戲與語音通話最友善。",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "沒有 NAT，外部可直接存取本機，P2P 與連線體驗最佳。",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3：僅限你聯繫過的位址和連接埠回連，部分 P2P 與連線可能需要中繼。",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2：只有你主動聯繫過的位址才能回連，大多數 P2P 與遊戲可正常使用。",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4：每個目標使用不同的映射連接埠，P2P 直連很難成功，通常需要中繼。",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage("無法判斷 NAT 類型。"),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法連線 STUN 伺服器",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage("目前出站不支援 UDP"),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("外部 IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("外部連接埠"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("過濾行為"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("本機 IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("映射行為"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("位址相關"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage("位址和連接埠相關"),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage("目標相關"),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage("端點無關"),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("綁定"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("過濾"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("映射"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("連接埠保持"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("保持"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "經代理檢測時，結果反映的是出站節點一側的 NAT，而不是本機網路。",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("隨機"),
    "natReady": MessageLookupByLibrary.simpleMessage("點擊下方按鈕開始檢測"),
    "natResult": MessageLookupByLibrary.simpleMessage("檢測結果"),
    "natRetest": MessageLookupByLibrary.simpleMessage("重新檢測"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN 伺服器"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("自訂伺服器"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "主機:連接埠，例如 stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage("請輸入有效的 主機:連接埠"),
    "natStart": MessageLookupByLibrary.simpleMessage("開始檢測"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT 檢測"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "檢測 NAT 類型、外部位址與 UDP 連通性",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT 類型"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP 被阻斷"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("圓錐型 NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("完全圓錐型 NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("公網直連"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "連接埠受限圓錐型 NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage("受限圓錐型 NAT"),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("對稱型 NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("未知"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("動效回饋"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "開啟更多的動畫觸感回饋",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("連線"),
    "navTools": MessageLookupByLibrary.simpleMessage("更多"),
    "network": MessageLookupByLibrary.simpleMessage("網路"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("修改網路相關設定"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("網路檢測"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "網路異常，請稍後再試",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("網路修復"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage("修復系統網路檢測地球圖示問題"),
    "networkInterface": MessageLookupByLibrary.simpleMessage("網卡選擇"),
    "networkLookup": MessageLookupByLibrary.simpleMessage("網路查詢"),
    "networkLookupDesc": MessageLookupByLibrary.simpleMessage(
      "查詢網域或 IP 的規則、DNS、規則集與歸屬",
    ),
    "networkMatch": MessageLookupByLibrary.simpleMessage("網路匹配"),
    "networkMatchCellular": MessageLookupByLibrary.simpleMessage(
      "行動數據（僅 Android）",
    ),
    "networkMatchCidr": MessageLookupByLibrary.simpleMessage("本機內網 IP 段"),
    "networkMatchExampleDesc": MessageLookupByLibrary.simpleMessage(
      "本機 IP 在 192.168.10.0/24 段內，或閘道是 192.168.60.1 時停止代理",
    ),
    "networkMatchGateway": MessageLookupByLibrary.simpleMessage("閘道 IP"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "輸入 IP、CIDR 或 Gateway:IP/CIDR",
    ),
    "networkMatchIp": MessageLookupByLibrary.simpleMessage("本機內網 IP"),
    "networkMatchRule": MessageLookupByLibrary.simpleMessage(
      "多條用英文逗號分隔，最多 5 條，滿足任意一條就會停止。Gateway 和 Cellular 不區分大小寫",
    ),
    "networkMatchTip": MessageLookupByLibrary.simpleMessage(
      "連線到匹配的網路時停止代理，離開後自動恢復，適合路由器等已有代理的環境",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("網路速度"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("網速通知"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "在通知欄顯示網速和訂閱資訊",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("網路類型"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "newLogsCount": m73,
    "noAnimation": MessageLookupByLibrary.simpleMessage("預設"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage("未找到備份檔案"),
    "noData": MessageLookupByLibrary.simpleMessage("暫無資料"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("暫無快捷鍵"),
    "noIcon": MessageLookupByLibrary.simpleMessage("無圖示"),
    "noInfo": MessageLookupByLibrary.simpleMessage("暫無資訊"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("沒有符合條件的日誌"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("暫無更多資訊"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("無網路"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("無網路應用程式"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("不加前綴"),
    "noProxy": MessageLookupByLibrary.simpleMessage("暫無代理"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("請建立配置或新增有效的設定檔"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析 IP"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("未獲取到狀態"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("無用量統計"),
    "node": MessageLookupByLibrary.simpleMessage("節點"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "支援分享連結、Base64 與 YAML 片段",
    ),
    "nodeDns": MessageLookupByLibrary.simpleMessage("節點私有 DNS"),
    "nodeDnsDesc": MessageLookupByLibrary.simpleMessage("保留訂閱中的私有 DNS 解析策略"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("節點排除"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage("排除所有匹配到的節點"),
    "nodeExclusionExample": MessageLookupByLibrary.simpleMessage("剩餘|剩余|到期"),
    "nodeExclusionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "去掉訂閱裡用來顯示流量和到期時間的節點",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|香港|🇭🇰",
    ),
    "nodeExclusionRule": MessageLookupByLibrary.simpleMessage(
      "多個關鍵詞用 | 分隔，不能用逗號，也支援規則運算式。區分大小寫，HK 不會匹配 hk",
    ),
    "nodeExclusionTip": MessageLookupByLibrary.simpleMessage(
      "隱藏名稱裡包含關鍵詞的節點，對所有設定檔生效",
    ),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage("讀取檔案中的節點"),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage("未找到有效節點"),
    "nodeImportFullConfig": MessageLookupByLibrary.simpleMessage(
      "請使用標準分享連結或 YAML 匯入",
    ),
    "nodeImportInnerFormat": MessageLookupByLibrary.simpleMessage(
      "請使用標準 URI 分享連結匯入",
    ),
    "nodeImportSkipped": m74,
    "nodeImportSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "常規訂閱連結請在配置頁匯入",
    ),
    "nodeImportUnsupportedScheme": m75,
    "nodeImportUnsupportedTransport": m76,
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "支援分享連結、Base64 與 YAML",
    ),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("節點前綴"),
    "nodePrefixValue": m77,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage("掃描節點分享 QR Code"),
    "nodeRole": MessageLookupByLibrary.simpleMessage("節點用途"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("節點分享(URI)"),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("不可用"),
    "nodesAdded": m78,
    "nodesSort": MessageLookupByLibrary.simpleMessage("節點排序"),
    "nonManagedRuleTip": MessageLookupByLibrary.simpleMessage("規則已新增，僅目前配置生效"),
    "none": MessageLookupByLibrary.simpleMessage("無"),
    "normalRange": MessageLookupByLibrary.simpleMessage("常態區間"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("不推薦"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("目前的代理群組無法選取"),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("未解鎖"),
    "notification": MessageLookupByLibrary.simpleMessage("通知"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("高優先級"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "調整目前通知欄為前台高優先級",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "高優先級通知在有些自訂系統上可以緩解後台核心保活的問題，如果你的 VPN 服務目前運行正常，這個選項建議繼續保持關閉，確定要開啟嗎",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("使用 NTP 時間服務"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("更新時間"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("連接埠"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("伺服器"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("狀態"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("開啟 NTP 時間服務"),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage("沒有節點，請先新增節點"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("沒有設定檔，請先新增設定檔"),
    "nullTip": m79,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage("暫無 UDP 連線"),
    "numberRangeInvalid": m80,
    "numberTip": m81,
    "oneColumn": MessageLookupByLibrary.simpleMessage("一列"),
    "onePerLineTip": MessageLookupByLibrary.simpleMessage("每行一條，也可貼上整條規則"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("線上面板"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("僅圖示"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("僅第三方應用程式"),
    "onlyShow": m82,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("代理流量統計"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將只統計代理流量",
    ),
    "openDashboard": m83,
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("開啟後台閘道"),
    "openSettings": MessageLookupByLibrary.simpleMessage("打開設定"),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("歸屬 / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("選項"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage("組織 / 域名"),
    "other": MessageLookupByLibrary.simpleMessage("其他"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("增強工具"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("修改增強工具設定"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "overlayAddRoutingRules": MessageLookupByLibrary.simpleMessage("新增分流規則"),
    "overlayAutoConnect": MessageLookupByLibrary.simpleMessage("啟動後立即連線"),
    "overlayAutoConnectDesc": MessageLookupByLibrary.simpleMessage(
      "代理啟動或設定重新載入後立即加入組網",
    ),
    "overlayCommentEasytierDhcp": MessageLookupByLibrary.simpleMessage(
      "自動分配 IPv4 位址，也可改用 ipv4 手動指定",
    ),
    "overlayCommentEasytierNetwork": MessageLookupByLibrary.simpleMessage(
      "必填，與其他裝置保持一致的網路名稱與金鑰",
    ),
    "overlayCommentEasytierPeers": MessageLookupByLibrary.simpleMessage(
      "入口節點，可替換為自建伺服器位址",
    ),
    "overlayCommentHostname": MessageLookupByLibrary.simpleMessage(
      "本機在組網中顯示的裝置名稱",
    ),
    "overlayCommentTailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "接收其他裝置發布的子網路路由",
    ),
    "overlayCommentTailscaleAuthKey": MessageLookupByLibrary.simpleMessage(
      "選填，留空儲存後在狀態卡片中登入",
    ),
    "overlayCommentZerotierNetwork": MessageLookupByLibrary.simpleMessage(
      "必填，在 ZeroTier 控制台複製 16 位網路 ID",
    ),
    "overlayConnect": MessageLookupByLibrary.simpleMessage("連線"),
    "overlayConnected": MessageLookupByLibrary.simpleMessage("已連線"),
    "overlayDevice": MessageLookupByLibrary.simpleMessage("本機"),
    "overlayError": MessageLookupByLibrary.simpleMessage("發生錯誤"),
    "overlayHelp": MessageLookupByLibrary.simpleMessage("使用說明"),
    "overlayHelpEasytier1": MessageLookupByLibrary.simpleMessage(
      "填寫與其他裝置一致的 network-name、network-secret 與 peers 後儲存，在「組網狀態」點選「連線」",
    ),
    "overlayHelpEasytier2": MessageLookupByLibrary.simpleMessage(
      "無需網頁登入或核准，連線成功後會顯示本機位址與對端裝置",
    ),
    "overlayHelpEasytier3": MessageLookupByLibrary.simpleMessage(
      "點選「新增分流規則」，將組網網段指向此節點（組網內僅支援 IPv4）",
    ),
    "overlayHelpTailscale1": MessageLookupByLibrary.simpleMessage(
      "儲存後在「組網狀態」點選「連線」（auth-key 留空也可直接儲存）",
    ),
    "overlayHelpTailscale2": MessageLookupByLibrary.simpleMessage(
      "點選「登入」於瀏覽器完成授權；若開啟了裝置核准，還需在控制台核准",
    ),
    "overlayHelpTailscale3": MessageLookupByLibrary.simpleMessage(
      "連線成功後點選「新增分流規則」，將 Tailnet 網段指向此節點",
    ),
    "overlayHelpTitle": m84,
    "overlayHelpZerotier1": MessageLookupByLibrary.simpleMessage(
      "填入 16 位網路 ID 儲存後，在「組網狀態」點選「連線」",
    ),
    "overlayHelpZerotier2": MessageLookupByLibrary.simpleMessage(
      "私有網路需在 ZeroTier 控制台勾選核准顯示的本機 ID",
    ),
    "overlayHelpZerotier3": MessageLookupByLibrary.simpleMessage(
      "核准並連線後點選「新增分流規則」，將網路位址段指向此節點",
    ),
    "overlayIdle": MessageLookupByLibrary.simpleMessage("未啟動，首次使用時自動連線"),
    "overlayLogin": MessageLookupByLibrary.simpleMessage("登入"),
    "overlayNeedsApproval": MessageLookupByLibrary.simpleMessage("等待管理員核准"),
    "overlayNeedsLogin": MessageLookupByLibrary.simpleMessage("需要登入"),
    "overlayOffline": MessageLookupByLibrary.simpleMessage("離線"),
    "overlayOnline": MessageLookupByLibrary.simpleMessage("線上"),
    "overlayPeers": MessageLookupByLibrary.simpleMessage("對端裝置"),
    "overlayRelay": MessageLookupByLibrary.simpleMessage("中繼"),
    "overlayRoutes": MessageLookupByLibrary.simpleMessage("組網網段"),
    "overlayRoutingTip": MessageLookupByLibrary.simpleMessage(
      "存取組網內的裝置時，需新增規則將其位址指向此節點",
    ),
    "overlayRulesExist": MessageLookupByLibrary.simpleMessage("分流規則已存在"),
    "overlayStarting": MessageLookupByLibrary.simpleMessage("連線中"),
    "overlayStatus": MessageLookupByLibrary.simpleMessage("組網狀態"),
    "overlayUnloaded": MessageLookupByLibrary.simpleMessage("未載入，儲存並注入後生效"),
    "overlayUnsupported": MessageLookupByLibrary.simpleMessage("僅標準版支援"),
    "override": MessageLookupByLibrary.simpleMessage("覆寫"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("覆寫代理相關配置"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("覆蓋目標地址"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "使用嗅探結果覆蓋連線目標地址",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆寫 DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 DNS 選項",
    ),
    "overrideDnsInactive": MessageLookupByLibrary.simpleMessage(
      "託管模式或覆寫腳本開啟時，將使用自帶 DNS，以下覆寫選項不再生效",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "覆寫 Experimental",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋配置中的實驗性配置",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("覆寫 NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 NTP 選項",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("覆寫 Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 Sniffer 選項",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("覆蓋配置"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("覆寫 Tunnel"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 Tunnel 選項",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "權限被拒絕。沒有權限無法存取應用程式清單。",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "此功能需要存取已安裝應用程式清單的權限。是否授予此權限？",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("調色盤"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("解析純 IP 連線"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("解析純 IP 連線"),
    "password": MessageLookupByLibrary.simpleMessage("密碼"),
    "paste": MessageLookupByLibrary.simpleMessage("貼上"),
    "phosphorIcons": MessageLookupByLibrary.simpleMessage("Phosphor 圖示"),
    "phosphorIconsDesc": MessageLookupByLibrary.simpleMessage(
      "使用現代簡約的 Phosphor 圖示",
    ),
    "pianoWave": MessageLookupByLibrary.simpleMessage("琴鍵律動"),
    "pick": MessageLookupByLibrary.simpleMessage("選擇"),
    "pin": MessageLookupByLibrary.simpleMessage("置頂"),
    "pingTrace": MessageLookupByLibrary.simpleMessage("Ping 與追蹤"),
    "pingTraceDesc": MessageLookupByLibrary.simpleMessage("直連測試延遲、丟包與逐跳路徑"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("請綁定 WebDAV"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "請先關閉系統代理",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage("請先關閉虛擬網卡"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("請輸入腳本名稱"),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "請輸入管理員密碼",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("請上傳檔案"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "請上傳有效的二維碼",
    ),
    "port": MessageLookupByLibrary.simpleMessage("連接埠"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("請輸入不同的連接埠"),
    "portInUse": m85,
    "portTip": m86,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("流沙傾注"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage("玉漏凝光"),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("啟動開關"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("優先使用 DoH 的 HTTP/3"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("請按下按鍵"),
    "preview": MessageLookupByLibrary.simpleMessage("預覽"),
    "privacyDesc": MessageLookupByLibrary.simpleMessage(
      "Bettbox 不收集任何個人資料，你的所有資料均保存在本機。可能會存取的第三方服務如下",
    ),
    "privacyNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "透過公開的第三方免費介面，查詢目前 IP 的歸屬地和詳細資訊（服務可能變動，以實際請求為準）\n關閉方法：首頁選單 → 編輯，移除「網路檢測」即可",
    ),
    "privacyTitle": MessageLookupByLibrary.simpleMessage("隱私說明"),
    "privacyUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "使用官方 GitHub 開源儲存庫，且僅在服務啟動成功後進行檢查，無強制更新",
    ),
    "privateIp": MessageLookupByLibrary.simpleMessage("私有 / 區域網路 IP 位址"),
    "process": MessageLookupByLibrary.simpleMessage("進程"),
    "processPath": MessageLookupByLibrary.simpleMessage("處理程序路徑"),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("設定檔與規則"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("請輸入有效間隔時間格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("請輸入自動更新間隔時間"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "設定檔已經修改，是否關閉自動更新？",
    ),
    "profileImportFailed": m87,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入配置名稱",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage("設定檔解析錯誤"),
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage("網路配置切換"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入有效設定 URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入設定 URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "progress": MessageLookupByLibrary.simpleMessage("處理程序"),
    "project": MessageLookupByLibrary.simpleMessage("專案"),
    "providers": MessageLookupByLibrary.simpleMessage("提供者"),
    "providersCount": m88,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("省份 / 城市"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("代理節點"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("代理設定"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("代理鏈"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理群組"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("代理組"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("代理網域名稱伺服器"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析代理節點的網域"),
    "proxyPort": MessageLookupByLibrary.simpleMessage("代理連接埠"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("設定 Clash 監聽埠"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理提供者"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("代理集"),
    "pulse": MessageLookupByLibrary.simpleMessage("脈衝律動"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("矩陣脈動"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("怦然心動"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二維碼"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("掃描訂閱或節點二維碼"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("停用 QUIC 顯式壅塞通知"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "停用 QUIC 的顯式擁塞通知功能",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("停用 QUIC 通用分段卸載"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "停用 QUIC 的通用分段卸載功能",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUIC 連接埠嗅探"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("快速響應"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "網路變化或切換節點時主動斷開連線",
    ),
    "quickScore": MessageLookupByLibrary.simpleMessage("快速評分"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("彩虹"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("實時速度"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("可回收"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage("記錄延遲歷史"),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "在本機保存測速結果用於計算健康度，最多保留 7 天，關閉後刪除全部記錄",
    ),
    "recoveredProfiles": m89,
    "recoveredProfilesNoUrl": MessageLookupByLibrary.simpleMessage(
      "備份中不含設定檔連結，如需自動更新，請編輯設定檔補上連結",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("還原"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("還原所有資料"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage("已使用目前密碼解密還原"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("僅還原設定檔"),
    "recoverySkipInvalidProfiles": MessageLookupByLibrary.simpleMessage(
      "以下設定檔未通過校驗，確定後將略過它們並還原其餘資料：",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("還原策略"),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "保留本機已有的設定檔和腳本，按 ID 合併備份中的內容",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "清空本機的設定檔和腳本，完全替換為備份中的內容",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("相容"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("覆蓋"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("還原成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir 連接埠"),
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("重新整理應用程式清單"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "是否重新整理應用程式清單？",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("正規表示式"),
    "regenerate": MessageLookupByLibrary.simpleMessage("重新生成"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage("規則運算式格式錯誤"),
    "regionExample": MessageLookupByLibrary.simpleMessage("土耳其|Turkey|🇹🇷"),
    "regionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "「土耳其 01」「Turkey 02」都會歸入土耳其",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("地區分組"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "沒有符合節點的地區不會產生策略組，未符合任何地區的節點歸入「其他节点」",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("地區名稱"),
    "regionRule": MessageLookupByLibrary.simpleMessage(
      "多個關鍵詞用 | 分隔，不能用逗號，也支援規則運算式。不區分大小寫",
    ),
    "regionTip": MessageLookupByLibrary.simpleMessage(
      "名稱裡包含任意一個關鍵詞的節點，會歸入這個地區",
    ),
    "registerWarp": MessageLookupByLibrary.simpleMessage("WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "產生 Cloudflare WireGuard 落地節點",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage("WARP 註冊失敗"),
    "registerWarpTip": m90,
    "regularNode": MessageLookupByLibrary.simpleMessage("常規節點"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage("直接連線，加入所選代理群組即可"),
    "reject": MessageLookupByLibrary.simpleMessage("攔截"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("剩餘流量"),
    "remote": MessageLookupByLibrary.simpleMessage("遠端"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("備份資料到 WebDAV"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("遠端目標"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "透過 WebDAV 恢復資料",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("移除"),
    "rename": MessageLookupByLibrary.simpleMessage("重新命名"),
    "replace": MessageLookupByLibrary.simpleMessage("替換"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("全部替換"),
    "request": MessageLookupByLibrary.simpleMessage("請求"),
    "reset": MessageLookupByLibrary.simpleMessage("重設"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("重置圖示快取"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否重置本機圖示快取？這個操作是安全的，因為應用會再次從遠端連結自動取得。",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("確定要重設嗎？"),
    "resources": MessageLookupByLibrary.simpleMessage("外部資源"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("查看外部資源或規則集合"),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守規則"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage("DNS 連線跟隨 Rules"),
    "restart": MessageLookupByLibrary.simpleMessage("重啟"),
    "restartApp": MessageLookupByLibrary.simpleMessage("重啟軟件"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage("是否手動重啟內核？"),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("重啟內核"),
    "restartTip": MessageLookupByLibrary.simpleMessage("重啟 TUN 後生效"),
    "restore": MessageLookupByLibrary.simpleMessage("還原"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage("恢復內建版本"),
    "retry": MessageLookupByLibrary.simpleMessage("重試"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("右鍵點擊"),
    "ring": MessageLookupByLibrary.simpleMessage("光環流轉"),
    "ripple": MessageLookupByLibrary.simpleMessage("水波蕩漾"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("單圓自轉"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("靈板翻轉"),
    "routeAddCount": m91,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("開發工具"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("金融支付"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("遊戲"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("社交通訊"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("串流媒體"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("科技平台"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage("名稱不能包含逗號或換行"),
    "routeRemoveCount": m92,
    "routeTarget": MessageLookupByLibrary.simpleMessage("預設出口"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("代理鏈"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage("已檢查的規則"),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "routeTraceDnsBy": m93,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage("目標本身是 IP，無需解析"),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "比對過程中無需解析 IP",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("最終出站"),
    "routeTraceHostsHit": m94,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("目標"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage("直連模式：所有流量直連"),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "全域模式：所有流量走 GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage("沒有規則命中，以直連處理"),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("規則比對"),
    "routeTraceRulesSummary": m95,
    "routeTraceRulesTotal": m96,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage("目標不存在，略過"),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage("PASS 略過"),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage("不支援 UDP，略過"),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage("代理未啟動，無法模擬核心路由"),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("觸發解析"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage("僅顯示前 3000 條"),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "該出站不支援 UDP",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage("檢視已檢查的規則"),
    "rule": MessageLookupByLibrary.simpleMessage("規則"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("規則已新增"),
    "ruleCount": m97,
    "ruleCountIncluded": m98,
    "ruleHits": MessageLookupByLibrary.simpleMessage("規則命中"),
    "ruleLinesIgnored": m99,
    "ruleProviders": MessageLookupByLibrary.simpleMessage("規則提供者"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("規則集"),
    "ruleScope": MessageLookupByLibrary.simpleMessage("生效範圍"),
    "ruleSets": MessageLookupByLibrary.simpleMessage("規則集"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("分組排序"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("規則目標"),
    "ruleTypeDesc": m100,
    "ruleTypeName": m101,
    "rulesCount": MessageLookupByLibrary.simpleMessage("路由規則"),
    "runTime": MessageLookupByLibrary.simpleMessage("啟動時間"),
    "runningMode": MessageLookupByLibrary.simpleMessage("運行模式"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("執行時配置"),
    "save": MessageLookupByLibrary.simpleMessage("儲存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("是否儲存更改？"),
    "saveImage": MessageLookupByLibrary.simpleMessage("儲存圖片"),
    "saveTip": MessageLookupByLibrary.simpleMessage("確定要儲存嗎？"),
    "scopeGlobal": MessageLookupByLibrary.simpleMessage("所有配置"),
    "scopeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "在所有配置中生效，不受「啟用覆寫」影響。MATCH 表示跟隨目前訂閱的預設出口",
    ),
    "scopeManaged": MessageLookupByLibrary.simpleMessage("託管配置"),
    "scopeManagedDesc": MessageLookupByLibrary.simpleMessage("在所有託管模式的配置中生效"),
    "scopeProfile": MessageLookupByLibrary.simpleMessage("目前配置"),
    "scopeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "只在目前配置生效，需要開啟「啟用覆寫」",
    ),
    "scoredCount": m102,
    "script": MessageLookupByLibrary.simpleMessage("覆寫腳本"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage("配置 JavaScript 覆寫腳本"),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("其他設定"),
    "search": MessageLookupByLibrary.simpleMessage("搜尋"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("搜尋圖示"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("搜尋規則集"),
    "searchServices": MessageLookupByLibrary.simpleMessage("搜尋服務名稱"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secretCopied": MessageLookupByLibrary.simpleMessage("密碼已複製到剪貼簿"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全選"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage("選擇備份版本"),
    "selectIcon": MessageLookupByLibrary.simpleMessage("選擇圖示"),
    "selected": MessageLookupByLibrary.simpleMessage("已選擇"),
    "selectedCountTitle": m103,
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage("傳送 HWID"),
    "serviceReady": MessageLookupByLibrary.simpleMessage("服務已就緒"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("服務正在執行中"),
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "無法授予檔案能力，已回退到 setuid",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "未安裝 setcap，已回退到 setuid",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "share": MessageLookupByLibrary.simpleMessage("分享"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("共享位址"),
    "show": MessageLookupByLibrary.simpleMessage("顯示"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("顯示隱藏策略"),
    "showMenu": MessageLookupByLibrary.simpleMessage("打開選單"),
    "showPanel": MessageLookupByLibrary.simpleMessage("顯示視窗"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("連動開關"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage("首頁顯示獨立的開關按鈕"),
    "shrink": MessageLookupByLibrary.simpleMessage("緊湊"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("懸浮面板"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("觸發延遲"),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage("顯示側邊欄懸浮卡片設定"),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("顯示入口"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "僅在非「更多」頁面展示",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("靜默啟動"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage("不打開軟體直接在背景啟動"),
    "singleNode": MessageLookupByLibrary.simpleMessage("單節點"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("跳過憑證驗證"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("跳過網域"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("跳過目標 IP"),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("跳過本機驗證"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage("允許本機免密存取代理"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("跳過來源 IP"),
    "slow": MessageLookupByLibrary.simpleMessage("慢"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("智慧啟停"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage("連線指定網路後停止代理服務"),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "智慧啟停服務執行中",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("智慧延遲"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "仅在網路成功連線以後啟動",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("按網路標識記錄"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將根據目前網路類型分離記錄，以實現更精準的智能接管邏輯",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage("切換靈敏度"),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("積極"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "更快切換到表現更好的節點",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("均衡"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "在穩定和速度之間取得平衡",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("懶惰"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "在目前節點明顯變差時切換",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("智能接管模式"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將使用智能計算的健康度接管內核 url-test 切換邏輯",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("嗅探網域"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("每行一個地址"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("修改網域嗅探配置"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("每行一個網域"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("連接埠"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "例如: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("狀態"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage("開啟嗅探服務設定"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks 連接埠"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("來源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("來源 IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊代理"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊規則"),
    "speedTest": MessageLookupByLibrary.simpleMessage("網速測試"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("重新測速"),
    "speedTestAverage": MessageLookupByLibrary.simpleMessage("均值"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage("更換出站"),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "確定清空全部測速記錄？",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("連線中"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("連線方式"),
    "speedTestConnectionsDesc": m104,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage("未啟動 · 直連測速"),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "測速伺服器由網路上公開的第三方提供，特別感謝 Apple、Cloudflare 以及 Speedtest by Ookla。",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("已用流量"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("測試時長"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage("測速服務不可用"),
    "speedTestErrorBlockedDesc": m105,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "請檢查出站是否可用後重試",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage("測速請求被規則攔截"),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "目前規則將測速網域指向了 REJECT，可更換出站後重試",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage("連線測速服務逾時"),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法連線測速服務",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("出站節點"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("跟隨規則"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("測速記錄"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage("暫無測速記錄"),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "保留 14 天",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("抖動"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage("負載延遲"),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("手動指定"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "目前正在使用行動數據，一次測速可能消耗數百 MB 流量，是否繼續？",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("多執行緒"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("出站"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("丟包"),
    "speedTestPeak": MessageLookupByLibrary.simpleMessage("峰值"),
    "speedTestPickNode": MessageLookupByLibrary.simpleMessage("指定節點"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage("正在探測出站…"),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("協定"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 基於 QUIC (UDP)，不可用時依次回退到 HTTP/2、（HTTP/2 不可用時）HTTP/1.1",
    ),
    "speedTestProtocolFallback": m106,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("網路品質"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("準備就緒"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("即時速率"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("響應性"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("路由規則"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("測速伺服器"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "自動選擇 Speedtest 伺服器",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("測速設定"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("單執行緒"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("開始測速"),
    "speedTestStreams": m107,
    "speedTestSwitchProvider": m108,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "使用系統 DNS 解析",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後，強制使用系統 DNS 來解析選中的測速伺服器，當需要特殊直連測試時，這會比較有用",
    ),
    "spikeRate": MessageLookupByLibrary.simpleMessage("高延遲佔比"),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("圓盤翻轉"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("流光旋繞"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("方圓化境"),
    "stability": MessageLookupByLibrary.simpleMessage("健康度"),
    "stabilityAvailabilityNote": m109,
    "stabilityGrade": m110,
    "stabilityNoRankHint": MessageLookupByLibrary.simpleMessage(
      "繼續測速後顯示評分與組內排名",
    ),
    "stabilityPendingHint": m111,
    "stabilityRank": m112,
    "stabilityScore": MessageLookupByLibrary.simpleMessage("穩定性評分"),
    "stabilityVariationNote": m113,
    "stackMode": MessageLookupByLibrary.simpleMessage("堆疊模式"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "start": MessageLookupByLibrary.simpleMessage("啟動"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage("關閉時文字"),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("開啟時文字"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("描邊"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage("個人化顯示"),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("樣式"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("淡色"),
    "startTest": MessageLookupByLibrary.simpleMessage("延遲測試"),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在啟動"),
    "startup": MessageLookupByLibrary.simpleMessage("啟動"),
    "status": MessageLookupByLibrary.simpleMessage("狀態"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("關閉後將使用系統 DNS"),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止"),
    "storeFix": MessageLookupByLibrary.simpleMessage("商店修復"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "修復 Google Play 商店下載異常",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("嚴格路由"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage("使用 TUN 嚴格路由模式"),
    "style": MessageLookupByLibrary.simpleMessage("風格"),
    "subRule": MessageLookupByLibrary.simpleMessage("子規則"),
    "subdomains": MessageLookupByLibrary.simpleMessage("子網域"),
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "success": MessageLookupByLibrary.simpleMessage("Success"),
    "supportedFormats": MessageLookupByLibrary.simpleMessage("支援格式"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("開關"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "syncAll": MessageLookupByLibrary.simpleMessage("全部同步"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage("同步動畫到其他頁面"),
    "syncFailed": MessageLookupByLibrary.simpleMessage("同步失敗"),
    "system": MessageLookupByLibrary.simpleMessage("系統"),
    "systemApp": MessageLookupByLibrary.simpleMessage("系統應用程式"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("系統字體"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系統代理"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("設定系統代理"),
    "tab": MessageLookupByLibrary.simpleMessage("分頁"),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage(
      "加入 Tailnet，儲存後在狀態卡片中登入",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP 並發"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("開啟後允許 TCP 併發連接"),
    "testFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "testInterval": MessageLookupByLibrary.simpleMessage("測速間隔"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage("自動測速策略組的測速間隔"),
    "testTolerance": MessageLookupByLibrary.simpleMessage("延遲容差"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage("調整自動測試組的切換容差"),
    "testUrl": MessageLookupByLibrary.simpleMessage("測試連結"),
    "testing": MessageLookupByLibrary.simpleMessage("檢測中"),
    "textScale": MessageLookupByLibrary.simpleMessage("文字縮放"),
    "theme": MessageLookupByLibrary.simpleMessage("主題"),
    "themeColor": MessageLookupByLibrary.simpleMessage("主題色彩"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("設定主題色彩相關"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主題模式"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("本月"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("本週"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("靈珠躍動"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("三列"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("三星舒合"),
    "tight": MessageLookupByLibrary.simpleMessage("緊湊"),
    "time": MessageLookupByLibrary.simpleMessage("時間"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("太長了，最多支援 20 個字元"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS 連接埠嗅探"),
    "today": MessageLookupByLibrary.simpleMessage("今日"),
    "toggle": MessageLookupByLibrary.simpleMessage("切換"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("調性點綴"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("最多允許 5 個規則"),
    "toolConnectivityDesc": MessageLookupByLibrary.simpleMessage(
      "檢測常用服務可用性，支援依節點批次檢測",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("清空歷史"),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage("測量下載、上傳速度與網路延遲"),
    "toolbox": MessageLookupByLibrary.simpleMessage("工具箱"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage("網路診斷調試與實用工具"),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "點擊卡片可切換大小形態，長按拖曳調整位置",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "點擊卡片可切換大小形態，拖曳調整位置",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage("選中卡片後按確認鍵切換大小"),
    "tools": MessageLookupByLibrary.simpleMessage("更多"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("傳輸總量"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy 連接埠"),
    "traceroute": MessageLookupByLibrary.simpleMessage("路由追蹤"),
    "tracerouteContinuous": MessageLookupByLibrary.simpleMessage("持續"),
    "tracerouteDone": MessageLookupByLibrary.simpleMessage("追蹤完成"),
    "tracerouteHops": MessageLookupByLibrary.simpleMessage("跳數"),
    "tracerouteNoReply": MessageLookupByLibrary.simpleMessage("無回應"),
    "tracerouteNotReached": MessageLookupByLibrary.simpleMessage("未到達目標"),
    "traceroutePrivate": MessageLookupByLibrary.simpleMessage("私有位址"),
    "tracerouteQuick": MessageLookupByLibrary.simpleMessage("快速"),
    "tracerouteReached": m114,
    "tracerouteReady": MessageLookupByLibrary.simpleMessage("輸入目標後開始追蹤"),
    "tracerouteResult": MessageLookupByLibrary.simpleMessage("追蹤結果"),
    "tracerouteRound": m115,
    "tracerouteRounds": MessageLookupByLibrary.simpleMessage("輪數"),
    "tracerouteRunning": MessageLookupByLibrary.simpleMessage("正在追蹤"),
    "tracerouteShort": MessageLookupByLibrary.simpleMessage("路由追蹤"),
    "tracerouteStandard": MessageLookupByLibrary.simpleMessage("標準"),
    "tracerouteStart": MessageLookupByLibrary.simpleMessage("開始追蹤"),
    "tracerouteTip": MessageLookupByLibrary.simpleMessage(
      "路由追蹤不經過代理，直接從本機網卡送出 ICMP 封包，顯示本地網路到目標的真實路徑。無回應的跳通常是路由器不回覆探測，不代表封包遺失",
    ),
    "trafficDailyAvg": MessageLookupByLibrary.simpleMessage("日均"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("排行"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "確定清除全部流量統計資料嗎？",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage("按日、週、月查看流量具體去向"),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("記錄明細"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "記錄網域、進程、節點和規則的去向，關閉後只記錄總量",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "預設關閉，開啟後開始記錄，資料只儲存在本機",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage("啟用流量統計"),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage("資料保留"),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage("顯示網站圖示"),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "優先從對應網站取得圖示，網站沒有清晰圖示時改用 Google 圖示服務，並快取到本機",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("趨勢"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量統計"),
    "trafficViewDay": MessageLookupByLibrary.simpleMessage("查看當日"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("托盤點擊行為"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("托盤增強"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "在系統托盤區菜單中控制代理組",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("托盤反轉"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "針對目前托盤圖示顏色取反設定",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage("請嘗試手動重新整理"),
    "tun": MessageLookupByLibrary.simpleMessage("虛擬網卡"),
    "tunDesc": MessageLookupByLibrary.simpleMessage("使用 TUN 接管設備流量"),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "啟用 TUN 虛擬網卡功能需要管理員或 Root 權限",
    ),
    "tunForwardingConflict": m116,
    "tunStartFailed": m117,
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage("TUN 虛擬網卡位址"),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("監聽地址"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "例如: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("使用流量轉發隧道"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("轉發清單"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("網路協定"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("例如: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("代理名稱"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("例如: proxy (可選)"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("目標地址"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "例如: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("掃碼 / 局域網導入"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "手機掃碼或局域網推送設定檔至電視",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage("也可在手機瀏覽器中直接輸入："),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "未檢測到可用的局域網，請檢查 Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "確保手機與 TV 連接在同一 Wi-Fi 局域網",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage("使用支援的相機或瀏覽器以掃描二維碼"),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage("在網頁中粘貼訂閱連結或上傳設定檔並推送"),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage("設定檔推送成功，正在導入..."),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage("等待手機推送設定檔中..."),
    "twoColumns": MessageLookupByLibrary.simpleMessage("兩列"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "無法更新目前的設定檔",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("未授權"),
    "undo": MessageLookupByLibrary.simpleMessage("復原"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("統一延遲"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage("去除交握解析等額外延遲"),
    "unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("解除鎖定"),
    "unlocked": MessageLookupByLibrary.simpleMessage("已完成"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "unpin": MessageLookupByLibrary.simpleMessage("取消置頂"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage("更新下載失敗"),
    "updateDownloaded": MessageLookupByLibrary.simpleMessage("新版本已下載完成"),
    "updateDownloading": MessageLookupByLibrary.simpleMessage("新版本正在下載中"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage("更新安裝失敗"),
    "updateReadyAppTip": m118,
    "updateTime": MessageLookupByLibrary.simpleMessage("更新時間"),
    "updateTip": MessageLookupByLibrary.simpleMessage("升級提示"),
    "upload": MessageLookupByLibrary.simpleMessage("上傳"),
    "uriShareUnsupported": MessageLookupByLibrary.simpleMessage(
      "該節點暫不支援 URI 分享",
    ),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("透過 URL 獲取設定檔"),
    "urlTip": m119,
    "usageStyle": MessageLookupByLibrary.simpleMessage("用量樣式"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("條形"),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage("同心環"),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("圓環"),
    "usageStyleSingle": MessageLookupByLibrary.simpleMessage("單行"),
    "useCustomUa": MessageLookupByLibrary.simpleMessage("使用指定 UA"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage("按配置指定腳本"),
    "useHosts": MessageLookupByLibrary.simpleMessage("使用 Hosts"),
    "useHttpsLink": MessageLookupByLibrary.simpleMessage("使用 HTTPS 連結"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系統 Hosts"),
    "userAuth": MessageLookupByLibrary.simpleMessage("用戶驗證"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage("未設定驗證用戶，局域網連線無需憑據"),
    "username": MessageLookupByLibrary.simpleMessage("使用者名稱"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "使用者名稱不能包含冒號",
    ),
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("活力"),
    "view": MessageLookupByLibrary.simpleMessage("查看"),
    "viewChangelog": MessageLookupByLibrary.simpleMessage("查看更新日誌"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("檢視詳細 IP 資料"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("修改VPN相關設定"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "透過 VpnService 自動路由系統流量",
    ),
    "vpnRouteTip": MessageLookupByLibrary.simpleMessage(
      "注意：在Android上，此清單中的IP段清單會經過VPN Service，其餘網段則會自動繞過",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage("VPN 啟動失敗，請稍後再試"),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "為 VpnService 附加 HTTP 代理",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("重啟 VPN 後生效"),
    "wakelock": MessageLookupByLibrary.simpleMessage("亮螢幕鎖"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "本功能不需要任何特殊權限，因為它僅啟用螢幕喚醒鎖，而不是任何 CPU 喚醒鎖，應用會在後台保持必要的活躍，且螢幕不會自動熄滅，這在一些場景下會很有用",
    ),
    "wallpaper": MessageLookupByLibrary.simpleMessage("個性背景"),
    "wallpaperAdjust": MessageLookupByLibrary.simpleMessage("畫面調節"),
    "wallpaperBlur": MessageLookupByLibrary.simpleMessage("模糊"),
    "wallpaperCards": MessageLookupByLibrary.simpleMessage("卡片"),
    "wallpaperClear": MessageLookupByLibrary.simpleMessage("清晰"),
    "wallpaperDecodeFailed": MessageLookupByLibrary.simpleMessage("無法讀取這張圖片"),
    "wallpaperDesc": MessageLookupByLibrary.simpleMessage("自訂應用程式的背景與桌布"),
    "wallpaperEditor": MessageLookupByLibrary.simpleMessage("編輯器"),
    "wallpaperEffect": MessageLookupByLibrary.simpleMessage("效果"),
    "wallpaperEmpty": MessageLookupByLibrary.simpleMessage("未設定桌布"),
    "wallpaperFade": MessageLookupByLibrary.simpleMessage("桌布遮罩"),
    "wallpaperFadeOut": MessageLookupByLibrary.simpleMessage("淡出"),
    "wallpaperFocus": MessageLookupByLibrary.simpleMessage("取景"),
    "wallpaperFocusDesc": MessageLookupByLibrary.simpleMessage("拖曳選框調整取景"),
    "wallpaperFollow": MessageLookupByLibrary.simpleMessage("跟隨卡片"),
    "wallpaperGallery": MessageLookupByLibrary.simpleMessage("圖庫"),
    "wallpaperImages": MessageLookupByLibrary.simpleMessage("圖片"),
    "wallpaperLegible": MessageLookupByLibrary.simpleMessage("自適應底色"),
    "wallpaperLegibleDesc": MessageLookupByLibrary.simpleMessage(
      "根據桌布顏色自動調整底色",
    ),
    "wallpaperMuted": MessageLookupByLibrary.simpleMessage("柔和"),
    "wallpaperNavBar": MessageLookupByLibrary.simpleMessage("底部導覽列"),
    "wallpaperOpacity": MessageLookupByLibrary.simpleMessage("不透明度"),
    "wallpaperOriginal": MessageLookupByLibrary.simpleMessage("原圖"),
    "wallpaperPages": MessageLookupByLibrary.simpleMessage("套用範圍"),
    "wallpaperPick": MessageLookupByLibrary.simpleMessage("選擇圖片"),
    "wallpaperProfilePages": MessageLookupByLibrary.simpleMessage("配置頁子頁面"),
    "wallpaperProxyPages": MessageLookupByLibrary.simpleMessage("代理頁子頁面"),
    "wallpaperRemove": MessageLookupByLibrary.simpleMessage("移除桌布"),
    "wallpaperSeparate": MessageLookupByLibrary.simpleMessage("獨立儲存個性設定"),
    "wallpaperSeparateDesc": MessageLookupByLibrary.simpleMessage(
      "單獨記憶每張桌布的調整與效果",
    ),
    "wallpaperSettingPages": MessageLookupByLibrary.simpleMessage("應用程式設定"),
    "wallpaperShownPages": MessageLookupByLibrary.simpleMessage("顯示頁面"),
    "wallpaperSidebar": MessageLookupByLibrary.simpleMessage("側欄"),
    "wallpaperSidebarCard": MessageLookupByLibrary.simpleMessage("懸浮卡片"),
    "wallpaperSidebarFade": MessageLookupByLibrary.simpleMessage("柔霧"),
    "wallpaperSidebarStyle": MessageLookupByLibrary.simpleMessage("側欄樣式"),
    "wallpaperSidebarTitleBar": MessageLookupByLibrary.simpleMessage("側欄和標題列"),
    "wallpaperTitleFade": MessageLookupByLibrary.simpleMessage("頂部遮罩"),
    "wallpaperTooLarge": MessageLookupByLibrary.simpleMessage(
      "圖片太大，請換一張 5000 萬像素以內的圖片或 JPEG",
    ),
    "wallpaperToolPages": MessageLookupByLibrary.simpleMessage("工具箱子頁面"),
    "wallpaperTop": MessageLookupByLibrary.simpleMessage("頂部"),
    "wallpaperVeil": MessageLookupByLibrary.simpleMessage("頁面遮罩"),
    "wallpaperVeilDesc": MessageLookupByLibrary.simpleMessage("增強內容頁面的可讀性"),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("雙角巡遊"),
    "wave": MessageLookupByLibrary.simpleMessage("波浪起伏"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("波瀾疊轉"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV 設定"),
    "webDAVTip": m120,
    "whitelist": MessageLookupByLibrary.simpleMessage("白名單"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("白名單模式"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("寫入系統"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("需要管理員權限"),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "檔案系統不支援檔案能力（xattr），已回退到 setuid",
    ),
    "years": m121,
    "zerotierDesc": MessageLookupByLibrary.simpleMessage(
      "填寫網路 ID 加入 ZeroTier 網路",
    ),
  };
}
