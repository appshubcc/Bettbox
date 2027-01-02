// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ja locale. All the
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
  String get localeName => 'ja';

  static String m0(count, skipped) => "${count} 件を追加、既存の ${skipped} 件はスキップ";

  static String m1(count) => "${count} 件を追加";

  static String m2(log) => "Bettbox(Mihomo)のログを分析:${log}";

  static String m3(error) => "自動バックアップに失敗しました：${error}";

  static String m4(minutes) => "更新間隔は ${minutes} 分以上にしてください";

  static String m5(count) => "${count} 件失敗";

  static String m6(message) => "前回の生成に失敗：${message}";

  static String m7(count) => "統合できるサブスクリプションは最大 ${count} 個です";

  static String m8(count) => "${count} ノード";

  static String m9(proxies, duplicates, time) =>
      "${proxies} ノード · 重複 ${duplicates} 件を削除 · ${time}";

  static String m10(count) => "${count} 個のプロファイルを統合";

  static String m11(value) => "平均 ${value}";

  static String m12(count) => "${Intl.plural(count, other: '日')}";

  static String m13(mode) =>
      "${Intl.select(mode, {'bars': '棒', 'other': '点'})}";

  static String m14(count, start, end) => "${count} 回 · ${start} – ${end}";

  static String m15(size, count) => "使用容量 ${size} · 現在のプロファイル ${count} 件";

  static String m16(count) => "選択した ${count} 件を削除しますか？";

  static String m17(count) => "含まれる ${count} 個のノードも削除されます";

  static String m18(label) =>
      "このプロファイルは「${label}」に統合されています。削除すると統合サブスクリプションから外れます。";

  static String m19(label) => "選択した ${label} を削除しますか？";

  static String m20(count) => "関連する ${count} 件のルーティングルールも削除されます";

  static String m21(label) => "選択した ${label} を削除しますか？";

  static String m22(range) => "仮想アドレス ${range}";

  static String m23(domains) => "${domains} は常に使用";

  static String m24(code) => "結果が ${code} 以外のとき採用";

  static String m25(cidr) => "結果が ${cidr} 内のとき採用";

  static String m26(count) => "ブラックリスト ${count} 件";

  static String m27(count) => "ルール ${count} 件";

  static String m28(count) => "ホワイトリスト ${count} 件";

  static String m29(ips) => "接続は Hosts のアドレス ${ips} を直接使用";

  static String m30(domain) => "${domain} にマッピング";

  static String m31(count) => "ほか ${count} 件";

  static String m32(match) => "${match} に一致";

  static String m33(reason) => "Fake-IP · ${reason}：実 IP を返します";

  static String m34(reason, range) =>
      "Fake-IP · ${reason}：${range} の仮想アドレスを返します";

  static String m35(ips) => "Hosts に一致：${ips} を返します";

  static String m36(outbound) => "最終出口は「${outbound}」、ノードがドメインを解決";

  static String m37(outbound) => "最終出口は「${outbound}」、ノードは Hosts のアドレスに直接接続";

  static String m38(index) => "${index} 番目";

  static String m39(label) => "${label} は必須項目です";

  static String m40(label) => "${label} はすでに存在します";

  static String m41(name) => "前置 ${name} が存在しないため直接接続します";

  static String m42(name) => "${name} について";

  static String m43(count) => "${Intl.plural(count, other: '${count} 回')}";

  static String m44(count) => "${Intl.plural(count, other: '時間')}";

  static String m45(count) => "${count} 個のアイコン";

  static String m46(inbound, user) => "${inbound}（ユーザー ${user}）";

  static String m47(value) => "有効な IP またはサブネットではありません：${value}";

  static String m48(score) =>
      "Scamalytics はこの IP の Web トラフィックを直接観測しています。スコア ${score} は、そのうち不正が疑われるトラフィックの割合を示します。";

  static String m49(score, isp) =>
      "Scamalytics はこの IP の Web トラフィックを直接観測できません。スコア ${score} は ${isp} が運用する IP 全体のリスクから推定されています。";

  static String m50(code) => "サーバーがテストを拒否しました（エラー ${code}）";

  static String m51(lost, total) => "${lost}/${total} パケット";

  static String m52(name) => "スキャン済み：${name}";

  static String m53(value) => "${value} 秒";

  static String m54(port) => "ポート ${port} で待機中";

  static String m55(count) => "${count} ストリーム";

  static String m56(count) => "${count}";

  static String m57(count) => "${count} バイト";

  static String m58(address) => "${address} から";

  static String m59(count) => "最新 ${count} 件のみ表示。結果をコピーすると全件を確認できます";

  static String m60(min, avg, max, jitter) =>
      "往復時間：最短 ${min} / 平均 ${avg} / 最長 ${max} / ジッター ${jitter} ms";

  static String m61(target) => "${target} の Ping 統計";

  static String m62(sent, received, lost, loss) =>
      "送信 ${sent}、受信 ${received}、損失 ${lost}（${loss}% 損失）";

  static String m63(level) => "${level}モードはネットワークのデバッグ向けです。普段はオフにすることをおすすめします";

  static String m64(enabled, total) => "${total} 件中 ${enabled} 件が有効";

  static String m65(done, total, unlocked) =>
      "${done}/${total} 検査済み · 利用可 ${unlocked}";

  static String m66(value) => "中央 ${value}ms";

  static String m67(size) => "${size} を解放しました";

  static String m68(index) => "統合サブスクリプション${index}";

  static String m69(count) => "${Intl.plural(count, other: '分')}";

  static String m70(count) => "${Intl.plural(count, other: 'ヶ月')}";

  static String m71(count) => "${count} 件";

  static String m72(ip) => "${ip} で一致";

  static String m73(count) => "新しいログ ${count} 件";

  static String m74(count) => "無効なノード ${count} 個をスキップしました";

  static String m75(scheme) => "${scheme}:// リンクはまだサポートされていません";

  static String m76(name) => "現在のコアは ${name} に対応していません";

  static String m77(prefix) => "ノードの接頭辞：${prefix}";

  static String m78(count, label) => "「${label}」にノードを ${count} 個追加しました";

  static String m79(label) => "${label} はありません";

  static String m80(min, max) => "${min}～${max} の整数を入力してください";

  static String m81(label) => "${label} は数値である必要があります";

  static String m82(label) => "${label} のみ表示";

  static String m83(name) => "${name}を開く";

  static String m84(name) => "${name} の使い方";

  static String m85(port) =>
      "ポート ${port} は既に使用されています。ポートを変更するか、使用中の他のアプリを終了してください";

  static String m86(label) => "${label} は1024〜49151の範囲で指定してください（0で無効）";

  static String m87(statusCode) =>
      "プロファイルのインポートに失敗しました。通信状態を確認するかURLをリセットしてください ( HTTPエラーコード: ${statusCode} )";

  static String m88(count) => "${count} 件のプロバイダー";

  static String m89(count) => "${count} 件のプロファイルを復元しました";

  static String m90(terms) =>
      "Cloudflare に新しい WARP デバイスを登録します。続行すると${terms}に同意したものとみなされます。";

  static String m91(count) => "${count} 件を追加";

  static String m92(count) => "${count} 件を削除";

  static String m93(index, time) => "ルール #${index} で解決 · ${time} ms";

  static String m94(ips) => "Hosts に一致: ${ips}";

  static String m95(total, index) => "全 ${total} 件中 #${index} に一致";

  static String m96(total) => "全 ${total} 件のルール";

  static String m97(count) => "${count} 件のルール";

  static String m98(count, group) => "${count} 件のルール、${group} グループに含まれています";

  static String m99(count) => "${count} 行を無視：未対応のタイプ、またはルールセットがありません";

  static String m100(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': 'ドメインとそのすべてのサブドメインに一致。例：google.com は www.google.com にも一致', 'DOMAIN': '完全に同じドメインのみ一致。例：google.com は www.google.com に一致しない', 'DOMAIN_KEYWORD': 'キーワードを含むドメインに一致。例：google', 'DOMAIN_WILDCARD': 'ワイルドカードでドメインに一致。* は任意の文字列、? は 1 文字。例：*.google.com', 'DOMAIN_REGEX': '正規表現でドメインに一致', 'GEOSITE': 'GeoSite データベースのドメインカテゴリに一致。例：google、cn', 'IP_CIDR': '宛先 IP の範囲に一致。例：192.168.1.0/24。単一 IP は /32、IPv6 は /128', 'IP_SUFFIX': '末尾のビットが同じ IP に一致。例：8.8.8.8/24 は末尾 24 ビットを比較', 'IP_ASN': '宛先 IP の AS 番号に一致。例：13335', 'GEOIP': '宛先 IP の国・地域コードに一致。例：CN', 'SRC_IP_CIDR': '接続の送信元 IP の範囲に一致。例：192.168.1.0/24', 'SRC_IP_SUFFIX': '末尾のビットが同じ送信元 IP に一致', 'SRC_IP_ASN': '送信元 IP の AS 番号に一致', 'SRC_GEOIP': '送信元 IP の国・地域コードに一致', 'PROCESS_NAME': 'プロセス名で一致。Android ではアプリのパッケージ名', 'PROCESS_NAME_WILDCARD': 'ワイルドカードでプロセス名に一致。* は任意の文字列、? は 1 文字', 'PROCESS_NAME_REGEX': '正規表現でプロセス名に一致', 'PROCESS_PATH': 'プロセス実行ファイルのフルパスで一致', 'PROCESS_PATH_WILDCARD': 'ワイルドカードでプロセスパスに一致。* は任意の文字列、? は 1 文字', 'PROCESS_PATH_REGEX': '正規表現でプロセスパスに一致', 'UID': 'プロセスの Linux ユーザー ID で一致。範囲指定可。例：1000-1999', 'DST_PORT': '宛先ポートに一致。複数は / で区切り、範囲は -。例：80/443/8000-9000', 'SRC_PORT': '送信元ポートに一致。複数は / で区切り、範囲は -', 'NETWORK': 'トランスポートプロトコルに一致。tcp または udp', 'IN_PORT': 'ローカルのインバウンド待ち受けポートに一致', 'IN_TYPE': 'インバウンド種別に一致。例：HTTP、SOCKS5、TUN。複数は / で区切り', 'IN_NAME': 'インバウンドリスナー名に一致。複数は / で区切り', 'IN_USER': 'インバウンド認証のユーザー名に一致。複数は / で区切り', 'DSCP': 'IP ヘッダーの DSCP マークに一致。範囲は 0〜63', 'RULE_SET': 'ルールプロバイダーの内容に一致', 'AND': 'すべてのサブ条件を満たすと一致。例：((DOMAIN,baidu.com),(NETWORK,UDP))', 'OR': 'いずれかのサブ条件を満たすと一致。例：((NETWORK,UDP),(DST-PORT,443))', 'NOT': 'サブ条件を満たさないと一致。例：((DOMAIN,baidu.com))', 'SUB_RULE': '条件を満たすと選択したサブルールで照合を続行。例：(NETWORK,TCP)', 'MATCH': 'すべての通信に一致。以降のルールは適用されない', 'other': '${type}'})}";

  static String m101(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': 'ドメインサフィックス', 'DOMAIN': '完全一致ドメイン', 'DOMAIN_KEYWORD': 'ドメインキーワード', 'DOMAIN_WILDCARD': 'ドメインワイルドカード', 'DOMAIN_REGEX': 'ドメイン正規表現', 'GEOSITE': 'GeoSite', 'IP_CIDR': 'IP 範囲', 'IP_SUFFIX': 'IP サフィックス', 'IP_ASN': 'IP ASN', 'GEOIP': 'GeoIP', 'SRC_IP_CIDR': '送信元 IP 範囲', 'SRC_IP_SUFFIX': '送信元 IP サフィックス', 'SRC_IP_ASN': '送信元 IP ASN', 'SRC_GEOIP': '送信元 GeoIP', 'PROCESS_NAME': 'プロセス名', 'PROCESS_NAME_WILDCARD': 'プロセス名ワイルドカード', 'PROCESS_NAME_REGEX': 'プロセス名正規表現', 'PROCESS_PATH': 'プロセスパス', 'PROCESS_PATH_WILDCARD': 'プロセスパスワイルドカード', 'PROCESS_PATH_REGEX': 'プロセスパス正規表現', 'UID': 'ユーザー ID', 'DST_PORT': '宛先ポート', 'SRC_PORT': '送信元ポート', 'NETWORK': 'ネットワーク種別', 'IN_PORT': 'インバウンドポート', 'IN_TYPE': 'インバウンド種別', 'IN_NAME': 'インバウンド名', 'IN_USER': 'インバウンドユーザー', 'DSCP': 'DSCP', 'RULE_SET': 'ルールセット', 'AND': '論理 AND', 'OR': '論理 OR', 'NOT': '論理 NOT', 'SUB_RULE': 'サブルール', 'MATCH': 'すべてに一致', 'other': '${type}'})}";

  static String m102(count, total) => "評価済み ${count} / ${total}";

  static String m103(count) => "${count} 件選択中";

  static String m104(count) => "マルチは ${count} 本の並列接続で帯域を使い切ります";

  static String m105(provider) =>
      "アウトバウンドが ${provider} の速度テストをブロックしている可能性があります。測定元またはアウトバウンドを変更してください。";

  static String m106(protocol, fallback) =>
      "${protocol} が利用できないため ${fallback} に切り替えました";

  static String m107(count) => "${count} 接続";

  static String m108(provider) => "${provider} に切り替え";

  static String m109(kind) =>
      "${Intl.select(kind, {'high': '失敗少', 'low': '時々失敗', 'other': '失敗多'})}";

  static String m110(grade) =>
      "${Intl.select(grade, {'excellent': '優秀', 'good': '良好', 'fair': '普通', 'poor': '不安定', 'other': '不足'})}";

  static String m111(count) => "${Intl.plural(count, other: 'あと ${count} 回')}";

  static String m112(rank, total) => "順位 ${rank}/${total}";

  static String m113(kind) =>
      "${Intl.select(kind, {'steady': '安定', 'jittery': '変動大', 'other': '高遅延多'})}";

  static String m114(hops) => "${hops} ホップで到達";

  static String m115(round, count) => "ラウンド ${round} / ${count}";

  static String m116(name) =>
      "ネットワークアダプター「${name}」で IPv4 転送が有効になっています（通常は Windows のモバイル ホットスポットをオンにしたことが原因です）。TUN モードでは IPv4 接続が失敗する見込みです。まずモバイル ホットスポットをオフにしてください。改善しない場合は、管理者として PowerShell で次を実行してください：";

  static String m117(reason) => "TUN仮想NICの起動に失敗しました：${reason}";

  static String m118(appName) =>
      "新しいバージョンのパッケージの準備ができました。サービスを保護するため、アップグレード前に実行中の ${appName} を終了します。確認するとインストールを開始します。";

  static String m119(label) => "${label} は有効なURLである必要があります";

  static String m120(name) =>
      "ストレージサービスの WebDAV 情報を入力します。バックアップは ${name} フォルダに保存されます。バックアップの AES 暗号化を有効にすることをおすすめします";

  static String m121(count) => "${Intl.plural(count, other: '年')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("アプリについて"),
    "accessControl": MessageLookupByLibrary.simpleMessage("アクセス制御"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリのみVPN経由で通信",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("アプリのアクセスリスト設定"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリをVPN対象外に設定",
    ),
    "account": MessageLookupByLibrary.simpleMessage("アカウント"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "actionStyle": MessageLookupByLibrary.simpleMessage("ボタンのスタイル"),
    "actionStyleCapsule": MessageLookupByLibrary.simpleMessage("カプセル"),
    "actionStyleCircle": MessageLookupByLibrary.simpleMessage("円形"),
    "actionStyleGroup": MessageLookupByLibrary.simpleMessage("グループ"),
    "action_mode": MessageLookupByLibrary.simpleMessage("モード切替"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "action_start": MessageLookupByLibrary.simpleMessage("開始 / 停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("仮想NIC (TUN)"),
    "action_view": MessageLookupByLibrary.simpleMessage("表示 / 非表示"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("ゴルーチン数"),
    "add": MessageLookupByLibrary.simpleMessage("追加"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("メンバーを追加"),
    "addItemsSkippedTip": m0,
    "addItemsTip": m1,
    "addNode": MessageLookupByLibrary.simpleMessage("ノードを追加"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "クリップボード、QR コード、ファイル、手動入力から追加するか、WARP を登録します",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("プロファイル追加"),
    "addRegion": MessageLookupByLibrary.simpleMessage("地域を追加"),
    "addRoute": MessageLookupByLibrary.simpleMessage("振り分け管理"),
    "addRule": MessageLookupByLibrary.simpleMessage("ルール追加"),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("ルールセットを追加"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("転送追加"),
    "addUser": MessageLookupByLibrary.simpleMessage("ユーザーを追加"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("元のルールに追加"),
    "address": MessageLookupByLibrary.simpleMessage("アドレス"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "有効なWebDAVアドレスを入力してください",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理者権限で自動起動"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "管理者モードでOS起動時に自動開始",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("高度な設定"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "暗号文（-----BEGIN AGE ENCRYPTED FILE-----）",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage("復号に失敗しました"),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage("暗号化に失敗しました"),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "ファイルが大きすぎます（最大 8 MB）",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("新しい鍵ペア"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "内容を入力するかファイルを選択してください",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key ツール"),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "耐量子ハイブリッド鍵です。より安全ですが、公開鍵が長く、age v1.3 以降が必要です。",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519鍵ペアを生成しました。大切に保管してください",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("鍵の種類"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage("Age 暗号化形式ではありません"),
    "ageOutput": MessageLookupByLibrary.simpleMessage("結果"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("平文"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 秘密鍵"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "正しいAge秘密鍵を先に入力してください",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 公開鍵"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "受信者の公開鍵を 1 つ以上入力してください",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage("受信者の公開鍵"),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "複数可、1 行に 1 つの age1… 鍵",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "有効な Age 秘密鍵を入力してください (AGE-SECRET-KEY- で始まる必要があります)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage("Age 秘密鍵（任意）"),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("復号"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("暗号化"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("鍵"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age 暗号化・復号"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage("鍵の生成、テキストや設定の暗号化・復号"),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "すべて端末内で処理され、秘密鍵は保存・送信されません。",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("暗号化に使用"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage("現在の設定の秘密鍵を使用"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意する"),
    "allApps": MessageLookupByLibrary.simpleMessage("すべてのアプリ"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("割当済"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("VPN迂回を許可"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("特定アプリのVPN迂回接続を許可"),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN共有"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("LAN経由でのプロキシ接続を許可"),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "すでに最適化除外リストに登録されています",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("タイトルボタン"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "右上タイトルバーのボタンを常に表示",
    ),
    "analyzeLogPrompt": m2,
    "app": MessageLookupByLibrary.simpleMessage("アプリ"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("アプリのアクセス制御"),
    "appDesc": MessageLookupByLibrary.simpleMessage("アプリ設定を管理"),
    "appIconStyle": MessageLookupByLibrary.simpleMessage("アイコンスタイル"),
    "appIconStyleDesc": MessageLookupByLibrary.simpleMessage(
      "アプリのアイコンスタイルをカスタマイズ",
    ),
    "appNotInstalled": MessageLookupByLibrary.simpleMessage(
      "アプリがインストールされていません",
    ),
    "application": MessageLookupByLibrary.simpleMessage("アプリケーション"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("アプリ設定の変更"),
    "applyManaged": MessageLookupByLibrary.simpleMessage("マネージド設定に適用"),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "マネージドモードのすべての設定に同時に適用されます",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("認証済み"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("自動バックアップ"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル変更時に自動バックアップ",
    ),
    "autoBackupFailed": m3,
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "WebDAV に自動バックアップしました",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自動更新確認"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "サービスの起動後にアップデートを自動確認",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("接続の自動切断"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "ノード切り替え時に既存接続を自動切断",
    ),
    "autoDownloadUpdate": MessageLookupByLibrary.simpleMessage(
      "アップデートを自動ダウンロード",
    ),
    "autoDownloadUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "新しいバージョンをバックグラウンドでダウンロード",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("自動起動"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("OS起動時にアプリを自動開始"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自動接続"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("アプリ起動時に自動でプロキシに接続"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("自動スクロール"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("展開を固定"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔（分）"),
    "autoUpdateIntervalMin": m4,
    "autoUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "アプリを開いたとき、またはフォアグラウンドに戻したときに、サブスクリプションを自動で確認して更新します",
    ),
    "availability": MessageLookupByLibrary.simpleMessage("可用率"),
    "back": MessageLookupByLibrary.simpleMessage("戻る"),
    "backgroundDownload": MessageLookupByLibrary.simpleMessage(
      "バックグラウンドでダウンロード",
    ),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage("カードウォーターマーク"),
    "backup": MessageLookupByLibrary.simpleMessage("バックアップ"),
    "backupAll": MessageLookupByLibrary.simpleMessage("すべてのデータをバックアップ"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("バックアップと復元"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVまたはローカルでデータを同期",
    ),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "AES-256 でバックアップを暗号化しました",
    ),
    "backupFileInvalid": MessageLookupByLibrary.simpleMessage(
      "バックアップファイルが破損しているか無効です",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("バックアップパスワード"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256で暗号化（空欄で暗号化なし）",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "このバックアップは暗号化されています。パスワードを入力してください",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "英字、数字、記号のみ使用できます",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "バックアップパスワードが正しくありません",
    ),
    "backupProfiles": MessageLookupByLibrary.simpleMessage("プロファイルのみバックアップ"),
    "backupScopeAllDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルとすべてのアプリ設定",
    ),
    "backupScopeProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプション、オーバーライドスクリプト、ノード、マネージドモード",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("バックアップ成功"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("カーネル設定"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("カーネル設定をグローバル変更"),
    "batchDelete": MessageLookupByLibrary.simpleMessage("一括削除"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("バッテリー最適化"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "バッテリー最適化の除外権限をリクエスト",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("連携"),
    "blacklist": MessageLookupByLibrary.simpleMessage("ブラックリスト"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("ブラックリストモード"),
    "blockComment": MessageLookupByLibrary.simpleMessage("コメント"),
    "builtIn": MessageLookupByLibrary.simpleMessage("内蔵"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("サブスクリプションのリンク"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "新しいサブスクリプションとしてインポートして追加",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("メンバーを折りたたむ"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "有効にすると、一覧には統合後のサブスクリプション情報のみ表示され、カード右下をタップして展開・折りたたみができます",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "同じ内容のノードは1つだけ残し、先のメンバーを優先します",
    ),
    "bundleExpand": MessageLookupByLibrary.simpleMessage("展開"),
    "bundleFailures": m5,
    "bundleMemberFailed": m6,
    "bundleMemberLimit": m7,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("メンバー"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "タップでノードの接頭辞を変更、ドラッグで並べ替え",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage(
      "メンバーを1つ以上追加してください",
    ),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage("インポート待ち"),
    "bundleProxies": m8,
    "bundleReportDesc": m9,
    "bundleSummary": m10,
    "bypassDomain": MessageLookupByLibrary.simpleMessage("バイパスドメイン"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("システムプロキシ有効時のみ適用"),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "プライベートネットワークをバイパス",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルIP（プライベートIP）を自動バイパス",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("キャッシュアルゴリズム"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "キャッシュが破損しています。クリアしますか？",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "カメラ権限が拒否されました",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "QRスキャンにはカメラ権限が必要です。設定から許可してください。",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "システムアプリ除外を解除",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("全選択解除"),
    "cancelSelectAllConfirm": MessageLookupByLibrary.simpleMessage(
      "現在選択中のアプリを解除しますか？",
    ),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("すべて"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("中国直通"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("暗号資産"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("開発者"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("ゲームセンター"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("コミュニティ"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("動画配信"),
    "change": MessageLookupByLibrary.simpleMessage("変更"),
    "chasingDots": MessageLookupByLibrary.simpleMessage("チェイシングドット"),
    "checkError": MessageLookupByLibrary.simpleMessage("確認失敗"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("Timeout"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "最初にプロファイルを追加してください",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("更新の確認"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("最新バージョンを使用中です"),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage("URL が正しいか確認してください"),
    "checking": MessageLookupByLibrary.simpleMessage("確認中..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("ノードまたはグループを選択"),
    "circle": MessageLookupByLibrary.simpleMessage("サークル"),
    "clear": MessageLookupByLibrary.simpleMessage("消去"),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("キャッシュ削除"),
    "clearData": MessageLookupByLibrary.simpleMessage("データ消去"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "アプリのすべての設定がリセットされます。バックアップを確認してください。続行しますか？",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("危険な操作"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("履歴を消去"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "すべてのプロファイルの遅延履歴を削除します。元に戻せません",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("フィルターをクリア"),
    "clipboard": MessageLookupByLibrary.simpleMessage("クリップボード"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンクやノード共有リンクを認識",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("クリップボードへ書き出し"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("クリップボードから取り込み"),
    "close": MessageLookupByLibrary.simpleMessage("閉じる"),
    "closeAll": MessageLookupByLibrary.simpleMessage("すべて閉じる"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage("Cloudflare の利用規約"),
    "collapse": MessageLookupByLibrary.simpleMessage("折りたたむ"),
    "color": MessageLookupByLibrary.simpleMessage("カラー"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("カラーパレット"),
    "columns": MessageLookupByLibrary.simpleMessage("列数"),
    "compatible": MessageLookupByLibrary.simpleMessage("互換モード"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "一部の独自機能を無効化しClash完全互換で動作",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("並行テスト制限"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "レイテンシテストの最大並行数",
    ),
    "configInfo": MessageLookupByLibrary.simpleMessage("設定情報"),
    "configShareYaml": MessageLookupByLibrary.simpleMessage("設定を共有(YAML)"),
    "configViewEdit": MessageLookupByLibrary.simpleMessage("設定を表示(編集)"),
    "configViewReadOnly": MessageLookupByLibrary.simpleMessage("設定を表示(読み取り専用)"),
    "confirm": MessageLookupByLibrary.simpleMessage("確定"),
    "connection": MessageLookupByLibrary.simpleMessage("アクティブ接続"),
    "connections": MessageLookupByLibrary.simpleMessage("接続"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("アクティブ"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("終了済み"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "アクティブおよび終了済みの接続を表示",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("接続並び替え"),
    "connectivity": MessageLookupByLibrary.simpleMessage("接続性："),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("接続テスト"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "このノードの回線が正常か確認します",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("お問い合わせ"),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("コンテンツテーマ"),
    "continent": MessageLookupByLibrary.simpleMessage("大陸"),
    "contributors": MessageLookupByLibrary.simpleMessage("貢献者（ランダム順）"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("制御パスワード"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful APIアクセスパスワード",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "クリップボードにコピーしました",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("コピー"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("環境変数をコピー"),
    "copyLink": MessageLookupByLibrary.simpleMessage("リンクをコピー"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("コピー成功"),
    "core": MessageLookupByLibrary.simpleMessage("カーネル"),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "コアの権限付与が有効になっていません：実行中のコアに CAP_NET_ADMIN がなく、TUN が動作しない可能性があります",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("カーネル情報"),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "コアが nosuid でマウントされたファイルシステム上にあるため、ファイルケーパビリティと setuid は有効になりません",
    ),
    "coreMountNosuidAppImage": MessageLookupByLibrary.simpleMessage(
      "コアが nosuid でマウントされたファイルシステム上にあるため、AppImage では TUN を有効にできません。deb または rpm パッケージを使用してください",
    ),
    "coreMountReadOnly": MessageLookupByLibrary.simpleMessage(
      "アプリが読み取り専用の場所で実行されているため、TUN を有効にできません。「アプリケーション」フォルダに移動してから開き直してください",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("コア負荷詳細"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("一時停止中"),
    "country": MessageLookupByLibrary.simpleMessage("地域"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("国 / 地域"),
    "crashTest": MessageLookupByLibrary.simpleMessage("クラッシュテスト"),
    "create": MessageLookupByLibrary.simpleMessage("作成"),
    "creationTime": MessageLookupByLibrary.simpleMessage("作成日時"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("キューブグリッド"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("現在の選択"),
    "custom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("カスタムタイトル"),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage("カスタムルールセット URL"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("カスタムルール"),
    "customUrl": MessageLookupByLibrary.simpleMessage("カスタムURL"),
    "cut": MessageLookupByLibrary.simpleMessage("切り取り"),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("ダンシングスクエア"),
    "dark": MessageLookupByLibrary.simpleMessage("ダーク"),
    "dashboard": MessageLookupByLibrary.simpleMessage("ホーム"),
    "dashboardAverage": m11,
    "dashboardPanel": MessageLookupByLibrary.simpleMessage("ダッシュボード"),
    "dashboardPanelHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "デフォルトで暗号化されたオンラインパネルにアクセス",
    ),
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("合計"),
    "days": m12,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("ゲートウェイ"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("デフォルトDNSサーバー"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage("DNSサーバーの解決"),
    "defaultSort": MessageLookupByLibrary.simpleMessage("デフォルト順"),
    "defaultText": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "delay": MessageLookupByLibrary.simpleMessage("レイテンシ"),
    "delayAllFailed": MessageLookupByLibrary.simpleMessage("すべて失敗"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("テストアニメーション"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "テスト中の表示アニメーションを変更",
    ),
    "delayChartMode": m13,
    "delayChartNow": MessageLookupByLibrary.simpleMessage("現在"),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage("記録なし"),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("遅延履歴の記録はオフです"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "オンにすると測定結果をローカルに記録し、推移の表示と健全度の算出に使います（最大 7 日）",
    ),
    "delayHistorySettings": MessageLookupByLibrary.simpleMessage("健全度の設定"),
    "delayHistorySummary": m14,
    "delayHistoryUsage": m15,
    "delaySort": MessageLookupByLibrary.simpleMessage("レイテンシ順"),
    "delayStability": MessageLookupByLibrary.simpleMessage("遅延安定性"),
    "delayStabilityHint": MessageLookupByLibrary.simpleMessage(
      "3 回測定後にスコア化、以降は 1 分に 1 回まで記録\nデータは最大 7 日保存、終わった 1 時間ごとに 1 件へ集約\n変動：遅い方から 1 割の測定が中央値よりどれだけ遅いか",
    ),
    "delaySwing": MessageLookupByLibrary.simpleMessage("変動"),
    "delayTrend": MessageLookupByLibrary.simpleMessage("推移"),
    "delete": MessageLookupByLibrary.simpleMessage("削除"),
    "deleteItemsTip": m16,
    "deleteLocalNodesTip": m17,
    "deleteMemberTip": m18,
    "deleteMultipTip": m19,
    "deleteNodeRulesTip": m20,
    "deleteTip": m21,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("転送削除"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Bettboxは強力で柔軟なMihomoカーネルをベースに深く作り込まれ、より優れたクライアント体験を追求しています。私たちのビジョン：Connecting Open Source and AI, Accelerating Innovation",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("宛先アドレス"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("宛先GeoIP"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("宛先IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("詳細"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "サードパーティAPIを使用しているため、参考値です",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("開発者モード"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "開発者モードが有効になりました。",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("IP4P変換有効化"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "ダイヤラーのIP4P変換を有効化",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("ダイレクト"),
    "directModeNoProxy": MessageLookupByLibrary.simpleMessage(
      "ダイレクトモード、プロキシなし",
    ),
    "directNameserver": MessageLookupByLibrary.simpleMessage("直連用DNS"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage("直連ドメインの解決"),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "直連DNSもポリシーに従う",
    ),
    "directUpdate": MessageLookupByLibrary.simpleMessage("直接接続で更新"),
    "disableDelayHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "オフにして記録を削除しますか？",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("QUIC無効化"),
    "disableQuicBypassDirect": MessageLookupByLibrary.simpleMessage("直通をバイパス"),
    "disableQuicBypassDirectDesc": MessageLookupByLibrary.simpleMessage(
      "ダイレクト通信の QUIC トラフィックを自動許可",
    ),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "特定の通信問題を緩和するためQUICを無効化",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "スクリプト有効時は QUIC 無効化は適用されません",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("無効"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責事項とプライバシー"),
    "disclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "「同意する」を押すと、上記の内容を確認したものとみなされます",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本アプリは無料のオープンソースソフトウェアで、学習、テスト、ネットワークのデバッグなど個人的な用途にのみ提供されています。プロキシ事業者やノードサーバーの行為は本アプリと一切関係ありません",
    ),
    "disclaimerTitle": MessageLookupByLibrary.simpleMessage("免責事項"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "新しいバージョンが見つかりました",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("新バージョン検出"),
    "display": MessageLookupByLibrary.simpleMessage("表示"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "FakeIP と DNS キャッシュを消去しました",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS関連の設定を更新"),
    "dnsFakeIpAssign": MessageLookupByLibrary.simpleMessage("仮想アドレスを割り当て"),
    "dnsFakeIpPool": m22,
    "dnsFakeIpReal": MessageLookupByLibrary.simpleMessage("実アドレスを返す"),
    "dnsFallbackDomain": m23,
    "dnsFallbackGeoip": m24,
    "dnsFallbackIpcidr": m25,
    "dnsFilterBlack": m26,
    "dnsFilterRule": m27,
    "dnsFilterWhite": m28,
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNSハイジャック"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage("システムDNSを引き継ぎ、コアで処理"),
    "dnsHostsAnswered": MessageLookupByLibrary.simpleMessage("Hosts で応答済み"),
    "dnsHostsBoth": MessageLookupByLibrary.simpleMessage("プロファイルとシステムの Hosts"),
    "dnsHostsDial": m29,
    "dnsHostsMapped": m30,
    "dnsHostsProfile": MessageLookupByLibrary.simpleMessage("プロファイルの Hosts"),
    "dnsMatchedRule": MessageLookupByLibrary.simpleMessage("一致したルール"),
    "dnsMiss": MessageLookupByLibrary.simpleMessage("一致なし"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNSモード"),
    "dnsMoreItems": m31,
    "dnsNotConfigured": MessageLookupByLibrary.simpleMessage("未設定"),
    "dnsNotEnabled": MessageLookupByLibrary.simpleMessage(
      "現在のプロファイルでは DNS が有効になっていません",
    ),
    "dnsOutbound": MessageLookupByLibrary.simpleMessage("アウトバウンド"),
    "dnsPolicyHit": m32,
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("比較"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "ルール・システム DNS・指定サーバーで同時に解決し、汚染や分流の差を確認",
    ),
    "dnsQueryFakeIpOff": m33,
    "dnsQueryFakeIpOn": m34,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage("ブラックリスト該当"),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "ブラックリスト対象外",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "ルール判定 fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "ルール判定 real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage("ホワイトリスト該当"),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "ホワイトリスト対象外",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "dnsQueryHostsHit": m35,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("レコードなし"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal：実 IP を返し、ルールは IP で照合します",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host：実 IP を返し、接続時にドメインへ復元します",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS サーバー"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "例: 1.1.1.1、https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "DNS サーバーの形式が無効です",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "プロキシ停止中のため「ルールに従う」は使用できません",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("システム DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "最終出口は DIRECT、コアがローカルで解決して直接接続",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "最終出口は DIRECT、Hosts のアドレスへ直接接続",
    ),
    "dnsQueryViaProxy": m36,
    "dnsQueryViaProxyHosts": m37,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage("ルールで拒否"),
    "dnsRemoteResolve": MessageLookupByLibrary.simpleMessage("プロキシノードがリモートで解決"),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS解決"),
    "dnsResolveFlow": MessageLookupByLibrary.simpleMessage("解決の流れ"),
    "dnsRouting": MessageLookupByLibrary.simpleMessage("ルーティング"),
    "dnsRuleIndex": m38,
    "dnsRuntimeConfig": MessageLookupByLibrary.simpleMessage(
      "現在の DNS ランタイム設定を表示",
    ),
    "dnsStageFakeIp": MessageLookupByLibrary.simpleMessage("Fake-IP フィルター"),
    "dnsStageFallback": MessageLookupByLibrary.simpleMessage("フォールバック DNS"),
    "dnsStageMain": MessageLookupByLibrary.simpleMessage("デフォルト DNS"),
    "dnsStagePolicy": MessageLookupByLibrary.simpleMessage("ドメイン別サーバー"),
    "dnsTestDomain": MessageLookupByLibrary.simpleMessage("テストドメイン"),
    "dnsTrace": MessageLookupByLibrary.simpleMessage("解決トレース"),
    "dnsTraceDesc": MessageLookupByLibrary.simpleMessage(
      "実行時の設定を表示し、ドメインの解決過程を追跡",
    ),
    "dnsUnused": MessageLookupByLibrary.simpleMessage("未使用"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("許可しますか："),
    "domain": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "domainRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "1行に1ドメイン。+. は全サブドメイン、* は1階層のみ",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("ダブルバウンス"),
    "download": MessageLookupByLibrary.simpleMessage("受信"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("スリープ連携"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "OSのDozeスリープモードに同期",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("デュアルリング"),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("動的カラー"),
    "easytierDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク名とシークレットで EasyTier ネットワークに参加",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("編集"),
    "editRoute": MessageLookupByLibrary.simpleMessage("振り分けを編集"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("転送編集"),
    "editUser": MessageLookupByLibrary.simpleMessage("ユーザーを編集"),
    "emptyTip": m39,
    "enable": MessageLookupByLibrary.simpleMessage("オンにする"),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("クラッシュ分析"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "必要に応じてクラッシュログを送信",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("オーバーライド有効化"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("速度表示"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "メニューバーに通信速度を表示",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("有効"),
    "entries": MessageLookupByLibrary.simpleMessage("件"),
    "example": MessageLookupByLibrary.simpleMessage("例"),
    "exclude": MessageLookupByLibrary.simpleMessage("タスク一覧で非表示"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("最近のタスク履歴からアプリを隠す"),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("終了"),
    "expand": MessageLookupByLibrary.simpleMessage("標準"),
    "experimental": MessageLookupByLibrary.simpleMessage("実験的機能"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "実験的設定（注意してご使用ください）",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("有効期限"),
    "expired": MessageLookupByLibrary.simpleMessage("期限切れ"),
    "export": MessageLookupByLibrary.simpleMessage("エクスポート"),
    "exportFile": MessageLookupByLibrary.simpleMessage("ファイルをエクスポート"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("ログをエクスポート"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("エクスポート成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("エクスプレッシブ"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部制御"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "オンラインポート経由でカーネルを制御",
    ),
    "externalControllerPort": MessageLookupByLibrary.simpleMessage("外部制御ポート"),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部リンク"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部リソース"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("フェードサークル"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("フェードキューブ"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("フェードフォースクエア"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("フェードグリッド"),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIPフィルターモード"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIPフィルターの動作モードを指定",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIPフィルターリスト"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP範囲"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6範囲"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP TTL"),
    "fallback": MessageLookupByLibrary.simpleMessage("フォールバックDNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("フォールバック並行検索"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "デフォルトDNSとフォールバックDNSを同時に照会",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("主に海外ドメインの解決に使用"),
    "fast": MessageLookupByLibrary.simpleMessage("速い"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      "システム権限の都合上、Android ではより正確な結果を得るため、ネットワーク設定の「VPNの迂回を許可」をオフにする必要がある場合があります",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM最適化"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "FCM直連時の通信安定性を向上",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) はクロスプラットフォームのメッセージングソリューションです。接続の可否は端末とネットワーク環境に依存するため、表示結果は参考値です。",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("フィデリティ"),
    "file": MessageLookupByLibrary.simpleMessage("ファイル"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("ローカル設定ファイルをアップロード"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "ファイルが変更されました。保存しますか？",
    ),
    "fileNotFound": MessageLookupByLibrary.simpleMessage("ファイルが存在しません"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("システムアプリを除外"),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("常に有効"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "常に有効。接続一覧にアプリアイコンを表示できます",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("プロセス検索"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名をマッチングして検索",
    ),
    "findProcessOff": MessageLookupByLibrary.simpleMessage("無効"),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "無効にするとプロセスルールは機能しません。より効率的",
    ),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage("必要時のみ"),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "関連するプロセスルールがある場合のみ有効。よりスマート",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("フラグ付き"),
    "fluctuation": MessageLookupByLibrary.simpleMessage("高遅延"),
    "foldingCube": MessageLookupByLibrary.simpleMessage("フォールディングキューブ"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("フォント"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("強制DNSマッピング"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNSクエリ結果を接続に強制マッピング",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("対象ドメイン"),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("強制ガベージコレクション"),
    "formatError": MessageLookupByLibrary.simpleMessage("フォーマットが正しいか確認してください"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4列"),
    "frontMissing": m41,
    "frontProxy": MessageLookupByLibrary.simpleMessage("前置プロキシ"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "現在の前置ノードは UDP に対応していません。設定を確認してください",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("フルーツサラダ"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("コールド再起動"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "カーネルを完全に再起動し、メモリをより確実に解放",
    ),
    "fullRulesTip": MessageLookupByLibrary.simpleMessage(
      "完全なルールを検出しました。存在しないターゲットは MATCH のターゲットになります",
    ),
    "general": MessageLookupByLibrary.simpleMessage("一般"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("全般設定を変更"),
    "generate": MessageLookupByLibrary.simpleMessage("生成"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage("秘密鍵から生成"),
    "generateQrCode": MessageLookupByLibrary.simpleMessage("QR コードを生成"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("生成"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage("GEO 組み込みリソース"),
    "geoData": MessageLookupByLibrary.simpleMessage("Geoデータ"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO省メモリ"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "メモリ消費を抑えたGEOローダーを使用",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO読込"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIPコード"),
    "global": MessageLookupByLibrary.simpleMessage("グローバル"),
    "go": MessageLookupByLibrary.simpleMessage("移動"),
    "goDownload": MessageLookupByLibrary.simpleMessage("ダウンロードへ"),
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "ドラッグでグループの順序を変更（確認して保存すると反映されます）",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("フォント修復"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "表示異常を改善するため内蔵フォントを使用",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("変更をキャッシュしますか？"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト時間"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "ヘルスチェックのタイムアウト時間",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("ヒープオブジェクト"),
    "helpAbout": m42,
    "helpAboutRules": MessageLookupByLibrary.simpleMessage("ルールについて"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("無効なノードを非表示"),
    "highPriority": MessageLookupByLibrary.simpleMessage("高優先度"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "アプリとコアのプロセス優先度を向上",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("ノードの健全度"),
    "hitCount": m43,
    "host": MessageLookupByLibrary.simpleMessage("ホスト"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("プロファイルのHostsを追記"),
    "hotReload": MessageLookupByLibrary.simpleMessage("ホットリロード"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "カーネルを動かしたまま、サブスクをより高速に切り替え",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("ショートカットキーの競合"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("ショートカットキー管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "キーボードでアプリを操作",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("アワーグラス"),
    "hours": m44,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTPポート解析"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP転送"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "有効化するとICMP Pingをサポート",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("アイコン"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("アイコン設定"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシグループのICONアイコンをカスタマイズ",
    ),
    "iconCount": m45,
    "iconSets": MessageLookupByLibrary.simpleMessage("アイコンセット"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("アイコンスタイル"),
    "iconStyleCupertino": MessageLookupByLibrary.simpleMessage("Cupertino"),
    "iconStyleCupertinoDesc": MessageLookupByLibrary.simpleMessage(
      "Apple iOS / SF Symbols スタイル",
    ),
    "iconStyleMaterial": MessageLookupByLibrary.simpleMessage("Material"),
    "iconStyleMaterialDesc": MessageLookupByLibrary.simpleMessage(
      "Google Material Design スタイル",
    ),
    "iconStylePhosphor": MessageLookupByLibrary.simpleMessage("Phosphor"),
    "iconStylePhosphorDesc": MessageLookupByLibrary.simpleMessage(
      "モダンなジオメトリック軽量スタイル",
    ),
    "iconUrl": MessageLookupByLibrary.simpleMessage("アイコン URL"),
    "import": MessageLookupByLibrary.simpleMessage("インポート"),
    "importFailed": MessageLookupByLibrary.simpleMessage("インポート失敗"),
    "importFile": MessageLookupByLibrary.simpleMessage("ファイルからインポート"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("コードからインポート"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "importUrl": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "inUse": MessageLookupByLibrary.simpleMessage("現在使用中"),
    "inbound": MessageLookupByLibrary.simpleMessage("インバウンド"),
    "inboundWithUser": m46,
    "infiniteTime": MessageLookupByLibrary.simpleMessage("無期限"),
    "infoGroups": MessageLookupByLibrary.simpleMessage("グループ"),
    "infoNodes": MessageLookupByLibrary.simpleMessage("ノード"),
    "infoRules": MessageLookupByLibrary.simpleMessage("ルール"),
    "init": MessageLookupByLibrary.simpleMessage("初期化"),
    "injectNode": MessageLookupByLibrary.simpleMessage("この設定に注入"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "マネージドまたはスクリプトモード以外では現在の設定にのみ適用されます",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "現在の設定の読み込み後にプロキシグループを選択できます",
    ),
    "injectNodeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "マネージドまたはスクリプトモードではデフォルトで全体に適用されます",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "正しいショートカットキーを入力してください",
    ),
    "install": MessageLookupByLibrary.simpleMessage("インストール"),
    "installTime": MessageLookupByLibrary.simpleMessage("インストール日時"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("スマート選択"),
    "intelligentSelectedConfirm": MessageLookupByLibrary.simpleMessage(
      "プリセットルールで自動選択しますか？",
    ),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("内部トラフィック"),
    "internet": MessageLookupByLibrary.simpleMessage("インターネット"),
    "interval": MessageLookupByLibrary.simpleMessage("間隔"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("LANとゲートウェイ"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("ローカル IP"),
    "invalidCidrTip": m47,
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("有効なアイコンセットではありません"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage("無効なIPまたはCIDR形式"),
    "ip": MessageLookupByLibrary.simpleMessage("IP"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP アドレス"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("表示切替"),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage("国内ローカル IP"),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP またはドメイン"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "有効な IP またはドメインを入力してください",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("ローカルネットワーク"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("自分の IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("デフォルトノード IP"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "このドメインを解決できません",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("検索結果"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("IP表示を保護"),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP リスク警告"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("多い"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("少ない"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("中程度"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("匿名 VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("ブラックリスト登録"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("IP の純度を確認"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage("商用サーバー"),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("データセンター"),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("高リスク"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("確認する IP を入力"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage("プレミアム住宅用 IP"),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage(
      "データセンターまたはプロキシ",
    ),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("ホスト名"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage(
      "有効なグローバル IP を入力してください",
    ),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("低リスク"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("中リスク"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage("観測トラフィック"),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage("事業者のトラフィック"),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("接続の種類"),
    "ipRiskNoteDirect": m48,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "この評価は Web トラフィックのみを対象としており、その他のトラフィックのリスクは異なる場合があります。",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "不正スコア（0〜100）は、この IP からの Web トラフィックのうち Scamalytics が不正を疑う割合を示します。",
    ),
    "ipRiskNoteIndirect": m49,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("所有者"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "他地域のトラフィックを中継している可能性があり、実際の利用者はどこにいてもおかしくありません",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("不正の疑い"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage("不正スコアについて"),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "この IP からの Web トラフィックは、不正行為者によるものである可能性が高いです。",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "この IP からの Web トラフィックは、不正行為者によるものである可能性が非常に高いです。",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("プロキシの種類"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("公開プロキシ"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage("住宅プロキシ"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("不正スコア"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage("検索エンジンのクローラー"),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("サーバー"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("ほぼすべて"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("ごくわずか"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("一部"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("データ提供元"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor 出口ノード"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("非常に高いリスク"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Web プロキシ"),
    "ipRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "1行に1範囲、プレフィックス長が必須。IPv4 / IPv6 対応",
    ),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / サブネットマスク"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "サーバーアドレス（例：192.168.1.5）",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "サーバーアドレスを入力してください",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("このデバイスのアドレス"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("送信レート"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("双方向"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("クライアント"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("iperf3 コマンド"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("接続中…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("方向"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("テスト完了"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("時間"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "サーバーは別のテストを実行中です。しばらくしてから再試行してください",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "テストが中断されました",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage("サーバーを起動できません"),
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "応答が不正です。相手が iPerf3 サーバーではない可能性があります",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "接続が拒否されました。相手側で iPerf3 サーバーが起動しているか確認してください",
    ),
    "iperfErrorServer": m50,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "接続がタイムアウトしました。アドレスとネットワークを確認してください",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "UDP ハンドシェイクに失敗しました。ファイアウォールでブロックされている可能性があります",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "サーバーに接続できません",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "他のデバイスから接続できない場合は、システムのファイアウォールで Bettbox コアの受信接続を許可してください。",
    ),
    "iperfLostPackets": m51,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "LAN アドレスが見つかりません。Wi-Fi または有線に接続しているか確認してください",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("並列"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("相手"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("ポート"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "1〜65535 のポートを入力してください",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "サーバーアドレスを入力するか QR コードをスキャンして開始",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("受信"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("テスト結果"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("再テスト"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("再送"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("往復遅延"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("テスト中"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("スキャンして接続"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "別のデバイスの Bettbox でスキャンするとワンタップで接続できます",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "iPerf3 の接続用 QR コードではありません",
    ),
    "iperfScanned": m52,
    "iperfSeconds": m53,
    "iperfSend": MessageLookupByLibrary.simpleMessage("送信"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("サーバー"),
    "iperfServerListening": m54,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("サーバーは停止中"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "起動後、他のデバイスから QR コードを読み取るかアドレスを入力して接続できます",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("サーバーを起動"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("サーバーを停止"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "サーバーはこのページを開いている間だけ動作し、離れると自動で停止します。動作中は画面が消えません。",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("テスト開始"),
    "iperfStreams": m55,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 ツール"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "LAN 内のデバイス間の帯域幅を測定（公式 iperf3 互換）",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("スループット"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("転送量"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP ポートが使用中のため、TCP テストのみ利用できます。",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("クライアントの接続を待機中"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("IPv6トラフィックの受信を有効化"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("IPv6インバウンド通信を許可"),
    "isp": MessageLookupByLibrary.simpleMessage("プロバイダ"),
    "itemPerLineCommaTip": MessageLookupByLibrary.simpleMessage(
      "1行に1件、カンマ区切りも可",
    ),
    "itemPerLineTip": MessageLookupByLibrary.simpleMessage("1行に1件"),
    "itemsCount": m56,
    "joinGroups": MessageLookupByLibrary.simpleMessage("プロキシグループに追加"),
    "just": MessageLookupByLibrary.simpleMessage("たった今"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP Keep-Alive間隔",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("Dockに常駐"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage(
      "Dock にアプリアイコンを表示",
    ),
    "key": MessageLookupByLibrary.simpleMessage("キー"),
    "keywordMultiple": MessageLookupByLibrary.simpleMessage("複数のキーワード"),
    "keywordSingle": MessageLookupByLibrary.simpleMessage("キーワード 1 つ"),
    "keywords": MessageLookupByLibrary.simpleMessage("キーワード"),
    "lanFirewallTip": MessageLookupByLibrary.simpleMessage(
      "システムのファイアウォールで許可されるまで、LAN 上のデバイスは Bettbox コアに接続できません。ローカルサブネットのデバイスのみを許可するファイアウォール規則を追加しますか？管理者の承認が必要です。",
    ),
    "lanSharing": MessageLookupByLibrary.simpleMessage("LAN共有"),
    "landingNode": MessageLookupByLibrary.simpleMessage("ランディングノード"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "選択した前置プロキシ経由で接続し、選択したプロキシグループに追加します",
    ),
    "language": MessageLookupByLibrary.simpleMessage("言語"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "大きなルールセットはより多くのメモリを使用します",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage("前回の編集"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("前回の生成"),
    "layout": MessageLookupByLibrary.simpleMessage("レイアウト"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("左クリック"),
    "light": MessageLookupByLibrary.simpleMessage("ライト"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("自作のみ"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("折り返し"),
    "list": MessageLookupByLibrary.simpleMessage("リスト"),
    "listen": MessageLookupByLibrary.simpleMessage("リスニング"),
    "local": MessageLookupByLibrary.simpleMessage("ローカル"),
    "localAutoGroup": MessageLookupByLibrary.simpleMessage("自動選択"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("ローカルにデータをバックアップ"),
    "localFile": MessageLookupByLibrary.simpleMessage("ローカルファイル"),
    "localNetworkPermissionTip": MessageLookupByLibrary.simpleMessage(
      "LAN 共有には「ローカルネットワーク」権限が必要です。システム設定で Bettbox に許可してください。",
    ),
    "localNodeDesc": MessageLookupByLibrary.simpleMessage(
      "直接接続し、このプロファイルのグループに自動で追加されます",
    ),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("平均遅延"),
    "localPingBytes": m57,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("ポート閉鎖"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("回数"),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping 完了"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "このシステムでは ICMP を送信できません。TCP または UDP Ping を使用してください",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Ping パケットを送信できません",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "ドメインを解決できません",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage("送信失敗"),
    "localPingFrom": m58,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("ゲートウェイ"),
    "localPingListLimit": m59,
    "localPingMax": MessageLookupByLibrary.simpleMessage("最長"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("最短"),
    "localPingReady": MessageLookupByLibrary.simpleMessage("対象を選んで開始"),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("受信"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("名前解決中"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping 結果"),
    "localPingRttSummary": m60,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("Ping 実行中"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("送信"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("パケットサイズ"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("Ping を開始"),
    "localPingStats": m61,
    "localPingSummary": m62,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage(
      "ドメインまたは IP アドレス",
    ),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping は接続確立までの時間を測ります。接続が拒否された場合もホストには到達しています",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "ポート 53 では DNS クエリを送信して応答を待ちます。他のポートは多くが応答しないため、タイムアウトでも不通とは限りません",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage("宛先に到達できません"),
    "localProfile": MessageLookupByLibrary.simpleMessage("マイプロファイル"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("ファイルからデータを復元"),
    "localSelectGroup": MessageLookupByLibrary.simpleMessage("ノード選択"),
    "locate": MessageLookupByLibrary.simpleMessage("位置"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("ノードを固定"),
    "log": MessageLookupByLibrary.simpleMessage("ログ"),
    "logAiSearch": MessageLookupByLibrary.simpleMessage("AI 検索"),
    "logLevel": MessageLookupByLibrary.simpleMessage("ログレベル"),
    "logLevelDebugHint": m63,
    "logcat": MessageLookupByLibrary.simpleMessage("ログキャプチャ"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("有効にするとログエントリを表示"),
    "logs": MessageLookupByLibrary.simpleMessage("ログ"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("キャプチャログの確認"),
    "logsTest": MessageLookupByLibrary.simpleMessage("ログテスト"),
    "lookupDnsGuide": MessageLookupByLibrary.simpleMessage(
      "DNS はドメイン名を IP アドレスに変換する仕組みです。解決方法とレコードの種類を選んで検索します。「比較」をオンにすると、複数の DNS の結果を同時に確認できます",
    ),
    "lookupDnsGuideTitle": MessageLookupByLibrary.simpleMessage(
      "DNS の解決結果を調べる",
    ),
    "lookupDnsHelp": MessageLookupByLibrary.simpleMessage(
      "DNS はドメイン名を IP アドレスに変換します。DNS によって結果が異なることがあります",
    ),
    "lookupHelpAddress": MessageLookupByLibrary.simpleMessage(
      "ドメインに対応する IPv4 / IPv6 アドレスです",
    ),
    "lookupHelpAsn": MessageLookupByLibrary.simpleMessage(
      "ネットワークの番号で、その IP がどの組織のものか分かります",
    ),
    "lookupHelpBundle": MessageLookupByLibrary.simpleMessage(
      "内蔵ルールパック内でのルールセットのパスです。設定ファイルにそのまま記入できます",
    ),
    "lookupHelpChain": MessageLookupByLibrary.simpleMessage(
      "プロキシグループから実際のノードまで、順に通る各段階です",
    ),
    "lookupHelpCname": MessageLookupByLibrary.simpleMessage(
      "ドメインの別名で、別のドメインを指していることを示します",
    ),
    "lookupHelpCustom": MessageLookupByLibrary.simpleMessage(
      "指定した DNS サーバーで解決します",
    ),
    "lookupHelpDomesticIp": MessageLookupByLibrary.simpleMessage(
      "中国本土のサイト側から見える IP です",
    ),
    "lookupHelpFollow": MessageLookupByLibrary.simpleMessage(
      "現在の設定にある DNS 設定で解決します。プロキシの起動が必要です",
    ),
    "lookupHelpGeoip": MessageLookupByLibrary.simpleMessage(
      "IP 範囲をまとめたルールセットです。例えば telegram には Telegram のサーバー IP が含まれます",
    ),
    "lookupHelpGeosite": MessageLookupByLibrary.simpleMessage(
      "ドメインをまとめたルールセットです。例えば youtube には YouTube 関連のドメインが含まれます",
    ),
    "lookupHelpLocal": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワーク内でのこの端末の IP です",
    ),
    "lookupHelpMatch": MessageLookupByLibrary.simpleMessage(
      "ルールは上から順に確認され、一致した時点で照合を終えます",
    ),
    "lookupHelpNodeIp": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由でアクセスしたときにサイト側から見える IP です",
    ),
    "lookupHelpOutbound": MessageLookupByLibrary.simpleMessage(
      "このサイトが最終的に使うノードです。「ダイレクト」はプロキシを経由しないことを示します",
    ),
    "lookupHelpPort": MessageLookupByLibrary.simpleMessage(
      "プロトコルやポートで判定するルールもあります。通常のウェブサイトなら TCP 443 で問題ありません",
    ),
    "lookupHelpReferenced": MessageLookupByLibrary.simpleMessage(
      "現在の設定ですでに参照されているルールセットです",
    ),
    "lookupHelpResolve": MessageLookupByLibrary.simpleMessage(
      "IP で判定するルールに当たったときだけ、ドメインを IP に解決します",
    ),
    "lookupHelpRisk": MessageLookupByLibrary.simpleMessage(
      "盾のアイコンをタップすると、この IP がプロキシや危険な IP として記録されているか確認できます",
    ),
    "lookupHelpSystem": MessageLookupByLibrary.simpleMessage(
      "この端末に設定されている DNS で解決します",
    ),
    "lookupHelpTap": MessageLookupByLibrary.simpleMessage("結果をタップ"),
    "lookupHelpTapDesc": MessageLookupByLibrary.simpleMessage(
      "既定ではルール一覧を表示します。ページ上部の設定でリンクのコピーに変更できます",
    ),
    "lookupHelpTtl": MessageLookupByLibrary.simpleMessage("結果をキャッシュできる時間です（秒）"),
    "lookupIpHelp": MessageLookupByLibrary.simpleMessage(
      "IP の所在地とプロバイダーを調べます。ドメインは先に解決してから検索し、空欄の場合は自分の IP を表示します",
    ),
    "lookupMrsGuide": MessageLookupByLibrary.simpleMessage(
      "MRS は Mihomo Rule Set の略で、同じ種類のサイトや IP をまとめたルールセットです。ドメインまたは IP を入力すると、どのルールセットに含まれるかを確認でき、ルールを書くときにそのまま参照できます",
    ),
    "lookupMrsGuideTitle": MessageLookupByLibrary.simpleMessage(
      "含まれるルールセットを調べる",
    ),
    "lookupMrsHelp": MessageLookupByLibrary.simpleMessage(
      "MRS は Mihomo Rule Set の略で、ルールセットのことです。同じ種類のサイトや IP を 1 つのファイルにまとめ、1 つのルールで全体を照合できます",
    ),
    "lookupRuleGuide": MessageLookupByLibrary.simpleMessage(
      "接続をシミュレートし、現在の設定のルールを上から順に照合して、このサイトがどのノードを使うか、どのルールで決まるかを表示します。実際にサイトへアクセスすることはありません",
    ),
    "lookupRuleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "ルーティング結果を調べる",
    ),
    "lookupRuleHelp": MessageLookupByLibrary.simpleMessage(
      "接続をシミュレートし、現在の設定のルールを順に照合します。実際にサイトへアクセスすることはありません",
    ),
    "loopback": MessageLookupByLibrary.simpleMessage("ループバック解除ツール"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("UWPアプリのループバック制限を解除"),
    "loose": MessageLookupByLibrary.simpleMessage("ルーズ"),
    "managedMode": MessageLookupByLibrary.simpleMessage("マネージドモード"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "内蔵スクリプトでプロキシグループとルールを生成します",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "前置プロキシが存在しない場合は通常のノードとして使用されます。",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage("デフォルトのオプション"),
    "managedOptionsDesc": m64,
    "manualInput": MessageLookupByLibrary.simpleMessage("手動入力"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("IPを再取得"),
    "matchRuleTip": MessageLookupByLibrary.simpleMessage(
      "MATCH が含まれています。以降のルールは適用されません",
    ),
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("すべてのノード"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "DIRECT を除くすべてのノード",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("テスト"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage("検査できるノードがありません"),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage("検査範囲を選択"),
    "mediaBatchSummary": m65,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("ノード一括検査"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("接続性テスト"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "既定でカラーアイコンを表示",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage("接続性テスト詳細"),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("表示設定"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "IP の詳細情報を表示",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("その他の設定"),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "その他のストリーミング解除項目",
    ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "ウィジェットに最大3項目を固定",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "現在のカテゴリに基づいて部分更新",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "ノード変更時に自動更新",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "最大3項目まで選択できます",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("ロック解除済み"),
    "medianDelay": MessageLookupByLibrary.simpleMessage("中央値"),
    "medianValue": m66,
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage("メモリは最適な状態です"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("メモリとランタイム"),
    "memoryFreed": m67,
    "memoryInfo": MessageLookupByLibrary.simpleMessage("メモリ情報"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "表示されているメモリ値はカーネル動的ヒープの占有量であり、アプリ全体のメモリ統計ではありません（参考値）。",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("サブスクリプション統合"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "複数のサブスクリプションを統合し、ルーティング設定を一元管理します",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "統合には2つ以上のプロファイルが必要です",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("統合済み"),
    "mergedSubscriptionName": m68,
    "messageTest": MessageLookupByLibrary.simpleMessage("メッセージテスト"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("テストメッセージです。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("終了時に最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "デフォルトのウィンドウ閉じる動作を変更",
    ),
    "minutes": m69,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合ポート (Mixed)"),
    "mixedRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "1行に1ルール。アプリ、ドメイン、IP、ポートなどを混在可能",
    ),
    "mixedRuleSetWarning": MessageLookupByLibrary.simpleMessage(
      "IP を混ぜるとドメイン優先の振り分け順が崩れるため非推奨",
    ),
    "mixedRules": MessageLookupByLibrary.simpleMessage("混合ルール"),
    "mode": MessageLookupByLibrary.simpleMessage("モード"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("モノクローム"),
    "months": m70,
    "more": MessageLookupByLibrary.simpleMessage("詳細"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("詳細 IP 情報"),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("URL をコピー"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage("内蔵 BundleMRS が見つかりません"),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("一致するルールセットはありません"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "ルールセットの読み込みに失敗しました",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("使用中"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage("DNS ルールでドメインを解決"),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "オンにすると、ドメインを現在の DNS 設定で IP に解決し、その IP も照合します",
    ),
    "mrsRules": m71,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("タップ時の動作"),
    "mrsVia": m72,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("ルール一覧を表示"),
    "name": MessageLookupByLibrary.simpleMessage("名前"),
    "nameSort": MessageLookupByLibrary.simpleMessage("名前順"),
    "nameserver": MessageLookupByLibrary.simpleMessage("ネームサーバー"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("ドメイン名の解決"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("ネームサーバーポリシー"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "特定ドメイン用のDNSポリシーを指定",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("結果をコピー"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "STUN 応答がありません。ファイアウォール、ISP、またはアウトバウンドが UDP をブロックしている可能性があります。",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "ほとんどの P2P やオンライン対戦は問題なく使えます。このサーバーでは NAT1〜3 のどれかまでは判別できないため、別のサーバーで再測定すると正確になります。",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: 任意の外部ホストから到達可能。P2P・ゲーム・音声通話に最適です。",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "NAT がなく外部から直接到達できます。P2P やゲームに最適です。",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: 通信済みのアドレスとポートのみ応答可能。一部の P2P やゲームはリレーが必要な場合があります。",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: 通信したことのあるアドレスのみ応答可能。多くの P2P やゲームが利用できます。",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: 宛先ごとに異なるポートが割り当てられます。P2P 直接接続は難しく、通常リレーが必要です。",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "NAT タイプを判定できませんでした。",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "STUN サーバーに接続できません",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "選択中のアウトバウンドは UDP に対応していません",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("外部 IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("外部ポート"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("フィルタ動作"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("ローカル IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("マッピング動作"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("アドレス依存"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage("アドレスとポート依存"),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage("宛先依存"),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage("エンドポイント非依存"),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("バインド"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("フィルタ"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("マッピング"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("ポート保持"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("保持"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由の場合、結果はローカルネットワークではなくアウトバウンド側の NAT を表します。",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("ランダム"),
    "natReady": MessageLookupByLibrary.simpleMessage("下のボタンで検出を開始"),
    "natResult": MessageLookupByLibrary.simpleMessage("検出結果"),
    "natRetest": MessageLookupByLibrary.simpleMessage("再検出"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN サーバー"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("カスタムサーバー"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "ホスト:ポート (例: stun.example.com:3478)",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "有効なホスト:ポートを入力してください",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("検出を開始"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT 検出"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "NAT タイプ、外部アドレス、UDP 接続性を検査",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT タイプ"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP ブロック"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("コーン NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("フルコーン NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("パブリック (NAT なし)"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "ポート制限コーン NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage("制限コーン NAT"),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("シンメトリック NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("不明"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "モーションフィードバック",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "より多くのアニメーションと触覚フィードバックを有効化",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("セッション"),
    "navTools": MessageLookupByLibrary.simpleMessage("ツール"),
    "network": MessageLookupByLibrary.simpleMessage("ネットワーク"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("ネットワーク関連設定を変更"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("ネットワーク検出"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "ネットワークエラーが発生しました。後でもう一度お試しください",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("ネットワーク修復"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "システムネットワーク検出アイコンの問題を修復",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("ネットワークインターフェース"),
    "networkLookup": MessageLookupByLibrary.simpleMessage("ネットワーク検索"),
    "networkLookupDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインや IP のルール・DNS・ルールセット・所在を確認",
    ),
    "networkMatch": MessageLookupByLibrary.simpleMessage("ネットワークマッチ"),
    "networkMatchCellular": MessageLookupByLibrary.simpleMessage(
      "モバイル通信（Android のみ）",
    ),
    "networkMatchCidr": MessageLookupByLibrary.simpleMessage("端末の LAN IP 範囲"),
    "networkMatchExampleDesc": MessageLookupByLibrary.simpleMessage(
      "端末の IP が 192.168.10.0/24 の範囲内、またはゲートウェイが 192.168.60.1 のときにプロキシを停止します",
    ),
    "networkMatchGateway": MessageLookupByLibrary.simpleMessage("ゲートウェイ IP"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "IP、CIDR または Gateway:IP/CIDR",
    ),
    "networkMatchIp": MessageLookupByLibrary.simpleMessage("端末の LAN IP"),
    "networkMatchRule": MessageLookupByLibrary.simpleMessage(
      "複数の条件は半角カンマで区切り、最大 5 件まで指定できます。いずれかに一致すると停止します。Gateway と Cellular は大文字と小文字を区別しません",
    ),
    "networkMatchTip": MessageLookupByLibrary.simpleMessage(
      "一致するネットワークに接続するとプロキシを停止し、離れると自動で再開します。ルーターなどにすでにプロキシがある環境向けです",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("通信速度"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("速度通知"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "通知バーに通信速度とサブスク情報を表示",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("ネットワークの種類"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("ニュートラル"),
    "newLogsCount": m73,
    "noAnimation": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "バックアップファイルが見つかりません",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("データがありません"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("ショートカットキーなし"),
    "noIcon": MessageLookupByLibrary.simpleMessage("アイコンなし"),
    "noInfo": MessageLookupByLibrary.simpleMessage("情報なし"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("条件に一致するログはありません"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("これ以上の情報はありません"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("ネットワークなし"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("非通信アプリ"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("接頭辞なし"),
    "noProxy": MessageLookupByLibrary.simpleMessage("プロキシなし"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("プロファイルを作成または追加してください"),
    "noResolve": MessageLookupByLibrary.simpleMessage("IP解決なし"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "ステータスを取得できませんでした",
    ),
    "noUsageData": MessageLookupByLibrary.simpleMessage("使用量統計なし"),
    "node": MessageLookupByLibrary.simpleMessage("ノード"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "共有リンク、Base64、YAML 断片に対応",
    ),
    "nodeDns": MessageLookupByLibrary.simpleMessage("ノードのプライベート DNS"),
    "nodeDnsDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のプライベート DNS 解決ポリシーを保持",
    ),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("ノード除外"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "指定キーワードに一致するノードを除外",
    ),
    "nodeExclusionExample": MessageLookupByLibrary.simpleMessage("残り|期限|剩余|到期"),
    "nodeExclusionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションが通信量や有効期限を表示するためのノードを取り除きます",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|香港|🇭🇰",
    ),
    "nodeExclusionRule": MessageLookupByLibrary.simpleMessage(
      "複数のキーワードはカンマではなく | で区切ります。正規表現も使えます。大文字と小文字を区別するため、HK は hk に一致しません",
    ),
    "nodeExclusionTip": MessageLookupByLibrary.simpleMessage(
      "名前にキーワードを含むノードを、すべてのプロファイルで非表示にします",
    ),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage("ファイルからノードを読み込む"),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage("有効なノードが見つかりません"),
    "nodeImportFullConfig": MessageLookupByLibrary.simpleMessage(
      "標準の共有リンクまたは YAML でインポートしてください",
    ),
    "nodeImportInnerFormat": MessageLookupByLibrary.simpleMessage(
      "標準の URI 共有リンクでインポートしてください",
    ),
    "nodeImportSkipped": m74,
    "nodeImportSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "通常のサブスクリンクはサブスクページからインポートしてください",
    ),
    "nodeImportUnsupportedScheme": m75,
    "nodeImportUnsupportedTransport": m76,
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "共有リンク、Base64、YAML に対応",
    ),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("ノードの接頭辞"),
    "nodePrefixValue": m77,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage("ノード共有 QR コードをスキャン"),
    "nodeRole": MessageLookupByLibrary.simpleMessage("ノードの用途"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("ノードを共有(URI)"),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("利用不可"),
    "nodesAdded": m78,
    "nodesSort": MessageLookupByLibrary.simpleMessage("ノードの並び替え"),
    "nonManagedRuleTip": MessageLookupByLibrary.simpleMessage(
      "ルールを追加しました（現在のプロファイルのみ）",
    ),
    "none": MessageLookupByLibrary.simpleMessage("なし"),
    "normalRange": MessageLookupByLibrary.simpleMessage("通常"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("非推奨"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("選択できないプロキシグループです"),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("未解除"),
    "notification": MessageLookupByLibrary.simpleMessage("通知"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("高優先度"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "通知を高優先度（フォアグラウンド）に設定",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "高優先度の通知は、一部のカスタムOSでバックグラウンド維持の問題を緩和できます。現在VPNが正常に動作している場合は無効のままにすることをお勧めします。有効にしますか？",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP時刻同期"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("NTP時刻同期サービスを使用"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("更新間隔"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("ポート"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("サーバー"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("ステータス"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("NTP時刻同期サービスを有効化"),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "ノードがありません。先に追加してください",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルがありません。追加してください",
    ),
    "nullTip": m79,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage("UDP 接続はありません"),
    "numberRangeInvalid": m80,
    "numberTip": m81,
    "oneColumn": MessageLookupByLibrary.simpleMessage("1列"),
    "onePerLineTip": MessageLookupByLibrary.simpleMessage(
      "1行に1件、完全なルールの貼り付けにも対応",
    ),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("オンラインパネル"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("アイコンのみ"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("サードパーティアプリのみ"),
    "onlyShow": m82,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("プロキシ通信のみ統計"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由の通信量のみカウント",
    ),
    "openDashboard": m83,
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("ゲートウェイを開く"),
    "openSettings": MessageLookupByLibrary.simpleMessage("設定を開く"),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("組織 / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("オプション"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage("組織 / ドメイン"),
    "other": MessageLookupByLibrary.simpleMessage("その他"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("拡張ツール"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("拡張ツールの設定を変更"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("アウトバウンドモード"),
    "overlayAddRoutingRules": MessageLookupByLibrary.simpleMessage(
      "ルーティングルールを追加",
    ),
    "overlayAutoConnect": MessageLookupByLibrary.simpleMessage("起動後すぐに接続"),
    "overlayAutoConnectDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシの起動時や設定の再読み込み後にすぐネットワークへ参加",
    ),
    "overlayCommentEasytierDhcp": MessageLookupByLibrary.simpleMessage(
      "IPv4 アドレスを自動割り当て（ipv4 で手動指定も可）",
    ),
    "overlayCommentEasytierNetwork": MessageLookupByLibrary.simpleMessage(
      "必須。他のデバイスと共通のネットワーク名とシークレット",
    ),
    "overlayCommentEasytierPeers": MessageLookupByLibrary.simpleMessage(
      "エントリーピア。自前サーバーのアドレスに変更可能",
    ),
    "overlayCommentHostname": MessageLookupByLibrary.simpleMessage(
      "ネットワーク内に表示されるデバイス名",
    ),
    "overlayCommentTailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "他のデバイスが公開するサブネットルートを受け入れる",
    ),
    "overlayCommentTailscaleAuthKey": MessageLookupByLibrary.simpleMessage(
      "任意。空欄のまま保存して状態カードからログイン",
    ),
    "overlayCommentZerotierNetwork": MessageLookupByLibrary.simpleMessage(
      "必須。ZeroTier コンソールから 16 文字のネットワーク ID をコピーして入力",
    ),
    "overlayConnect": MessageLookupByLibrary.simpleMessage("接続"),
    "overlayConnected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "overlayDevice": MessageLookupByLibrary.simpleMessage("このデバイス"),
    "overlayError": MessageLookupByLibrary.simpleMessage("エラー"),
    "overlayHelp": MessageLookupByLibrary.simpleMessage("使い方"),
    "overlayHelpEasytier1": MessageLookupByLibrary.simpleMessage(
      "他の端末と一致する network-name、network-secret、peers を入力して保存し、「ネットワーク状態」で「接続」をタップします",
    ),
    "overlayHelpEasytier2": MessageLookupByLibrary.simpleMessage(
      "Web ログインや承認は不要で、接続すると自端末の IP とピアが表示されます",
    ),
    "overlayHelpEasytier3": MessageLookupByLibrary.simpleMessage(
      "「ルーティングルールを追加」をタップしてネットワークのサブネットをこのノードへ向けます（IPv4 のみ対応）",
    ),
    "overlayHelpTailscale1": MessageLookupByLibrary.simpleMessage(
      "保存後、「ネットワーク状態」で「接続」をタップします（auth-key は空欄のままでも保存可能）",
    ),
    "overlayHelpTailscale2": MessageLookupByLibrary.simpleMessage(
      "「ログイン」をタップしてブラウザーで認証します（承認制の場合は管理コンソールで承認が必要）",
    ),
    "overlayHelpTailscale3": MessageLookupByLibrary.simpleMessage(
      "接続後、「ルーティングルールを追加」をタップして Tailnet のサブネットをこのノードへ向けます",
    ),
    "overlayHelpTitle": m84,
    "overlayHelpZerotier1": MessageLookupByLibrary.simpleMessage(
      "16 文字のネットワーク ID を入力して保存し、「ネットワーク状態」で「接続」をタップします",
    ),
    "overlayHelpZerotier2": MessageLookupByLibrary.simpleMessage(
      "プライベートネットワークでは ZeroTier コンソールで表示された端末 ID を承認してください",
    ),
    "overlayHelpZerotier3": MessageLookupByLibrary.simpleMessage(
      "承認されて接続されたら、「ルーティングルールを追加」をタップしてネットワークのアドレス範囲をこのノードへ向けます",
    ),
    "overlayIdle": MessageLookupByLibrary.simpleMessage("未起動、初回使用時に自動接続"),
    "overlayLogin": MessageLookupByLibrary.simpleMessage("ログイン"),
    "overlayNeedsApproval": MessageLookupByLibrary.simpleMessage("管理者の承認待ち"),
    "overlayNeedsLogin": MessageLookupByLibrary.simpleMessage("ログインが必要"),
    "overlayOffline": MessageLookupByLibrary.simpleMessage("オフライン"),
    "overlayOnline": MessageLookupByLibrary.simpleMessage("オンライン"),
    "overlayPeers": MessageLookupByLibrary.simpleMessage("ピア"),
    "overlayRelay": MessageLookupByLibrary.simpleMessage("リレー"),
    "overlayRoutes": MessageLookupByLibrary.simpleMessage("ネットワークルート"),
    "overlayRoutingTip": MessageLookupByLibrary.simpleMessage(
      "このネットワーク内のデバイスにアクセスするには、そのアドレスをこのノードへ送るルールを追加してください",
    ),
    "overlayRulesExist": MessageLookupByLibrary.simpleMessage(
      "ルーティングルールは既に存在します",
    ),
    "overlayStarting": MessageLookupByLibrary.simpleMessage("接続中"),
    "overlayStatus": MessageLookupByLibrary.simpleMessage("ネットワーク状態"),
    "overlayUnloaded": MessageLookupByLibrary.simpleMessage(
      "未読み込み、保存して注入すると有効になります",
    ),
    "overlayUnsupported": MessageLookupByLibrary.simpleMessage(
      "Standard 版でのみ対応しています",
    ),
    "override": MessageLookupByLibrary.simpleMessage("オーバーライド"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("プロキシ関連設定のオーバーライド"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("宛先アドレス上書き"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "スニッフィング結果で宛先アドレスを置換",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNSオーバーライド"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のDNS設定を上書き",
    ),
    "overrideDnsInactive": MessageLookupByLibrary.simpleMessage(
      "マネージドモードまたはオーバーライドスクリプトが有効な場合は内蔵の DNS を使用し、以下の上書きオプションは適用されません",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "実験的機能オーバーライド",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内の実験的設定を上書き",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("NTPオーバーライド"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のNTP設定を上書き",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("スニッファーオーバーライド"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のスニッファー設定を上書き",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("テストURL上書き"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("トンネルオーバーライド"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のトンネル設定を上書き",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "権限が拒否されました。アプリ一覧を取得できません。",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "インストール済みアプリ一覧を取得する権限が必要です。許可しますか？",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("パレット"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("IP直接接続の解析"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("IP直接接続を解析"),
    "password": MessageLookupByLibrary.simpleMessage("パスワード"),
    "paste": MessageLookupByLibrary.simpleMessage("貼り付け"),
    "phosphorIcons": MessageLookupByLibrary.simpleMessage("Phosphor アイコン"),
    "phosphorIconsDesc": MessageLookupByLibrary.simpleMessage(
      "モダンでシンプルな Phosphor アイコンを使用",
    ),
    "pianoWave": MessageLookupByLibrary.simpleMessage("ピアノウェーブ"),
    "pick": MessageLookupByLibrary.simpleMessage("選択"),
    "pin": MessageLookupByLibrary.simpleMessage("固定"),
    "pingTrace": MessageLookupByLibrary.simpleMessage("Ping と経路"),
    "pingTraceDesc": MessageLookupByLibrary.simpleMessage("遅延・パケットロス・経路を直接測定"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("WebDAVを連携してください"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "最初にシステムプロキシをオフにしてください",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "最初にTUNモードをオフにしてください",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "スクリプト名を入力してください",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "管理者パスワードを入力してください",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "ファイルをアップロードしてください",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "有効なQRコード画像をアップロードしてください",
    ),
    "port": MessageLookupByLibrary.simpleMessage("ポート"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "重複しないポート番号を入力してください",
    ),
    "portInUse": m85,
    "portTip": m86,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("ポーリングアワーグラス"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage(
      "リファインドグラス",
    ),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("電源スイッチ"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("DoHでHTTP/3を優先使用"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("キーを入力してください"),
    "preview": MessageLookupByLibrary.simpleMessage("プレビュー"),
    "privacyDesc": MessageLookupByLibrary.simpleMessage(
      "Bettbox は個人データを一切収集せず、すべてのデータはこの端末に保存されます。アクセスする可能性のある外部サービスは次のとおりです",
    ),
    "privacyNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "公開されている無料の外部 API を使い、現在の IP の所在地と詳細情報を調べます（サービスは変わることがあり、実際のリクエストが優先されます）\nオフにする方法：ホームのメニュー → 編集で「ネットワーク検出」を削除します",
    ),
    "privacyTitle": MessageLookupByLibrary.simpleMessage("プライバシー"),
    "privacyUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "公式の GitHub オープンソースリポジトリを使用し、サービスの起動後にのみ確認します。強制的な更新はありません",
    ),
    "privateIp": MessageLookupByLibrary.simpleMessage("プライベート / LAN IP アドレス"),
    "process": MessageLookupByLibrary.simpleMessage("プロセス"),
    "processPath": MessageLookupByLibrary.simpleMessage("プロセスパス"),
    "profile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("プロファイルとルール"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("有効な時間を指定してください"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("更新間隔を入力してください"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "プロファイルが変更されました。自動更新をオフにしますか？",
    ),
    "profileImportFailed": m87,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "設定名を入力してください",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルの解析エラー",
    ),
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage("ネットワーク設定の切り替え"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "有効なURLを入力してください",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "設定URLを入力してください",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("サブスク"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("プロファイル並び替え"),
    "progress": MessageLookupByLibrary.simpleMessage("プロセス"),
    "project": MessageLookupByLibrary.simpleMessage("プロジェクト"),
    "providers": MessageLookupByLibrary.simpleMessage("プロバイダー"),
    "providersCount": m88,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("都道府県 / 都市"),
    "proxies": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("プロキシノード"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("プロキシ設定"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("プロキシチェーン"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("プロキシ用DNS"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("ノードのドメイン解決"),
    "proxyPort": MessageLookupByLibrary.simpleMessage("プロキシポート"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("Clashのリスニングポート設定"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("プロキシプロバイダー"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("プロキシセット"),
    "pulse": MessageLookupByLibrary.simpleMessage("パルス"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("パルスグリッド"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("ハートビート"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QRコード"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションまたはノードの QR コードをスキャン",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("QUIC ECN無効化"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUICのECNを無効化",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("QUIC GSO無効化"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUICのGSOを無効化",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUICポート解析"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("高速レスポンス"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク変更時やノード切り替え時に接続を自動切断",
    ),
    "quickScore": MessageLookupByLibrary.simpleMessage("クイック評価"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("レインボー"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("リアルタイム速度"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("回収可能"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage("遅延履歴を記録"),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "測定結果をローカルに保存して健全度を算出（最大 7 日）。オフにすると全記録を削除",
    ),
    "recoveredProfiles": m89,
    "recoveredProfilesNoUrl": MessageLookupByLibrary.simpleMessage(
      "バックアップにプロファイルの URL が含まれていません。自動更新するにはプロファイルを編集して URL を追加してください",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("復元"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("すべてのデータを復元"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "現在のパスワードで復号して復元しました",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("プロファイルのみ復元"),
    "recoverySkipInvalidProfiles": MessageLookupByLibrary.simpleMessage(
      "以下のプロファイルは検証に失敗しました。確認するとこれらをスキップし、残りを復元します：",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("復元戦略"),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "既存を保持し、IDでバックアップを統合",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "既存を消去し、バックアップで完全置換",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("互換"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("上書き"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("復元成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redirポート"),
    "redo": MessageLookupByLibrary.simpleMessage("やり直し"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("アプリ一覧を更新"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "アプリ一覧を更新しますか？",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("正規表現"),
    "regenerate": MessageLookupByLibrary.simpleMessage("再生成"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage("正規表現の形式が無効です"),
    "regionExample": MessageLookupByLibrary.simpleMessage("トルコ|Turkey|🇹🇷"),
    "regionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "「トルコ 01」も「Turkey 02」もトルコに分類されます",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("地域グループ"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "該当ノードがない地域はグループを作成しません。どの地域にも該当しないノードは「其他节点」(その他のノード)に入ります",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("地域名"),
    "regionRule": MessageLookupByLibrary.simpleMessage(
      "複数のキーワードはカンマではなく | で区切ります。正規表現も使えます。大文字と小文字は区別しません",
    ),
    "regionTip": MessageLookupByLibrary.simpleMessage(
      "名前にいずれかのキーワードを含むノードが、この地域に分類されます",
    ),
    "registerWarp": MessageLookupByLibrary.simpleMessage("WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "Cloudflare WireGuard ランディングノードを作成",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage(
      "WARP の登録に失敗しました",
    ),
    "registerWarpTip": m90,
    "regularNode": MessageLookupByLibrary.simpleMessage("通常ノード"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "直接接続し、選択したプロキシグループに追加します",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("ブロック"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("残りデータ量"),
    "remote": MessageLookupByLibrary.simpleMessage("リモート"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVへデータをバックアップ",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("リモート宛先"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVからデータを復元",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("削除"),
    "rename": MessageLookupByLibrary.simpleMessage("名前変更"),
    "replace": MessageLookupByLibrary.simpleMessage("置換"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("すべて置換"),
    "request": MessageLookupByLibrary.simpleMessage("リクエスト"),
    "reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("アイコンキャッシュをリセット"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルのアイコンキャッシュをリセットしますか？アプリがリモートリンクから自動的に再取得するため、この操作は安全です。",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("本当にリセットしますか？"),
    "resources": MessageLookupByLibrary.simpleMessage("外部リソース"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("外部リソースやルールセットを表示"),
    "respectRules": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS接続でRules設定を適用",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("再起動"),
    "restartApp": MessageLookupByLibrary.simpleMessage("アプリ再起動"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage("カーネルを手動で再起動しますか？"),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("カーネル再起動"),
    "restartTip": MessageLookupByLibrary.simpleMessage("TUNの再起動後に有効化されます"),
    "restore": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage("内蔵版に戻す"),
    "retry": MessageLookupByLibrary.simpleMessage("再試行"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("右クリック"),
    "ring": MessageLookupByLibrary.simpleMessage("リング"),
    "ripple": MessageLookupByLibrary.simpleMessage("リップル"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("ローテーション"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("プレーンローテーション"),
    "routeAddCount": m91,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("開発ツール"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("金融・決済"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("ゲーム"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("SNS・通信"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("ストリーミング"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("テック"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "名前にカンマや改行は使用できません",
    ),
    "routeRemoveCount": m92,
    "routeTarget": MessageLookupByLibrary.simpleMessage("デフォルトの出口"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("プロキシチェーン"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage("確認したルール"),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS 解決"),
    "routeTraceDnsBy": m93,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage(
      "ターゲットは IP のため解決不要",
    ),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "照合中に IP 解決は不要でした",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("最終アウトバウンド"),
    "routeTraceHostsHit": m94,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("ターゲット"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "ダイレクトモード: すべて直接接続",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "グローバルモード: すべて GLOBAL を使用",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "一致するルールがなく DIRECT を使用",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("ルール照合"),
    "routeTraceRulesSummary": m95,
    "routeTraceRulesTotal": m96,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage(
      "ターゲットがないためスキップ",
    ),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage("PASS でスキップ"),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage("UDP 非対応のためスキップ"),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "プロキシが停止中のためルートを再現できません",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("DNS 解決を実行"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage(
      "最初の 3000 件のみ表示",
    ),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "このアウトバウンドは UDP 非対応",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage("確認したルールを表示"),
    "rule": MessageLookupByLibrary.simpleMessage("ルール"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("ルールを追加しました"),
    "ruleCount": m97,
    "ruleCountIncluded": m98,
    "ruleHits": MessageLookupByLibrary.simpleMessage("ルールヒット"),
    "ruleLinesIgnored": m99,
    "ruleProviders": MessageLookupByLibrary.simpleMessage("ルールプロバイダー"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "ruleScope": MessageLookupByLibrary.simpleMessage("適用範囲"),
    "ruleSets": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("グループの順序"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("ルールターゲット"),
    "ruleTypeDesc": m100,
    "ruleTypeName": m101,
    "rulesCount": MessageLookupByLibrary.simpleMessage("ルーティング規則"),
    "runTime": MessageLookupByLibrary.simpleMessage("稼働時間"),
    "runningMode": MessageLookupByLibrary.simpleMessage("実行モード"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("ランタイム設定"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("変更を保存しますか？"),
    "saveImage": MessageLookupByLibrary.simpleMessage("画像を保存"),
    "saveTip": MessageLookupByLibrary.simpleMessage("保存してもよろしいですか？"),
    "scopeGlobal": MessageLookupByLibrary.simpleMessage("すべて"),
    "scopeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "「オーバーライド有効化」に関係なく、すべてのプロファイルに適用されます。MATCH は現在のサブスクの既定の出口に従います",
    ),
    "scopeManaged": MessageLookupByLibrary.simpleMessage("マネージド"),
    "scopeManagedDesc": MessageLookupByLibrary.simpleMessage(
      "マネージドモードのすべてのプロファイルに適用されます",
    ),
    "scopeProfile": MessageLookupByLibrary.simpleMessage("現在のみ"),
    "scopeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "このプロファイルにのみ適用されます。「オーバーライド有効化」が必要です",
    ),
    "scoredCount": m102,
    "script": MessageLookupByLibrary.simpleMessage("オーバーライドスクリプト"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "JavaScript オーバーライドスクリプトを設定",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("その他の設定"),
    "search": MessageLookupByLibrary.simpleMessage("検索"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("アイコンを検索"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("ルールセットを検索"),
    "searchServices": MessageLookupByLibrary.simpleMessage("サービス名で検索"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "パスワードをクリップボードにコピーしました",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "バックアップバージョンの選択",
    ),
    "selectIcon": MessageLookupByLibrary.simpleMessage("アイコンを選択"),
    "selected": MessageLookupByLibrary.simpleMessage("選択済み"),
    "selectedCountTitle": m103,
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage("HWID を送信"),
    "serviceReady": MessageLookupByLibrary.simpleMessage("サービス準備完了"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("サービス稼働中"),
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "ファイルケーパビリティを付与できなかったため、setuid にフォールバックしました",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap がインストールされていないため、setuid にフォールバックしました",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "share": MessageLookupByLibrary.simpleMessage("共有"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("共有アドレス"),
    "show": MessageLookupByLibrary.simpleMessage("表示"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("非表示のグループを表示"),
    "showMenu": MessageLookupByLibrary.simpleMessage("メニューを開く"),
    "showPanel": MessageLookupByLibrary.simpleMessage("ウィンドウを表示"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("単独スイッチ表示"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "ホーム画面に独立スイッチを表示",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("コンパクト"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("ホバーパネル"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("表示までの遅延"),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage(
      "サイドバーのホバーカードを表示",
    ),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("表示項目"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "「ツール」ページ以外でのみ表示",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("サイレント起動"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "画面を表示せずバックグラウンドで起動",
    ),
    "singleNode": MessageLookupByLibrary.simpleMessage("単一ノード"),
    "size": MessageLookupByLibrary.simpleMessage("サイズ"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("証明書の検証をスキップ"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("除外ドメイン"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("除外宛先IP"),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("ローカル認証をスキップ"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage("ローカル端末の認証をスキップ"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("除外送信元IP"),
    "slow": MessageLookupByLibrary.simpleMessage("遅い"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("スマート自動停止"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "指定ネットワーク接続時にプロキシを停止",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "スマート自動停止サービス稼働中",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("遅延起動"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク接続完了後に起動",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("ネットワーク別に記録"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "オンにすると、現在のネットワーク種別ごとに記録を分け、より正確な Smart の引き継ぎを行います",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage("切り替え感度"),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("積極的"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "より性能の良いノードへ素早く切り替えます",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("バランス"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "安定性と速度のバランスを取ります",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("控えめ"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "現在のノードをできるだけ維持し、明らかに悪化したときだけ切り替えます",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("Smart 引き継ぎモード"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "オンにすると、Smart が算出した健全度でコアの url-test の切り替えを引き継ぎます",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("スニッフィングしたホスト"),
    "sniffer": MessageLookupByLibrary.simpleMessage("スニッファー"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("1行に1アドレス"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("ドメインスニッフィングの設定変更"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("1行に1ドメイン"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("ポート"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "例: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("ステータス"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "スニッフィングサービスを有効化",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socksポート"),
    "sort": MessageLookupByLibrary.simpleMessage("並び替え"),
    "source": MessageLookupByLibrary.simpleMessage("送信元"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("送信元IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊プロキシ"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊ルール"),
    "speedTest": MessageLookupByLibrary.simpleMessage("速度テスト"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("再測定"),
    "speedTestAverage": MessageLookupByLibrary.simpleMessage("平均"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage(
      "アウトバウンドを変更",
    ),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "すべての測定履歴を削除しますか？",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("接続中"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("接続方式"),
    "speedTestConnectionsDesc": m104,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage("未起動・直接接続で測定"),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "速度テストサーバーは公開されている第三者によって提供されています。Apple、Cloudflare、Speedtest by Ookla に感謝します。",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("使用データ量"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("測定時間"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "速度テストを利用できません",
    ),
    "speedTestErrorBlockedDesc": m105,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "アウトバウンドが利用可能か確認してから再試行してください。",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "ルールによりブロックされました",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "現在のルールでは測定ドメインが REJECT に割り当てられています。別のアウトバウンドを選んで再試行してください。",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "速度テストがタイムアウトしました",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "速度テストサービスに接続できません",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("出口ノード"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("測定履歴"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage("測定履歴はありません"),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "14 日間保存",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("ジッター"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage("負荷時遅延"),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("手動指定"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "モバイルデータ通信中です。1 回の測定で数百 MB を消費する場合があります。続行しますか？",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("マルチ"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("アウトバウンド"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("パケットロス"),
    "speedTestPeak": MessageLookupByLibrary.simpleMessage("最大"),
    "speedTestPickNode": MessageLookupByLibrary.simpleMessage("ノードを指定"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage("アウトバウンドを検出中…"),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 は QUIC (UDP) を使用し、使えない場合は HTTP/2 に、HTTP/2 も使えない場合は HTTP/1.1 に切り替えます",
    ),
    "speedTestProtocolFallback": m106,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("ネットワーク品質"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("準備完了"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("リアルタイム速度"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("応答性"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("ルーティング"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("測定サーバー"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Speedtest サーバーを自動選択",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("測定設定"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("シングル"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("測定開始"),
    "speedTestStreams": m107,
    "speedTestSwitchProvider": m108,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "システム DNS で解決",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "有効にすると、選択した速度テストサーバーを常にシステム DNS で解決します。特殊な直接接続テストが必要な場合に役立ちます",
    ),
    "spikeRate": MessageLookupByLibrary.simpleMessage("高遅延率"),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("スピンサークル"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("スピンライン"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("スクエアサークル"),
    "stability": MessageLookupByLibrary.simpleMessage("健全度"),
    "stabilityAvailabilityNote": m109,
    "stabilityGrade": m110,
    "stabilityNoRankHint": MessageLookupByLibrary.simpleMessage("測定を続けると順位を表示"),
    "stabilityPendingHint": m111,
    "stabilityRank": m112,
    "stabilityScore": MessageLookupByLibrary.simpleMessage("スコア"),
    "stabilityVariationNote": m113,
    "stackMode": MessageLookupByLibrary.simpleMessage("スタックモード"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "start": MessageLookupByLibrary.simpleMessage("開始"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage("オフ時のテキスト"),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("オン時のテキスト"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("アウトライン"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage(
      "表示のカスタマイズ",
    ),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("スタイル"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("淡色"),
    "startTest": MessageLookupByLibrary.simpleMessage("レイテンシテスト"),
    "startVpn": MessageLookupByLibrary.simpleMessage("起動中..."),
    "startup": MessageLookupByLibrary.simpleMessage("起動"),
    "status": MessageLookupByLibrary.simpleMessage("ステータス"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("オフにするとシステムDNSを使用します"),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("停止中..."),
    "storeFix": MessageLookupByLibrary.simpleMessage("ストア修復"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Google Playストアのダウンロード問題を修復",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("厳格ルーティング"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "TUNの厳格ルーティングモードを使用",
    ),
    "style": MessageLookupByLibrary.simpleMessage("スタイル"),
    "subRule": MessageLookupByLibrary.simpleMessage("サブルーール"),
    "subdomains": MessageLookupByLibrary.simpleMessage("サブドメイン"),
    "submit": MessageLookupByLibrary.simpleMessage("送信"),
    "success": MessageLookupByLibrary.simpleMessage("成功"),
    "supportedFormats": MessageLookupByLibrary.simpleMessage("対応形式"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("スイッチ"),
    "sync": MessageLookupByLibrary.simpleMessage("同期"),
    "syncAll": MessageLookupByLibrary.simpleMessage("すべて同期"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "アニメーションを他のページに同期",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("同期失敗"),
    "system": MessageLookupByLibrary.simpleMessage("システム"),
    "systemApp": MessageLookupByLibrary.simpleMessage("システムアプリ"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("システムフォント"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("システムプロキシの設定"),
    "tab": MessageLookupByLibrary.simpleMessage("タブ"),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage(
      "Tailnet に参加し、保存後にステータスカードからログイン",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP並列接続"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("TCPの同時並列接続を許可"),
    "testFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "testInterval": MessageLookupByLibrary.simpleMessage("テスト間隔"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "自動テストグループが遅延を測定する間隔",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("遅延許容差"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "自動テストグループの切り替え許容差を調整",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("テストURL"),
    "testing": MessageLookupByLibrary.simpleMessage("検出中"),
    "textScale": MessageLookupByLibrary.simpleMessage("テキスト倍率"),
    "theme": MessageLookupByLibrary.simpleMessage("テーマ"),
    "themeColor": MessageLookupByLibrary.simpleMessage("テーマカラー"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("テーマカラー関連の設定"),
    "themeMode": MessageLookupByLibrary.simpleMessage("テーマモード"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("今月"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("今週"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("トリプルバウンス"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3列"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("トリプルインアウト"),
    "tight": MessageLookupByLibrary.simpleMessage("タイト"),
    "time": MessageLookupByLibrary.simpleMessage("時間"),
    "tip": MessageLookupByLibrary.simpleMessage("ヒント"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("長すぎます（最大20文字）"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLSポート解析"),
    "today": MessageLookupByLibrary.simpleMessage("今日"),
    "toggle": MessageLookupByLibrary.simpleMessage("切替"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("トーナルスポット"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("ルールは最大5つまでです"),
    "toolConnectivityDesc": MessageLookupByLibrary.simpleMessage(
      "主要サービスの利用可否を検査、ノード一括検査に対応",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("履歴を消去"),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "ダウンロード・アップロード速度と遅延を測定",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("ツールボックス"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク診断・デバッグとユーティリティ",
    ),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "カードをタップしてサイズを変更、長押しでドラッグして並べ替え",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "カードをクリックしてサイズを変更、ドラッグで並べ替え",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage(
      "カードを選んで決定キーを押すとサイズを切り替えます",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("ツール"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("総通信量"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxyポート"),
    "traceroute": MessageLookupByLibrary.simpleMessage("トレースルート"),
    "tracerouteContinuous": MessageLookupByLibrary.simpleMessage("継続"),
    "tracerouteDone": MessageLookupByLibrary.simpleMessage("トレース完了"),
    "tracerouteHops": MessageLookupByLibrary.simpleMessage("ホップ数"),
    "tracerouteNoReply": MessageLookupByLibrary.simpleMessage("応答なし"),
    "tracerouteNotReached": MessageLookupByLibrary.simpleMessage(
      "対象に到達しませんでした",
    ),
    "traceroutePrivate": MessageLookupByLibrary.simpleMessage("プライベートアドレス"),
    "tracerouteQuick": MessageLookupByLibrary.simpleMessage("クイック"),
    "tracerouteReached": m114,
    "tracerouteReady": MessageLookupByLibrary.simpleMessage("対象を入力してトレースを開始"),
    "tracerouteResult": MessageLookupByLibrary.simpleMessage("トレース結果"),
    "tracerouteRound": m115,
    "tracerouteRounds": MessageLookupByLibrary.simpleMessage("ラウンド数"),
    "tracerouteRunning": MessageLookupByLibrary.simpleMessage("トレース中"),
    "tracerouteShort": MessageLookupByLibrary.simpleMessage("経路追跡"),
    "tracerouteStandard": MessageLookupByLibrary.simpleMessage("標準"),
    "tracerouteStart": MessageLookupByLibrary.simpleMessage("トレース開始"),
    "tracerouteTip": MessageLookupByLibrary.simpleMessage(
      "トレースルートはプロキシを経由せず、端末のネットワークインターフェースから直接 ICMP を送信し、ローカルネットワークの実際の経路を表示します。応答のないホップは通常ルーターが応答しないだけで、パケットロスではありません",
    ),
    "trafficDailyAvg": MessageLookupByLibrary.simpleMessage("日平均"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("ランキング"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "すべての通信量統計を削除しますか？",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "日・週・月ごとに通信量の具体的な行き先を確認",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("詳細を記録"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "ドメイン・プロセス・ノード・ルール別に記録します。オフにすると合計のみ記録します",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "既定ではオフです。オンにすると記録を開始し、データはこの端末にのみ保存されます",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage("通信量統計を有効化"),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage("データ保持期間"),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage("サイトアイコンを表示"),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "まず各サイトからアイコンを取得し、鮮明なアイコンがない場合は Google のアイコンサービスを使用してローカルに保存します",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("推移"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("通信量統計"),
    "trafficViewDay": MessageLookupByLibrary.simpleMessage("当日を見る"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("トレイクリック動作"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("トレイ拡張"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "システムトレイメニューでプロキシグループを操作",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("トレイアイコン反転"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "現在のトレイアイコンの色を反転設定",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "手動で再読み込みをお試しください",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("仮想NIC (TUN)"),
    "tunDesc": MessageLookupByLibrary.simpleMessage("TUNモードでデバイスの全通信を管理"),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "TUN仮想NIC機能の有効化には管理者（ROOT）権限が必要です",
    ),
    "tunForwardingConflict": m116,
    "tunStartFailed": m117,
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN 仮想ネットワークアダプター",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("トンネル"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("バインドアドレス"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "例: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("ポートフォワーディングを使用"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("転送リスト"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("例: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("プロキシ名"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("例: proxy（任意）"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("転送先アドレス"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "例: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("スキャン / LANインポート"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "スマホでスキャンまたはLAN経由でTVに設定をプッシュ",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "スマホのブラウザに直接入力も可能：",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "利用可能なLANが見つかりません。Wi-Fiを確認してください",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "スマホとTVが同じWi-Fiネットワークにあることを確認",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "対応するカメラまたはブラウザでQRコードをスキャン",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "Webページで購読URLを貼り付けまたは設定をアップロードしてプッシュ",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "設定がプッシュされました。インポート中...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage("スマホからのプッシュを待機中..."),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2列"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "現在のプロファイルを更新できません",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("未認証"),
    "undo": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("レイテンシの統一"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "ハンドシェイク等の追加レイテンシを除外",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("不明"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("固定を解除"),
    "unlocked": MessageLookupByLibrary.simpleMessage("完了"),
    "unnamed": MessageLookupByLibrary.simpleMessage("無題"),
    "unpin": MessageLookupByLibrary.simpleMessage("固定解除"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "アップデートのダウンロードに失敗しました",
    ),
    "updateDownloaded": MessageLookupByLibrary.simpleMessage(
      "新バージョンのダウンロードが完了しました",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "新バージョンをダウンロード中です",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "アップデートのインストールに失敗しました",
    ),
    "updateReadyAppTip": m118,
    "updateTime": MessageLookupByLibrary.simpleMessage("更新日時"),
    "updateTip": MessageLookupByLibrary.simpleMessage("アップグレードのお知らせ"),
    "upload": MessageLookupByLibrary.simpleMessage("送信"),
    "uriShareUnsupported": MessageLookupByLibrary.simpleMessage(
      "このノードは URI で共有できません",
    ),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("URLから設定を取得"),
    "urlTip": m119,
    "usageStyle": MessageLookupByLibrary.simpleMessage("使用量の表示"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("バー"),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage("同心リング"),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("リング"),
    "usageStyleSingle": MessageLookupByLibrary.simpleMessage("1行"),
    "useCustomUa": MessageLookupByLibrary.simpleMessage("指定した UA を使用"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "プロファイルごとのスクリプト",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Hostsを使用"),
    "useHttpsLink": MessageLookupByLibrary.simpleMessage("HTTPS リンクを使用"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("システムHostsを使用"),
    "userAuth": MessageLookupByLibrary.simpleMessage("ユーザー認証"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "認証ユーザーが設定されていません。LAN接続には資格情報が不要です",
    ),
    "username": MessageLookupByLibrary.simpleMessage("ユーザー名"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "ユーザー名にコロン（:）を含めることはできません",
    ),
    "value": MessageLookupByLibrary.simpleMessage("値"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("バイブラント"),
    "view": MessageLookupByLibrary.simpleMessage("表示"),
    "viewChangelog": MessageLookupByLibrary.simpleMessage("更新履歴を見る"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("詳細なIPデータを見る"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN関連の設定を変更"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VpnServiceで通信をルーティング",
    ),
    "vpnRouteTip": MessageLookupByLibrary.simpleMessage(
      "注意：Android では、このリストの IP 範囲は VPN Service を経由し、それ以外は自動的にバイパスされます",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN の起動に失敗しました。後でもう一度お試しください",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "VpnServiceにHTTPプロキシを添付",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("VPN再起動後に有効化されます"),
    "wakelock": MessageLookupByLibrary.simpleMessage("画面常時点灯"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "画面の自動消灯を防ぐ画面ウェイクロックを有効にします（CPUウェイクは使用しません）。バックグラウンド処理を維持したい場合に便利です。",
    ),
    "wallpaper": MessageLookupByLibrary.simpleMessage("パーソナル背景"),
    "wallpaperAdjust": MessageLookupByLibrary.simpleMessage("画像調整"),
    "wallpaperBlur": MessageLookupByLibrary.simpleMessage("ぼかし"),
    "wallpaperCards": MessageLookupByLibrary.simpleMessage("カード"),
    "wallpaperClear": MessageLookupByLibrary.simpleMessage("くっきり"),
    "wallpaperDecodeFailed": MessageLookupByLibrary.simpleMessage(
      "この画像を読み込めません",
    ),
    "wallpaperDesc": MessageLookupByLibrary.simpleMessage("アプリの背景と壁紙をカスタマイズ"),
    "wallpaperEditor": MessageLookupByLibrary.simpleMessage("エディター"),
    "wallpaperEffect": MessageLookupByLibrary.simpleMessage("効果"),
    "wallpaperEmpty": MessageLookupByLibrary.simpleMessage("壁紙が設定されていません"),
    "wallpaperFade": MessageLookupByLibrary.simpleMessage("壁紙のオーバーレイ"),
    "wallpaperFadeOut": MessageLookupByLibrary.simpleMessage("フェード"),
    "wallpaperFocus": MessageLookupByLibrary.simpleMessage("構図"),
    "wallpaperFocusDesc": MessageLookupByLibrary.simpleMessage("枠をドラッグして構図を調整"),
    "wallpaperFollow": MessageLookupByLibrary.simpleMessage("カードと同じ"),
    "wallpaperGallery": MessageLookupByLibrary.simpleMessage("ギャラリー"),
    "wallpaperImages": MessageLookupByLibrary.simpleMessage("画像"),
    "wallpaperLegible": MessageLookupByLibrary.simpleMessage("背景色の自動調整"),
    "wallpaperLegibleDesc": MessageLookupByLibrary.simpleMessage(
      "壁紙の色に応じて背景色を自動調整します",
    ),
    "wallpaperMuted": MessageLookupByLibrary.simpleMessage("やわらか"),
    "wallpaperNavBar": MessageLookupByLibrary.simpleMessage("下部ナビゲーションバー"),
    "wallpaperOpacity": MessageLookupByLibrary.simpleMessage("不透明度"),
    "wallpaperOriginal": MessageLookupByLibrary.simpleMessage("オリジナル"),
    "wallpaperPages": MessageLookupByLibrary.simpleMessage("適用範囲"),
    "wallpaperPick": MessageLookupByLibrary.simpleMessage("画像を選択"),
    "wallpaperProfilePages": MessageLookupByLibrary.simpleMessage("サブスクのサブページ"),
    "wallpaperProxyPages": MessageLookupByLibrary.simpleMessage("プロキシのサブページ"),
    "wallpaperRemove": MessageLookupByLibrary.simpleMessage("壁紙を削除"),
    "wallpaperSeparate": MessageLookupByLibrary.simpleMessage("画像ごとに設定を保存"),
    "wallpaperSeparateDesc": MessageLookupByLibrary.simpleMessage(
      "壁紙ごとに調整と効果を個別に記憶します",
    ),
    "wallpaperSettingPages": MessageLookupByLibrary.simpleMessage("アプリ設定"),
    "wallpaperShownPages": MessageLookupByLibrary.simpleMessage("表示するページ"),
    "wallpaperSidebar": MessageLookupByLibrary.simpleMessage("サイドバー"),
    "wallpaperSidebarCard": MessageLookupByLibrary.simpleMessage("フローティングカード"),
    "wallpaperSidebarFade": MessageLookupByLibrary.simpleMessage("ソフトミスト"),
    "wallpaperSidebarStyle": MessageLookupByLibrary.simpleMessage("サイドバーのスタイル"),
    "wallpaperSidebarTitleBar": MessageLookupByLibrary.simpleMessage(
      "サイドバーとタイトルバー",
    ),
    "wallpaperTitleFade": MessageLookupByLibrary.simpleMessage("上部のオーバーレイ"),
    "wallpaperTooLarge": MessageLookupByLibrary.simpleMessage(
      "画像が大きすぎます。5000 万画素以下の画像か JPEG を選んでください",
    ),
    "wallpaperToolPages": MessageLookupByLibrary.simpleMessage("ツールボックスのサブページ"),
    "wallpaperTop": MessageLookupByLibrary.simpleMessage("上部のみ"),
    "wallpaperVeil": MessageLookupByLibrary.simpleMessage("ページのオーバーレイ"),
    "wallpaperVeilDesc": MessageLookupByLibrary.simpleMessage(
      "コンテンツページを読みやすくします",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("ワンダリングキューブ"),
    "wave": MessageLookupByLibrary.simpleMessage("ウェーブ"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("ウェーブスピナー"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV設定"),
    "webDAVTip": m120,
    "whitelist": MessageLookupByLibrary.simpleMessage("ホワイトリスト"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("ホワイトリストモード"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("システムへ適用"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("管理者権限が必要です"),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "ファイルシステムがファイルケーパビリティ（xattr）に対応していないため、setuid にフォールバックしました",
    ),
    "years": m121,
    "zerotierDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク ID で ZeroTier ネットワークに参加",
    ),
  };
}
