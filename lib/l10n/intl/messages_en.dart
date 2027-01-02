// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(count, skipped) =>
      "Items to add: ${count}, already existing: ${skipped}";

  static String m1(count) => "Items to add: ${count}";

  static String m2(log) => "Analyze Bettbox (Mihomo) log: ${log}";

  static String m3(error) => "Auto backup failed: ${error}";

  static String m4(minutes) =>
      "The interval cannot be shorter than ${minutes} minutes";

  static String m5(count) => "${count} failed";

  static String m6(message) => "Last generation failed: ${message}";

  static String m7(count) => "You can merge up to ${count} subscriptions";

  static String m8(count) => "${count} nodes";

  static String m9(proxies, duplicates, time) =>
      "${proxies} nodes · ${duplicates} duplicates removed · ${time}";

  static String m10(count) => "${count} profiles merged";

  static String m11(value) => "Avg ${value}";

  static String m12(count) =>
      "${Intl.plural(count, one: 'day', other: 'days')}";

  static String m13(mode) =>
      "${Intl.select(mode, {'bars': 'Bars', 'other': 'Dots'})}";

  static String m14(count, start, end) => "${count} tests · ${start} – ${end}";

  static String m15(size, count) =>
      "${size} on disk · ${count} records in this profile";

  static String m16(count) => "Delete ${count} selected items?";

  static String m17(count) =>
      "${Intl.plural(count, one: 'Its ${count} node will also be deleted', other: 'Its ${count} nodes will also be deleted')}";

  static String m18(label) =>
      "This profile is part of \"${label}\". Deleting it removes it from the merged subscription.";

  static String m19(label) => "Delete selected ${label}?";

  static String m20(count) =>
      "${Intl.plural(count, one: 'Also remove ${count} associated routing rule', other: 'Also remove ${count} associated routing rules')}";

  static String m21(label) => "Delete current ${label}?";

  static String m22(range) => "Virtual addresses from ${range}";

  static String m23(domains) => "Always used for ${domains}";

  static String m24(code) => "Used when the result is not in ${code}";

  static String m25(cidr) => "Used when the result is in ${cidr}";

  static String m26(count) => "Blacklist · ${count} entries";

  static String m27(count) => "Rules · ${count} entries";

  static String m28(count) => "Whitelist · ${count} entries";

  static String m29(ips) => "Connection uses the Hosts address ${ips}";

  static String m30(domain) => "Mapped to ${domain}";

  static String m31(count) => "and ${count} more";

  static String m32(match) => "Matched ${match}";

  static String m33(reason) => "Fake-IP · ${reason}: will return the real IP";

  static String m34(reason, range) =>
      "Fake-IP · ${reason}: will return a virtual address from ${range}";

  static String m35(ips) => "Matched Hosts: will return ${ips}";

  static String m36(outbound) =>
      "Final outbound \"${outbound}\", the node resolves the domain";

  static String m37(outbound) =>
      "Final outbound \"${outbound}\", the node connects to the Hosts address";

  static String m38(index) => "Rule #${index}";

  static String m39(label) => "${label} cannot be empty";

  static String m40(label) => "${label} already exists";

  static String m41(name) => "Front ${name} is missing, connecting directly";

  static String m42(name) => "About ${name}";

  static String m43(count) =>
      "${Intl.plural(count, one: '${count} hit', other: '${count} hits')}";

  static String m44(count) =>
      "${Intl.plural(count, one: 'hour', other: 'hours')}";

  static String m45(count) => "${count} icons";

  static String m46(inbound, user) => "${inbound} (user ${user})";

  static String m47(value) => "Not a valid IP or subnet: ${value}";

  static String m48(score) =>
      "Scamalytics can see web traffic from this IP directly. The score of ${score} reflects the share of that traffic suspected to be fraudulent.";

  static String m49(score, isp) =>
      "Scamalytics can\'t see web traffic from this IP directly. The score of ${score} is estimated from the overall risk of IPs operated by ${isp}.";

  static String m50(code) => "The server rejected the test (error ${code})";

  static String m51(lost, total) => "${lost}/${total} packets";

  static String m52(name) => "Scanned: ${name}";

  static String m53(value) => "${value} s";

  static String m54(port) => "Listening on port ${port}";

  static String m55(count) => "${count} streams";

  static String m56(count) => "${count}";

  static String m57(count) => "${count} bytes";

  static String m58(address) => "From ${address}";

  static String m59(count) =>
      "Showing the latest ${count}. Copy the result to see all";

  static String m60(min, avg, max, jitter) =>
      "Round trip: min ${min} / avg ${avg} / max ${max} / jitter ${jitter} ms";

  static String m61(target) => "Ping statistics for ${target}";

  static String m62(sent, received, lost, loss) =>
      "Sent ${sent}, received ${received}, lost ${lost} (${loss}% loss)";

  static String m63(level) =>
      "${level} mode is for network debugging; turn it off for daily use";

  static String m64(enabled, total) => "${enabled} of ${total} enabled";

  static String m65(done, total, unlocked) =>
      "${done}/${total} tested · ${unlocked} available";

  static String m66(value) => "Median ${value}ms";

  static String m67(size) => "Freed ${size}";

  static String m68(index) => "Merged subscription ${index}";

  static String m69(count) =>
      "${Intl.plural(count, one: 'minute', other: 'minutes')}";

  static String m70(count) =>
      "${Intl.plural(count, one: 'month', other: 'months')}";

  static String m71(count) => "${count} entries";

  static String m72(ip) => "via ${ip}";

  static String m73(count) => "${count} new logs";

  static String m74(count) => "Skipped ${count} invalid nodes";

  static String m75(scheme) => "${scheme}:// links aren\'t supported yet";

  static String m76(name) => "${name} isn\'t supported by the current core";

  static String m77(prefix) => "Node prefix: ${prefix}";

  static String m78(count, label) => "Added ${count} nodes to ${label}";

  static String m79(label) => "No ${label}";

  static String m80(min, max) => "Enter a whole number from ${min} to ${max}";

  static String m81(label) => "${label} must be a number";

  static String m82(label) => "Only ${label}";

  static String m83(name) => "Open ${name}";

  static String m84(name) => "${name} Guide";

  static String m85(port) =>
      "Port ${port} is already in use. Change the port, or close the other app using it";

  static String m86(label) =>
      "${label} must be between 1024 and 49151, 0 to disable";

  static String m87(statusCode) =>
      "Failed to import profile. Please check your network status or try resetting the subscription link ( HTTP error code: ${statusCode} )";

  static String m88(count) =>
      "${Intl.plural(count, one: '${count} provider', other: '${count} providers')}";

  static String m89(count) => "Restored ${count} profiles";

  static String m90(terms) =>
      "A new WARP device will be registered with Cloudflare. By continuing you agree to ${terms}.";

  static String m91(count) => "Add ${count}";

  static String m92(count) => "Remove ${count}";

  static String m93(index, time) => "Resolved by rule #${index} · ${time} ms";

  static String m94(ips) => "Hosts hit: ${ips}";

  static String m95(total, index) => "${total} rules, matched #${index}";

  static String m96(total) => "${total} rules";

  static String m97(count) => "${count} rules";

  static String m98(count, group) =>
      "${count} rules, included in the ${group} group";

  static String m99(count) =>
      "${count} lines ignored: unsupported type or missing rule set";

  static String m100(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': 'Matches the domain and all its subdomains, e.g. google.com also matches www.google.com', 'DOMAIN': 'Matches only this exact domain, e.g. google.com does not match www.google.com', 'DOMAIN_KEYWORD': 'Matches any domain that contains the keyword, e.g. google', 'DOMAIN_WILDCARD': 'Matches domains by wildcard: * for any characters, ? for one character, e.g. *.google.com', 'DOMAIN_REGEX': 'Matches domains with a regular expression', 'GEOSITE': 'Matches domains in a GeoSite category, e.g. google or cn', 'IP_CIDR': 'Matches destination IPs in a range, e.g. 192.168.1.0/24; a single IP uses /32, or /128 for IPv6', 'IP_SUFFIX': 'Matches IPs whose last bits are the same, e.g. 8.8.8.8/24 compares the last 24 bits', 'IP_ASN': 'Matches the autonomous system number of the destination IP, e.g. 13335', 'GEOIP': 'Matches the country or region code of the destination IP, e.g. CN', 'SRC_IP_CIDR': 'Matches the source IP of the connection by range, e.g. 192.168.1.0/24', 'SRC_IP_SUFFIX': 'Matches source IPs whose last bits are the same', 'SRC_IP_ASN': 'Matches the autonomous system number of the source IP', 'SRC_GEOIP': 'Matches the country or region code of the source IP', 'PROCESS_NAME': 'Matches the process name; on Android this is the app package name', 'PROCESS_NAME_WILDCARD': 'Matches process names by wildcard: * for any characters, ? for one character', 'PROCESS_NAME_REGEX': 'Matches process names with a regular expression', 'PROCESS_PATH': 'Matches the full path of the process executable', 'PROCESS_PATH_WILDCARD': 'Matches process paths by wildcard: * for any characters, ? for one character', 'PROCESS_PATH_REGEX': 'Matches process paths with a regular expression', 'UID': 'Matches the Linux user ID of the process; ranges allowed, e.g. 1000-1999', 'DST_PORT': 'Matches the destination port; separate with / and use - for ranges, e.g. 80/443/8000-9000', 'SRC_PORT': 'Matches the source port; separate with / and use - for ranges', 'NETWORK': 'Matches the transport protocol: tcp or udp', 'IN_PORT': 'Matches the local inbound listening port', 'IN_TYPE': 'Matches the inbound type, e.g. HTTP, SOCKS5 or TUN; separate multiple with /', 'IN_NAME': 'Matches the inbound listener name; separate multiple with /', 'IN_USER': 'Matches the username used to sign in to the inbound; separate multiple with /', 'DSCP': 'Matches the DSCP mark in the IP header, from 0 to 63', 'RULE_SET': 'Matches the content of a rule provider', 'AND': 'Matches when every sub-rule matches, e.g. ((DOMAIN,baidu.com),(NETWORK,UDP))', 'OR': 'Matches when any sub-rule matches, e.g. ((NETWORK,UDP),(DST-PORT,443))', 'NOT': 'Matches when the sub-rule does not match, e.g. ((DOMAIN,baidu.com))', 'SUB_RULE': 'When the condition matches, continues with the chosen sub rule set, e.g. (NETWORK,TCP)', 'MATCH': 'Matches all traffic; rules after it never take effect', 'other': '${type}'})}";

  static String m101(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': 'Domain suffix', 'DOMAIN': 'Full domain', 'DOMAIN_KEYWORD': 'Domain keyword', 'DOMAIN_WILDCARD': 'Domain wildcard', 'DOMAIN_REGEX': 'Domain regex', 'GEOSITE': 'GeoSite', 'IP_CIDR': 'IP range', 'IP_SUFFIX': 'IP suffix', 'IP_ASN': 'IP ASN', 'GEOIP': 'GeoIP', 'SRC_IP_CIDR': 'Source IP range', 'SRC_IP_SUFFIX': 'Source IP suffix', 'SRC_IP_ASN': 'Source IP ASN', 'SRC_GEOIP': 'Source GeoIP', 'PROCESS_NAME': 'Process name', 'PROCESS_NAME_WILDCARD': 'Process name wildcard', 'PROCESS_NAME_REGEX': 'Process name regex', 'PROCESS_PATH': 'Process path', 'PROCESS_PATH_WILDCARD': 'Process path wildcard', 'PROCESS_PATH_REGEX': 'Process path regex', 'UID': 'User ID', 'DST_PORT': 'Destination port', 'SRC_PORT': 'Source port', 'NETWORK': 'Network type', 'IN_PORT': 'Inbound port', 'IN_TYPE': 'Inbound type', 'IN_NAME': 'Inbound name', 'IN_USER': 'Inbound user', 'DSCP': 'DSCP', 'RULE_SET': 'Rule set', 'AND': 'Logical AND', 'OR': 'Logical OR', 'NOT': 'Logical NOT', 'SUB_RULE': 'Sub rule', 'MATCH': 'Match all', 'other': '${type}'})}";

  static String m102(count, total) => "Scored ${count} / ${total}";

  static String m103(count) => "${count} items selected";

  static String m104(count) =>
      "Multi uses ${count} parallel connections to saturate bandwidth";

  static String m105(provider) =>
      "The outbound may be blocking ${provider} speed tests. Switch the test source or the outbound.";

  static String m106(protocol, fallback) =>
      "${protocol} unavailable, fell back to ${fallback}";

  static String m107(count) => "${count} connections";

  static String m108(provider) => "Switch to ${provider}";

  static String m109(kind) =>
      "${Intl.select(kind, {'high': 'Reliable', 'low': 'Some fails', 'other': 'Many fails'})}";

  static String m110(grade) =>
      "${Intl.select(grade, {'excellent': 'Excellent', 'good': 'Good', 'fair': 'Fair', 'poor': 'Poor', 'other': 'Pending'})}";

  static String m111(count) =>
      "${Intl.plural(count, one: '${count} more test', other: '${count} more tests')}";

  static String m112(rank, total) => "Rank ${rank}/${total}";

  static String m113(kind) =>
      "${Intl.select(kind, {'steady': 'steady', 'jittery': 'variable', 'other': 'laggy'})}";

  static String m114(hops) => "Reached in ${hops} hops";

  static String m115(round, count) => "Round ${round} / ${count}";

  static String m116(name) =>
      "IPv4 forwarding is enabled on \"${name}\" (usually because Windows Mobile Hotspot is on), so IPv4 connections are expected to fail in TUN mode. Turn off Mobile Hotspot first; if that does not help, run this in an administrator PowerShell:";

  static String m117(reason) => "Failed to start the TUN adapter: ${reason}";

  static String m118(appName) =>
      "The new version package is ready. To keep the service safe, the running ${appName} will be closed before upgrading. Confirm to start the installation.";

  static String m119(label) => "${label} must be a URL";

  static String m120(name) =>
      "Enter the WebDAV details from your storage provider. Backups are saved in its ${name} folder, and turning on AES encryption for backups is recommended";

  static String m121(count) =>
      "${Intl.plural(count, one: 'year', other: 'years')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Access Control"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Only route selected apps through VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "App allowlist and blocklist",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Exclude selected apps from VPN",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "actionStyle": MessageLookupByLibrary.simpleMessage("Button style"),
    "actionStyleCapsule": MessageLookupByLibrary.simpleMessage("Capsule"),
    "actionStyleCircle": MessageLookupByLibrary.simpleMessage("Circles"),
    "actionStyleGroup": MessageLookupByLibrary.simpleMessage("Grouped"),
    "action_mode": MessageLookupByLibrary.simpleMessage("Switch Mode"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("System Proxy"),
    "action_start": MessageLookupByLibrary.simpleMessage("Start/Stop"),
    "action_tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "action_view": MessageLookupByLibrary.simpleMessage("Show/Hide"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Goroutines"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("Add members"),
    "addItemsSkippedTip": m0,
    "addItemsTip": m1,
    "addNode": MessageLookupByLibrary.simpleMessage("Add node"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Add from the clipboard, a QR code, a file or manual input, or register WARP",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add Profile"),
    "addRegion": MessageLookupByLibrary.simpleMessage("Add Region"),
    "addRoute": MessageLookupByLibrary.simpleMessage("Manage routes"),
    "addRule": MessageLookupByLibrary.simpleMessage("Add Rule"),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("Add rule set"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("Add Forwarding"),
    "addUser": MessageLookupByLibrary.simpleMessage("Add User"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "Append to Original Rules",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid WebDAV address",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "Admin Auto-Launch",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Auto-start with admin privileges",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage(
      "Advanced Settings",
    ),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "Cipher Text (-----BEGIN AGE ENCRYPTED FILE-----)",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "Decryption failed",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "Encryption failed",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "File too large (8 MB max)",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("New Key Pair"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "Enter content or choose a file",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key Tool"),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "Post-quantum hybrid key. Stronger, but the public key is much longer and requires age v1.3 or later.",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519 Key pair generated, please keep it safe",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("Key type"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage(
      "Content is not Age encrypted",
    ),
    "ageOutput": MessageLookupByLibrary.simpleMessage("Result"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("Plain Text"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage(
      "Age Private Key",
    ),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter a correct Age private key first",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age Public Key"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "Add at least one recipient public key",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage(
      "Recipient Public Keys",
    ),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "One age1… key per line, multiple allowed",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid Age secret key (must start with AGE-SECRET-KEY-)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Age Secret Key (Optional)",
    ),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("Decrypt"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("Encrypt"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("Keys"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age Encrypt / Decrypt"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "Generate keys, encrypt or decrypt text and configs",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "Everything runs locally. Private keys are never stored or uploaded.",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("Use to Encrypt"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage(
      "Use Current Profile Key",
    ),
    "ago": MessageLookupByLibrary.simpleMessage(" ago"),
    "agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "allApps": MessageLookupByLibrary.simpleMessage("All Apps"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("Allocated"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("Allow Bypassing VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Allow specific apps to bypass VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Allow LAN"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Allow LAN access to proxy",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "Already in whitelist",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("Title Buttons"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "Always show top-right title bar buttons",
    ),
    "analyzeLogPrompt": m2,
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "App Access Control",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("App-related settings"),
    "appIconStyle": MessageLookupByLibrary.simpleMessage("Icon Style"),
    "appIconStyleDesc": MessageLookupByLibrary.simpleMessage(
      "Customize application icon visual style",
    ),
    "appNotInstalled": MessageLookupByLibrary.simpleMessage(
      "App is not installed",
    ),
    "application": MessageLookupByLibrary.simpleMessage("Application"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Modify application settings",
    ),
    "applyManaged": MessageLookupByLibrary.simpleMessage(
      "Apply to managed profiles",
    ),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to all profiles in managed mode at the same time",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("Authorized"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("Auto Backup"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Auto back up on profile changes",
    ),
    "autoBackupFailed": m3,
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "Auto backed up to WebDAV",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Auto Check Updates",
    ),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Check for updates after the service starts",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Auto-Close Connections",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Close connections when switching nodes",
    ),
    "autoDownloadUpdate": MessageLookupByLibrary.simpleMessage(
      "Auto Download Updates",
    ),
    "autoDownloadUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Download new versions in the background",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Auto Launch"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Launch on system startup",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Auto Run"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Connect on app launch",
    ),
    "autoScroll": MessageLookupByLibrary.simpleMessage("Auto Scroll"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("Pin Expanded"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Auto Update"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto update interval (min)",
    ),
    "autoUpdateIntervalMin": m4,
    "autoUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "The subscription is checked and updated automatically when you open the app or bring it back to the foreground",
    ),
    "availability": MessageLookupByLibrary.simpleMessage("Availability"),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "backgroundDownload": MessageLookupByLibrary.simpleMessage(
      "Download in Background",
    ),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage(
      "Card Watermark",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Backup"),
    "backupAll": MessageLookupByLibrary.simpleMessage("Back Up All Data"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "Backup & Restore",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Sync data via WebDAV or locally",
    ),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "Backup encrypted with AES-256",
    ),
    "backupFileInvalid": MessageLookupByLibrary.simpleMessage(
      "Backup file is corrupted or invalid",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("Backup Password"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256 encrypted, leave blank for none",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "This backup is encrypted, please enter the password",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "Only English letters, digits and symbols are supported",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "Incorrect backup password",
    ),
    "backupProfiles": MessageLookupByLibrary.simpleMessage(
      "Back Up Profiles Only",
    ),
    "backupScopeAllDesc": MessageLookupByLibrary.simpleMessage(
      "Profiles and all app settings",
    ),
    "backupScopeProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "Subscriptions, override scripts, nodes and managed mode",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("Backup Successful"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("Core Configuration"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "Global core settings",
    ),
    "batchDelete": MessageLookupByLibrary.simpleMessage("Batch delete"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Battery Optimization",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Request battery optimization whitelist",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Bind"),
    "blacklist": MessageLookupByLibrary.simpleMessage("Blacklist"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Blacklist Mode"),
    "blockComment": MessageLookupByLibrary.simpleMessage("Comment"),
    "builtIn": MessageLookupByLibrary.simpleMessage("Built-in"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("Subscription link"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "Import as a new subscription and add it",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("Collapse members"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "When enabled, only merged subscription info is shown in the list; tap the bottom-right corner of the card to expand or collapse",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "Identical nodes are kept once, earlier members first",
    ),
    "bundleExpand": MessageLookupByLibrary.simpleMessage("Expand"),
    "bundleFailures": m5,
    "bundleMemberFailed": m6,
    "bundleMemberLimit": m7,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("Members"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "Tap to change the node prefix, drag to reorder",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage(
      "Add at least one member",
    ),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage(
      "Pending import",
    ),
    "bundleProxies": m8,
    "bundleReportDesc": m9,
    "bundleSummary": m10,
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Bypass Domain"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Active only when System Proxy is on",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Bypass Private Network",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Automatically bypass private network IP addresses",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("Cache Algorithm"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Cache corrupted. Clear it?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Camera Permission Denied",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Camera permission is required to scan QR codes. Please grant it in settings.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Show System Apps",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Deselect All"),
    "cancelSelectAllConfirm": MessageLookupByLibrary.simpleMessage(
      "Deselect the currently selected apps?",
    ),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("All"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("China Direct"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("Crypto"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("Developer"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("Gaming Center"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("Social Platforms"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("Streaming"),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "chasingDots": MessageLookupByLibrary.simpleMessage("Chasing Dots"),
    "checkError": MessageLookupByLibrary.simpleMessage("Check Failed"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("Timeout"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "Please add a profile first",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Check for Updates"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "Already on the latest version",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage(
      "Please check that the URL is correct",
    ),
    "checking": MessageLookupByLibrary.simpleMessage("Checking..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage(
      "Choose a node or group",
    ),
    "circle": MessageLookupByLibrary.simpleMessage("Circle"),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("Clear Cache"),
    "clearData": MessageLookupByLibrary.simpleMessage("Clear Data"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "This operation will reset the application. Please make backups. Are you sure you want to continue?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage(
      "Dangerous Operation",
    ),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("Clear history"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "Latency history for all profiles will be deleted. This cannot be undone",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("Clear filters"),
    "clipboard": MessageLookupByLibrary.simpleMessage("Clipboard"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Recognize subscription links or node share links",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Export to Clipboard",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Import from Clipboard",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeAll": MessageLookupByLibrary.simpleMessage("Close All"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage(
      "the Cloudflare Terms of Service",
    ),
    "collapse": MessageLookupByLibrary.simpleMessage("Collapse"),
    "color": MessageLookupByLibrary.simpleMessage("Color"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Color Schemes"),
    "columns": MessageLookupByLibrary.simpleMessage("Columns"),
    "compatible": MessageLookupByLibrary.simpleMessage("Compatible Mode"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling this mode may limit some features, but provides full Clash support",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage(
      "Concurrency Limit",
    ),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "Maximum concurrent delay tests",
    ),
    "configInfo": MessageLookupByLibrary.simpleMessage("Config info"),
    "configShareYaml": MessageLookupByLibrary.simpleMessage(
      "Share config (YAML)",
    ),
    "configViewEdit": MessageLookupByLibrary.simpleMessage(
      "View config (edit)",
    ),
    "configViewReadOnly": MessageLookupByLibrary.simpleMessage(
      "View config (read-only)",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "connection": MessageLookupByLibrary.simpleMessage("Active"),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("Active"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("Closed"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "View active and closed connections",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("Connections Sort"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivity:"),
    "connectivityTest": MessageLookupByLibrary.simpleMessage(
      "Connectivity test",
    ),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "Check whether this node\'s route is working",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("Contact Me"),
    "content": MessageLookupByLibrary.simpleMessage("Content"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Content"),
    "continent": MessageLookupByLibrary.simpleMessage("Continent"),
    "contributors": MessageLookupByLibrary.simpleMessage(
      "Contributors (Random Order)",
    ),
    "controlSecret": MessageLookupByLibrary.simpleMessage("Control Secret"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API access password",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "Copied to clipboard",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copy Environment Variable",
    ),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copy Successful"),
    "core": MessageLookupByLibrary.simpleMessage("Core"),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "Core authorization did not take effect: the running core lacks CAP_NET_ADMIN, TUN may fail",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("Core Info"),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "The core is on a filesystem mounted with nosuid, so file capabilities and setuid cannot take effect",
    ),
    "coreMountNosuidAppImage": MessageLookupByLibrary.simpleMessage(
      "The core is on a filesystem mounted with nosuid, so the AppImage cannot enable TUN. Install the deb or rpm package instead",
    ),
    "coreMountReadOnly": MessageLookupByLibrary.simpleMessage(
      "The app is running from a read-only location, so TUN cannot be enabled. Move it to the Applications folder and reopen it",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Core Status"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("Suspended"),
    "country": MessageLookupByLibrary.simpleMessage("Country"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("Country / Region"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash Test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "creationTime": MessageLookupByLibrary.simpleMessage("Creation Time"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("Cube Grid"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("Current"),
    "custom": MessageLookupByLibrary.simpleMessage("Custom"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "Custom Title",
    ),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage(
      "Custom rule set URL",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage(
      "Custom Rule Switch",
    ),
    "customUrl": MessageLookupByLibrary.simpleMessage("Custom URL"),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("Dancing Square"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Home"),
    "dashboardAverage": m11,
    "dashboardPanel": MessageLookupByLibrary.simpleMessage("Dashboard"),
    "dashboardPanelHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "Access the encrypted online panel by default",
    ),
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "days": m12,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("Gateway"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Default Nameserver",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve DNS servers",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("Default Sort"),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delayAllFailed": MessageLookupByLibrary.simpleMessage("All tests failed"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("Delay Animation"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "Customize animation during delay testing",
    ),
    "delayChartMode": m13,
    "delayChartNow": MessageLookupByLibrary.simpleMessage("Now"),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage("No records yet"),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage(
      "Latency history is off",
    ),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "When on, each test result is stored locally to draw trends and score health, kept up to 7 days",
    ),
    "delayHistorySettings": MessageLookupByLibrary.simpleMessage(
      "Health Settings",
    ),
    "delayHistorySummary": m14,
    "delayHistoryUsage": m15,
    "delaySort": MessageLookupByLibrary.simpleMessage("Sort by Delay"),
    "delayStability": MessageLookupByLibrary.simpleMessage("Stability"),
    "delayStabilityHint": MessageLookupByLibrary.simpleMessage(
      "Scored after 3 tests; then at most one record per minute\nData kept up to 7 days; each finished hour merged into one\nVariation: how much slower the slowest 10% of tests are than the median",
    ),
    "delaySwing": MessageLookupByLibrary.simpleMessage("Variation"),
    "delayTrend": MessageLookupByLibrary.simpleMessage("Trend"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteItemsTip": m16,
    "deleteLocalNodesTip": m17,
    "deleteMemberTip": m18,
    "deleteMultipTip": m19,
    "deleteNodeRulesTip": m20,
    "deleteTip": m21,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("Delete Forwarding"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Bettbox is deeply crafted on the powerful and flexible Mihomo kernel, dedicated to a superior client experience. Our vision: Connecting Open Source and AI, Accelerating Innovation",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Destination GeoIP",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "Destination IP ASN",
    ),
    "details": MessageLookupByLibrary.simpleMessage("Details"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Third-party API result (for reference only)",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer Mode"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "Enable Dialer IP4P Conversion",
    ),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "Enable dialer IP4P conversion",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "directModeNoProxy": MessageLookupByLibrary.simpleMessage(
      "Direct mode, no proxies",
    ),
    "directNameserver": MessageLookupByLibrary.simpleMessage(
      "Direct Nameserver",
    ),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve direct domains",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "Direct DNS Follows Policy",
    ),
    "directUpdate": MessageLookupByLibrary.simpleMessage(
      "Update via direct connection",
    ),
    "disableDelayHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Turn off and delete records?",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("Disable QUIC"),
    "disableQuicBypassDirect": MessageLookupByLibrary.simpleMessage(
      "Bypass Direct",
    ),
    "disableQuicBypassDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Automatically allow direct QUIC traffic",
    ),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC to mitigate specific network issues",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC has no effect with scripts enabled",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Disclaimer & Privacy"),
    "disclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "By tapping \"Agree\", you confirm that you have read the above",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "This is free, open-source software for personal use only, such as learning, testing and network debugging. It is not affiliated with or responsible for any proxy provider or node server",
    ),
    "disclaimerTitle": MessageLookupByLibrary.simpleMessage("Disclaimer"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "New Version Available",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("New Version Found"),
    "display": MessageLookupByLibrary.simpleMessage("Display"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "FakeIP and DNS cache cleared",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS-related settings"),
    "dnsFakeIpAssign": MessageLookupByLibrary.simpleMessage(
      "assigns a virtual address",
    ),
    "dnsFakeIpPool": m22,
    "dnsFakeIpReal": MessageLookupByLibrary.simpleMessage(
      "returns the real address",
    ),
    "dnsFallbackDomain": m23,
    "dnsFallbackGeoip": m24,
    "dnsFallbackIpcidr": m25,
    "dnsFilterBlack": m26,
    "dnsFilterRule": m27,
    "dnsFilterWhite": m28,
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS Hijack"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Take over system DNS and route it to the core",
    ),
    "dnsHostsAnswered": MessageLookupByLibrary.simpleMessage(
      "Answered by Hosts",
    ),
    "dnsHostsBoth": MessageLookupByLibrary.simpleMessage(
      "Profile hosts and system hosts",
    ),
    "dnsHostsDial": m29,
    "dnsHostsMapped": m30,
    "dnsHostsProfile": MessageLookupByLibrary.simpleMessage("Profile hosts"),
    "dnsMatchedRule": MessageLookupByLibrary.simpleMessage("Matched rule"),
    "dnsMiss": MessageLookupByLibrary.simpleMessage("No match"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS Mode"),
    "dnsMoreItems": m31,
    "dnsNotConfigured": MessageLookupByLibrary.simpleMessage("Not configured"),
    "dnsNotEnabled": MessageLookupByLibrary.simpleMessage(
      "DNS is not enabled in the current profile",
    ),
    "dnsOutbound": MessageLookupByLibrary.simpleMessage("Outbound"),
    "dnsPolicyHit": m32,
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("Compare"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve with rules, system DNS and the chosen server side by side to spot pollution or routing differences",
    ),
    "dnsQueryFakeIpOff": m33,
    "dnsQueryFakeIpOn": m34,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage(
      "in blacklist",
    ),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "not in blacklist",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "rule says fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "rule says real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage(
      "in whitelist",
    ),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "not in whitelist",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("Domain"),
    "dnsQueryHostsHit": m35,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("No records"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal: will return the real IP, rules match by IP",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host: will return the real IP, domain restored on connect",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS Server"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "e.g. 1.1.1.1, https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid DNS server",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "Proxy is not running, \"Follow Rules\" is unavailable",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("System DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "Final outbound DIRECT, resolved locally by the core and connected directly",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "Final outbound DIRECT, connects to the Hosts address",
    ),
    "dnsQueryViaProxy": m36,
    "dnsQueryViaProxyHosts": m37,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage(
      "Rejected by rules",
    ),
    "dnsRemoteResolve": MessageLookupByLibrary.simpleMessage(
      "Resolved remotely by the proxy node",
    ),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS Resolution"),
    "dnsResolveFlow": MessageLookupByLibrary.simpleMessage("Resolution flow"),
    "dnsRouting": MessageLookupByLibrary.simpleMessage("Routing"),
    "dnsRuleIndex": m38,
    "dnsRuntimeConfig": MessageLookupByLibrary.simpleMessage(
      "View current DNS runtime configuration",
    ),
    "dnsStageFakeIp": MessageLookupByLibrary.simpleMessage("Fake-IP filter"),
    "dnsStageFallback": MessageLookupByLibrary.simpleMessage("Fallback DNS"),
    "dnsStageMain": MessageLookupByLibrary.simpleMessage("Default DNS"),
    "dnsStagePolicy": MessageLookupByLibrary.simpleMessage(
      "Per-domain servers",
    ),
    "dnsTestDomain": MessageLookupByLibrary.simpleMessage("Test domain"),
    "dnsTrace": MessageLookupByLibrary.simpleMessage("Resolution Trace"),
    "dnsTraceDesc": MessageLookupByLibrary.simpleMessage(
      "View runtime configuration and trace how a domain resolves",
    ),
    "dnsUnused": MessageLookupByLibrary.simpleMessage("Not used"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "Do you want to pass",
    ),
    "domain": MessageLookupByLibrary.simpleMessage("Domain"),
    "domainRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "One domain per line, +. covers all subdomains, * covers one level",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("Double Bounce"),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("Doze Support"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "Sync with system Doze mode",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("Dual Ring"),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("Dynamic color"),
    "easytierDesc": MessageLookupByLibrary.simpleMessage(
      "Join an EasyTier network with its name and secret",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editRoute": MessageLookupByLibrary.simpleMessage("Edit route"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("Edit Forwarding"),
    "editUser": MessageLookupByLibrary.simpleMessage("Edit User"),
    "emptyTip": m39,
    "enable": MessageLookupByLibrary.simpleMessage("Turn on"),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage(
      "Crash Analytics",
    ),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "Upload crash logs when needed",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("Enable Override"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("Tray Speed"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "Show network speed in menu bar",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "entries": MessageLookupByLibrary.simpleMessage(" entries"),
    "example": MessageLookupByLibrary.simpleMessage("Example"),
    "exclude": MessageLookupByLibrary.simpleMessage("Hide from Recents"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "Hide app from recent tasks list",
    ),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "expand": MessageLookupByLibrary.simpleMessage("Standard"),
    "experimental": MessageLookupByLibrary.simpleMessage("Experimental"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Use with caution",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("Expiration Time"),
    "expired": MessageLookupByLibrary.simpleMessage("Expired"),
    "export": MessageLookupByLibrary.simpleMessage("Export"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export File"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Export Logs"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Successful"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Expressive"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "External Controller",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Control core via online port",
    ),
    "externalControllerPort": MessageLookupByLibrary.simpleMessage(
      "External Controller Port",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("External Link"),
    "externalResources": MessageLookupByLibrary.simpleMessage(
      "External Resources",
    ),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("Fading Circle"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("Fading Cube"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("Fading Four"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("Fading Grid"),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage(
      "FakeIP Filter Mode",
    ),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "Specify FakeIP filter mode",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP Filter"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP Range"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 Range"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP TTL"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "Fallback Concurrent",
    ),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Query default DNS and Fallback synchronously",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Usually offshore DNS",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("Fast"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      " Due to system permission reasons, on Android you may need to disable \"Allow bypass VPN\" in network settings to get more accurate results",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM Optimization"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Enhance FCM connection stability",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) is a cross-platform messaging solution. Its connection support depends on the device and network, so the results are for reference only.",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Fidelity"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Upload profile file"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "File modified. Save changes?",
    ),
    "fileNotFound": MessageLookupByLibrary.simpleMessage(
      "File no longer exists",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Filter System Apps",
    ),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("Always On"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "Always on, so connections can show app icons",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find Process"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "Enable process matching",
    ),
    "findProcessOff": MessageLookupByLibrary.simpleMessage("Off"),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "Process rules no longer apply, more efficient",
    ),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage("On Demand"),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "Only on when process rules exist, smarter",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("Flagged"),
    "fluctuation": MessageLookupByLibrary.simpleMessage("High"),
    "foldingCube": MessageLookupByLibrary.simpleMessage("Folding Cube"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Font"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Force DNS Mapping",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Force mapping DNS results to connections",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Force Sniff Domain"),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage(
      "Force Garbage Collection",
    ),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "Please check the format",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4 Columns"),
    "frontMissing": m41,
    "frontProxy": MessageLookupByLibrary.simpleMessage("Front proxy"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "The current front node does not support UDP. Please check the configuration.",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Fruit Salad"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("Cold Restart"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "Fully restarts the core for more thorough memory release",
    ),
    "fullRulesTip": MessageLookupByLibrary.simpleMessage(
      "Full rules detected, missing targets fall back to MATCH",
    ),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "generalDesc": MessageLookupByLibrary.simpleMessage(
      "Modify global settings",
    ),
    "generate": MessageLookupByLibrary.simpleMessage("Generate"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "Generate from private key",
    ),
    "generateQrCode": MessageLookupByLibrary.simpleMessage("Generate QR code"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("Generate"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage(
      "GEO Built-in Resources",
    ),
    "geoData": MessageLookupByLibrary.simpleMessage("GeoData"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO Low Memory"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Use GEO low memory loader",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO Load"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP Code"),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Download Now"),
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "Drag to reorder groups; takes effect after you confirm and save",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("Font Fix"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "Use built-in font to fix display issues",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Cache modifications?",
    ),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("Timeout"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Node health check timeout",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("Heap Objects"),
    "helpAbout": m42,
    "helpAboutRules": MessageLookupByLibrary.simpleMessage("About rules"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Hide Unavailable Proxies",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("High Priority"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Elevate app & core process priority",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("Node Health"),
    "hitCount": m43,
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage(
      "Append hosts to current config",
    ),
    "hotReload": MessageLookupByLibrary.simpleMessage("Hot Reload"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "Keeps the core running for faster profile switching",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("Hotkey Conflict"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Hotkey Management",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "Control app via keyboard",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("Hourglass"),
    "hours": m44,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage(
      "HTTP Port Sniffing",
    ),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP Forwarding"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Enable ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("Icon"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("Icon Settings"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "Customize proxy group ICON icons",
    ),
    "iconCount": m45,
    "iconSets": MessageLookupByLibrary.simpleMessage("Icon Sets"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Icon Style"),
    "iconStyleCupertino": MessageLookupByLibrary.simpleMessage("Cupertino"),
    "iconStyleCupertinoDesc": MessageLookupByLibrary.simpleMessage(
      "Apple iOS / SF Symbols visual style",
    ),
    "iconStyleMaterial": MessageLookupByLibrary.simpleMessage("Material"),
    "iconStyleMaterialDesc": MessageLookupByLibrary.simpleMessage(
      "Google Material Design visual style",
    ),
    "iconStylePhosphor": MessageLookupByLibrary.simpleMessage("Phosphor"),
    "iconStylePhosphorDesc": MessageLookupByLibrary.simpleMessage(
      "Modern geometric lightweight visual style",
    ),
    "iconUrl": MessageLookupByLibrary.simpleMessage("Icon URL"),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importFailed": MessageLookupByLibrary.simpleMessage("Import failed"),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from File"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("Import from Code"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "inUse": MessageLookupByLibrary.simpleMessage("Current"),
    "inbound": MessageLookupByLibrary.simpleMessage("Inbound"),
    "inboundWithUser": m46,
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Never Expires"),
    "infoGroups": MessageLookupByLibrary.simpleMessage("Groups"),
    "infoNodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "infoRules": MessageLookupByLibrary.simpleMessage("Rules"),
    "init": MessageLookupByLibrary.simpleMessage("Init"),
    "injectNode": MessageLookupByLibrary.simpleMessage(
      "Inject into this profile",
    ),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Applies only to the current profile outside managed or script mode",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "Proxy groups become selectable after the current profile is loaded",
    ),
    "injectNodeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "Applies globally by default in managed or script mode",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "Enter a valid hotkey",
    ),
    "install": MessageLookupByLibrary.simpleMessage("Install"),
    "installTime": MessageLookupByLibrary.simpleMessage("Install Time"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("Smart Select"),
    "intelligentSelectedConfirm": MessageLookupByLibrary.simpleMessage(
      "Auto-select using preset rules?",
    ),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("Internal traffic"),
    "internet": MessageLookupByLibrary.simpleMessage("Internet"),
    "interval": MessageLookupByLibrary.simpleMessage("Interval"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("LAN & Gateway"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Local IP"),
    "invalidCidrTip": m47,
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Not a valid icon set",
    ),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "Invalid IP or CIDR format",
    ),
    "ip": MessageLookupByLibrary.simpleMessage("IP"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP Address"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("Toggle Display"),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage(
      "Domestic Local IP",
    ),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP or domain"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid IP or domain",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("Local Network"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("My IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage(
      "Default Node IP",
    ),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "Unable to resolve this domain",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("Results"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage(
      "Protect IP Display",
    ),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP Risk Alert"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("High"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("Low"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage(
      "Anonymizing VPN",
    ),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("Blacklist flags"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("Check IP purity"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage(
      "Commercial server",
    ),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("Datacenter"),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("High risk"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("Enter an IP to check"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage(
      "Premium Residential IP",
    ),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage(
      "Hosting or proxy",
    ),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("Hostname"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid public IP",
    ),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("Low risk"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("Medium risk"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage(
      "Observed traffic",
    ),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage(
      "Operator traffic",
    ),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("Connection"),
    "ipRiskNoteDirect": m48,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "This assessment covers web traffic only; other traffic may carry a different risk.",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "The fraud score (0–100) reflects the share of web traffic from this IP that Scamalytics suspects to be fraudulent.",
    ),
    "ipRiskNoteIndirect": m49,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("Owner"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "May be relaying traffic from elsewhere; the actual user could be anywhere",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("Suspected fraud"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage(
      "About the fraud score",
    ),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "Web traffic from this IP is likely to come from fraudsters.",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "Web traffic from this IP is very likely to come from fraudsters.",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("Proxy type"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("Public proxy"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage(
      "Residential proxy",
    ),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("Fraud score"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage(
      "Search engine robot",
    ),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("Server"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("Almost all"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("Very little"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("Some"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("Source"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor exit node"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("Very high risk"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Web proxy"),
    "ipRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "One range per line with its prefix length, IPv4 or IPv6",
    ),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP/CIDR"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "Server address, e.g. 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("This device"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("Send rate"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("Both"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("Client"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("iperf3 commands"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("Direction"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("Test complete"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("Duration"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "The server is busy with another test. Try again later",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "The test was interrupted",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t start the server",
    ),
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "Unexpected response. The other side may not be an iPerf3 server",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "Connection refused. Make sure the iPerf3 server is running",
    ),
    "iperfErrorServer": m50,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection timed out. Check the address and network",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "UDP handshake failed. It may be blocked by a firewall",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "Can\'t reach the server",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "If other devices can\'t connect, allow incoming connections for the Bettbox core in your system firewall.",
    ),
    "iperfLostPackets": m51,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "No LAN address found. Make sure Wi-Fi or Ethernet is connected",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("Streams"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("Peer"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("Port"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a port between 1 and 65535",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("Protocol"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "Enter a server address or scan a QR code to start",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("Receive"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("Result"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("Test again"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("Retransmits"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("RTT"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("Testing"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("Scan to connect"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "Scan with Bettbox on another device to connect in one tap",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "This isn\'t an iPerf3 connection QR code",
    ),
    "iperfScanned": m52,
    "iperfSeconds": m53,
    "iperfSend": MessageLookupByLibrary.simpleMessage("Send"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("Server"),
    "iperfServerListening": m54,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage(
      "Server is not running",
    ),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "Once started, other devices can scan the QR code or enter this device\'s address to connect",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("Start server"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("Stop server"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "The server only runs while this page is open and stops when you leave. The screen stays on while it runs.",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("Start test"),
    "iperfStreams": m55,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 Tool"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "Measure bandwidth between devices on your LAN, compatible with iperf3",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("Throughput"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("Data"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "The UDP port is in use, so only TCP tests are available.",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage(
      "Waiting for a client",
    ),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "Enable IPv6 traffic routing",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "Allow IPv6 inbound",
    ),
    "isp": MessageLookupByLibrary.simpleMessage("ISP"),
    "itemPerLineCommaTip": MessageLookupByLibrary.simpleMessage(
      "One per line, or separated by commas",
    ),
    "itemPerLineTip": MessageLookupByLibrary.simpleMessage("One per line"),
    "itemsCount": m56,
    "joinGroups": MessageLookupByLibrary.simpleMessage("Add to proxy groups"),
    "just": MessageLookupByLibrary.simpleMessage("Just now"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP keep-alive interval",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("Keep in Dock"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage(
      "Keep the app icon in the Dock",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Key"),
    "keywordMultiple": MessageLookupByLibrary.simpleMessage("Several keywords"),
    "keywordSingle": MessageLookupByLibrary.simpleMessage("One keyword"),
    "keywords": MessageLookupByLibrary.simpleMessage("Keywords"),
    "lanFirewallTip": MessageLookupByLibrary.simpleMessage(
      "LAN devices can\'t reach the Bettbox core until the system firewall allows it. Add a firewall rule that only allows devices on the local subnet? Administrator approval is required.",
    ),
    "lanSharing": MessageLookupByLibrary.simpleMessage("LAN Sharing"),
    "landingNode": MessageLookupByLibrary.simpleMessage("Landing node"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Connects through the chosen front proxy and joins the selected proxy groups",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "Large rule sets use more memory",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage("Last edited"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("Last generated"),
    "layout": MessageLookupByLibrary.simpleMessage("Layout"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("Left Click"),
    "light": MessageLookupByLibrary.simpleMessage("Light"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("Originals Only"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("Wrap Lines"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "listen": MessageLookupByLibrary.simpleMessage("Listen"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localAutoGroup": MessageLookupByLibrary.simpleMessage("Auto"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup data locally",
    ),
    "localFile": MessageLookupByLibrary.simpleMessage("Local File"),
    "localNetworkPermissionTip": MessageLookupByLibrary.simpleMessage(
      "LAN proxy requires the Local network permission. Allow it for Bettbox in system settings.",
    ),
    "localNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Connects directly and joins this profile\'s groups automatically",
    ),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("Average"),
    "localPingBytes": m57,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("Port closed"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("Count"),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping finished"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "ICMP is not permitted on this system. Try TCP or UDP ping",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Unable to send ping packets",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "Could not resolve the domain",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage("Send failed"),
    "localPingFrom": m58,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("Gateway"),
    "localPingListLimit": m59,
    "localPingMax": MessageLookupByLibrary.simpleMessage("Max"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("Min"),
    "localPingReady": MessageLookupByLibrary.simpleMessage(
      "Choose a target to start",
    ),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("Received"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("Resolving"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping result"),
    "localPingRttSummary": m60,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("Pinging"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("Sent"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("Packet size"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("Start ping"),
    "localPingStats": m61,
    "localPingSummary": m62,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage(
      "Domain or IP address",
    ),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP ping measures connection setup time. A refused connection also means the host is reachable",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage(
      "Request timed out",
    ),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "Port 53 sends a DNS query and waits for the answer. Most other ports never reply, so a timeout does not mean the host is down",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage(
      "Destination unreachable",
    ),
    "localProfile": MessageLookupByLibrary.simpleMessage("My Profile"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Restore data from file",
    ),
    "localSelectGroup": MessageLookupByLibrary.simpleMessage("Proxy"),
    "locate": MessageLookupByLibrary.simpleMessage("Locate"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("Lock Node"),
    "log": MessageLookupByLibrary.simpleMessage("Log"),
    "logAiSearch": MessageLookupByLibrary.simpleMessage("AI Search"),
    "logLevel": MessageLookupByLibrary.simpleMessage("Log Level"),
    "logLevelDebugHint": m63,
    "logcat": MessageLookupByLibrary.simpleMessage("Log Capture"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "Show log capture entry",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Logs"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("View captured logs"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Logs Test"),
    "lookupDnsGuide": MessageLookupByLibrary.simpleMessage(
      "DNS translates domain names into IP addresses. Pick a resolver and a record type, then search. Turn on \"Compare\" to see the results of several DNS servers side by side",
    ),
    "lookupDnsGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Look up DNS records",
    ),
    "lookupDnsHelp": MessageLookupByLibrary.simpleMessage(
      "DNS translates domain names into IP addresses, and different DNS servers may give different answers",
    ),
    "lookupHelpAddress": MessageLookupByLibrary.simpleMessage(
      "The IPv4 / IPv6 address of the domain",
    ),
    "lookupHelpAsn": MessageLookupByLibrary.simpleMessage(
      "The number of a network, which tells you which organization the IP belongs to",
    ),
    "lookupHelpBundle": MessageLookupByLibrary.simpleMessage(
      "The path of the rule set inside the built-in bundle. You can use it as is in your config",
    ),
    "lookupHelpChain": MessageLookupByLibrary.simpleMessage(
      "Every step from the proxy group down to the actual node",
    ),
    "lookupHelpCname": MessageLookupByLibrary.simpleMessage(
      "An alias, meaning the domain points to another domain",
    ),
    "lookupHelpCustom": MessageLookupByLibrary.simpleMessage(
      "Uses the DNS server you specify",
    ),
    "lookupHelpDomesticIp": MessageLookupByLibrary.simpleMessage(
      "The IP that websites in mainland China see",
    ),
    "lookupHelpFollow": MessageLookupByLibrary.simpleMessage(
      "Uses the DNS settings in your current config. The proxy must be running",
    ),
    "lookupHelpGeoip": MessageLookupByLibrary.simpleMessage(
      "Rule sets made of IP ranges. For example, telegram contains the IPs of Telegram servers",
    ),
    "lookupHelpGeosite": MessageLookupByLibrary.simpleMessage(
      "Rule sets made of domains. For example, youtube contains the domains used by YouTube",
    ),
    "lookupHelpLocal": MessageLookupByLibrary.simpleMessage(
      "The IP of this device on the local network",
    ),
    "lookupHelpMatch": MessageLookupByLibrary.simpleMessage(
      "Rules are checked from top to bottom, and checking stops at the first match",
    ),
    "lookupHelpNodeIp": MessageLookupByLibrary.simpleMessage(
      "The IP that websites see when you connect through the proxy",
    ),
    "lookupHelpOutbound": MessageLookupByLibrary.simpleMessage(
      "The node this site ends up using. \"Direct\" means it does not go through a proxy",
    ),
    "lookupHelpPort": MessageLookupByLibrary.simpleMessage(
      "Some rules depend on the protocol and port. For ordinary websites, use TCP 443",
    ),
    "lookupHelpReferenced": MessageLookupByLibrary.simpleMessage(
      "Your current config already references this rule set",
    ),
    "lookupHelpResolve": MessageLookupByLibrary.simpleMessage(
      "The domain is resolved to an IP only when a rule needs the IP to decide",
    ),
    "lookupHelpRisk": MessageLookupByLibrary.simpleMessage(
      "Tap the shield icon to see whether the IP is flagged as a proxy or as risky",
    ),
    "lookupHelpSystem": MessageLookupByLibrary.simpleMessage(
      "Uses the DNS configured on this device",
    ),
    "lookupHelpTap": MessageLookupByLibrary.simpleMessage("Tap a result"),
    "lookupHelpTapDesc": MessageLookupByLibrary.simpleMessage(
      "Opens the rule list by default. You can switch it to copying the link in the settings at the top of the page",
    ),
    "lookupHelpTtl": MessageLookupByLibrary.simpleMessage(
      "How long the result may be cached, in seconds",
    ),
    "lookupIpHelp": MessageLookupByLibrary.simpleMessage(
      "Shows the location and ISP of an IP. Domains are resolved first, and leaving the field empty shows your own IP",
    ),
    "lookupMrsGuide": MessageLookupByLibrary.simpleMessage(
      "MRS stands for Mihomo Rule Set, a collection of websites or IPs of the same kind. Enter a domain or IP to see which rule sets include it, then reference them directly in your routing rules",
    ),
    "lookupMrsGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Find matching rule sets",
    ),
    "lookupMrsHelp": MessageLookupByLibrary.simpleMessage(
      "MRS stands for Mihomo Rule Set. It packs websites or IPs of the same kind into one file, so a single rule can match the whole group",
    ),
    "lookupRuleGuide": MessageLookupByLibrary.simpleMessage(
      "Simulates a connection and checks the rules in your current config one by one, showing which node the site would use and which rule decided it. This is only a simulation, and the site is not actually visited",
    ),
    "lookupRuleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Check routing",
    ),
    "lookupRuleHelp": MessageLookupByLibrary.simpleMessage(
      "Simulates a connection and checks the rules in your current config one by one, without actually visiting the site",
    ),
    "loopback": MessageLookupByLibrary.simpleMessage("Loopback Unlock"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "UWP loopback unlocking tool",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Loose"),
    "managedMode": MessageLookupByLibrary.simpleMessage("Managed mode"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "Generate proxy groups and rules with the built-in script",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "When the front proxy does not exist, the node is used as a regular node.",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage("Default options"),
    "managedOptionsDesc": m64,
    "manualInput": MessageLookupByLibrary.simpleMessage("Manual input"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("Refresh IP"),
    "matchRuleTip": MessageLookupByLibrary.simpleMessage(
      "MATCH is included, rules after it will no longer apply",
    ),
    "maximize": MessageLookupByLibrary.simpleMessage("Maximize"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("All nodes"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "Every node, excluding DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("Test"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage(
      "No nodes to test",
    ),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage(
      "Choose what to test",
    ),
    "mediaBatchSummary": m65,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("Batch Node Test"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("Connectivity Test"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "Show colored icons by default",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage(
      "Connectivity Test Details",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage(
      "Display Settings",
    ),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "Show more IP details",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage(
      "Misc Settings",
    ),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "More Streaming Unlock Items",
    ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Pin up to 3 items on widget",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "Partially refresh based on current category",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "Auto refresh on node change",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "You can select up to 3 items",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("Unlocked"),
    "medianDelay": MessageLookupByLibrary.simpleMessage("Median"),
    "medianValue": m66,
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage(
      "Memory already optimal",
    ),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage(
      "Memory & Runtime",
    ),
    "memoryFreed": m67,
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Memory"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "The current memory information value displayed is the dynamic stack memory usage of the core during runtime, not the complete APP memory statistics, for reference only.",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("Subscription merge"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Merge multiple subscriptions and manage routing in one place",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "At least two profiles are needed to merge",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("Merged"),
    "mergedSubscriptionName": m68,
    "messageTest": MessageLookupByLibrary.simpleMessage("Message Test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Min"),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimize"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("Minimize on Exit"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Override default exit behavior",
    ),
    "minutes": m69,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "mixedRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "One rule per line, apps, domains, IPs, ports and more can be mixed",
    ),
    "mixedRuleSetWarning": MessageLookupByLibrary.simpleMessage(
      "Mixing in IP rules breaks the domain-first routing order, not recommended",
    ),
    "mixedRules": MessageLookupByLibrary.simpleMessage("Mixed rules"),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "months": m70,
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("More IP Information"),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("Copy URL"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage(
      "Bundled BundleMRS not found",
    ),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("No rule set matched"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to load rule sets",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("In use"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage(
      "Resolve domains with DNS rules",
    ),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "When on, domains are resolved to IPs with the current DNS config and the IPs are matched too",
    ),
    "mrsRules": m71,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("Tap action"),
    "mrsVia": m72,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("View rules"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameSort": MessageLookupByLibrary.simpleMessage("Sort by Name"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Nameserver"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve domain names",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Nameserver Policy",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Specify domain-specific nameservers",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("Copy Result"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "No STUN reply. UDP may be blocked by a firewall, your ISP or the outbound node.",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "Most P2P and online games work fine. This server can\'t tell exactly which of NAT1–3 you have; try another server for a precise result.",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: any external host can reach you. Best for P2P, gaming and voice calls.",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "No NAT in between. Peers can reach you directly, which is ideal for P2P and gaming.",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: only the exact address and port you contacted can reply. Some P2P or gaming may need a relay.",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: only addresses you contacted can reply. Most P2P and games work well.",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: every destination gets a different mapped port. P2P is hard and usually needs a relay.",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "Unable to determine the NAT type.",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unable to reach the STUN server",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "The selected outbound does not support UDP",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("External IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("External Port"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("Filtering"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("Local IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("Mapping"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage(
      "Address-dependent",
    ),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage(
      "Address and port-dependent",
    ),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage(
      "Destination-dependent",
    ),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage(
      "Endpoint-independent",
    ),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("Binding"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("Filtering"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("Mapping"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage(
      "Port Preservation",
    ),
    "natPreserved": MessageLookupByLibrary.simpleMessage("Preserved"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "Through a proxy, the result reflects the outbound node side NAT, not your local network.",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("Randomized"),
    "natReady": MessageLookupByLibrary.simpleMessage(
      "Tap the button below to start",
    ),
    "natResult": MessageLookupByLibrary.simpleMessage("Result"),
    "natRetest": MessageLookupByLibrary.simpleMessage("Detect Again"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN Server"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("Custom Server"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "host:port, e.g. stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid host:port",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("Start Detection"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT Detection"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "Check NAT type, external address and UDP connectivity",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT Type"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP Blocked"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("Cone NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("Full Cone NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("Open Internet"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "Port Restricted Cone NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage(
      "Restricted Cone NAT",
    ),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("Symmetric NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "Motion Feedback",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "Enable more animations and haptic feedback",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("Connections"),
    "navTools": MessageLookupByLibrary.simpleMessage("More"),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "networkDesc": MessageLookupByLibrary.simpleMessage(
      "Modify network-related settings",
    ),
    "networkDetection": MessageLookupByLibrary.simpleMessage("Network"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "Network error, please try again later",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("Network Fix"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "Fix system network globe icon issue",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage(
      "Network Interface",
    ),
    "networkLookup": MessageLookupByLibrary.simpleMessage("Network Lookup"),
    "networkLookupDesc": MessageLookupByLibrary.simpleMessage(
      "Rules, DNS, rule sets and IP info for a domain or IP",
    ),
    "networkMatch": MessageLookupByLibrary.simpleMessage("Network Match"),
    "networkMatchCellular": MessageLookupByLibrary.simpleMessage(
      "Mobile data (Android only)",
    ),
    "networkMatchCidr": MessageLookupByLibrary.simpleMessage(
      "Device LAN IP range",
    ),
    "networkMatchExampleDesc": MessageLookupByLibrary.simpleMessage(
      "Stops the proxy when the device IP is within 192.168.10.0/24 or the gateway is 192.168.60.1",
    ),
    "networkMatchGateway": MessageLookupByLibrary.simpleMessage("Gateway IP"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "Enter IP, CIDR or Gateway:IP/CIDR",
    ),
    "networkMatchIp": MessageLookupByLibrary.simpleMessage("Device LAN IP"),
    "networkMatchRule": MessageLookupByLibrary.simpleMessage(
      "Separate entries with commas, up to 5. Matching any one of them stops the proxy. Gateway and Cellular are case-insensitive",
    ),
    "networkMatchTip": MessageLookupByLibrary.simpleMessage(
      "Stops the proxy when you connect to a matching network and resumes it automatically after you leave. Suited to networks that already have a proxy, such as on the router",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Network Speed"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage(
      "Speed in Notification",
    ),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "Show speed and subscription info in notification bar",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Network Type"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Neutral"),
    "newLogsCount": m73,
    "noAnimation": MessageLookupByLibrary.simpleMessage("Default"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "No backup file found",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("No Data"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("No Hotkeys"),
    "noIcon": MessageLookupByLibrary.simpleMessage("No Icon"),
    "noInfo": MessageLookupByLibrary.simpleMessage("No Info"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("No matching logs"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("No more info"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("No Network"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("No Network App"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("No prefix"),
    "noProxy": MessageLookupByLibrary.simpleMessage("No Proxy"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Please create or add a valid profile",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("No Resolve"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("No Status"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("No usage data"),
    "node": MessageLookupByLibrary.simpleMessage("Node"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Share links, Base64 and YAML snippets are supported",
    ),
    "nodeDns": MessageLookupByLibrary.simpleMessage("Node Private DNS"),
    "nodeDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Keep the profile\'s private DNS resolution policy",
    ),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("Node Exclusion"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "Exclude all matched nodes",
    ),
    "nodeExclusionExample": MessageLookupByLibrary.simpleMessage(
      "Traffic|Expire|剩余|到期",
    ),
    "nodeExclusionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "Removes the entries a subscription uses to show its traffic and expiry date",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|Hong Kong|🇭🇰",
    ),
    "nodeExclusionRule": MessageLookupByLibrary.simpleMessage(
      "Separate keywords with |, not commas. Regular expressions also work. Case matters: HK does not match hk",
    ),
    "nodeExclusionTip": MessageLookupByLibrary.simpleMessage(
      "Hides nodes whose names contain a keyword, in every profile",
    ),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage(
      "Read nodes from a file",
    ),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage(
      "No valid nodes found",
    ),
    "nodeImportFullConfig": MessageLookupByLibrary.simpleMessage(
      "Please import using standard share links or YAML",
    ),
    "nodeImportInnerFormat": MessageLookupByLibrary.simpleMessage(
      "Please import using a standard URI share link",
    ),
    "nodeImportSkipped": m74,
    "nodeImportSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Please import regular subscription links on the Profiles page",
    ),
    "nodeImportUnsupportedScheme": m75,
    "nodeImportUnsupportedTransport": m76,
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "Share links, Base64 and YAML are supported",
    ),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("Node prefix"),
    "nodePrefixValue": m77,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan a node share QR code",
    ),
    "nodeRole": MessageLookupByLibrary.simpleMessage("Node role"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("Share node (URI)"),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("Unreachable"),
    "nodesAdded": m78,
    "nodesSort": MessageLookupByLibrary.simpleMessage("Node Sorting"),
    "nonManagedRuleTip": MessageLookupByLibrary.simpleMessage(
      "Rule added to the current profile only",
    ),
    "none": MessageLookupByLibrary.simpleMessage("None"),
    "normalRange": MessageLookupByLibrary.simpleMessage("Normal"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("Not Recommended"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Current proxy group cannot be selected.",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("Not Unlocked"),
    "notification": MessageLookupByLibrary.simpleMessage("Notifications"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage(
      "High Priority",
    ),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Foreground high-priority notification",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "High-priority notifications can alleviate background core keep-alive issues on some customized systems. If your VPN service is currently running normally, it is recommended to keep this option disabled. Are you sure you want to enable it?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("Use NTP time service"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("Update Interval"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("Port"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("Server"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("Status"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Enable NTP time service",
    ),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "No nodes yet, add one first",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "No profile. Please add one.",
    ),
    "nullTip": m79,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage(
      "No UDP connections",
    ),
    "numberRangeInvalid": m80,
    "numberTip": m81,
    "oneColumn": MessageLookupByLibrary.simpleMessage("1 Column"),
    "onePerLineTip": MessageLookupByLibrary.simpleMessage(
      "One per line, full rules are also supported",
    ),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("Online Panel"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Icon Only"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage(
      "Third-Party Apps Only",
    ),
    "onlyShow": m82,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Proxy Traffic Only",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Only record proxy traffic",
    ),
    "openDashboard": m83,
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("Open Gateway"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Open Settings"),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("Organization / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage(
      "Organization / Domain",
    ),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("Enhanced Tools"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Modify enhanced tool settings",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Outbound Mode"),
    "overlayAddRoutingRules": MessageLookupByLibrary.simpleMessage(
      "Add routing rules",
    ),
    "overlayAutoConnect": MessageLookupByLibrary.simpleMessage(
      "Connect on start",
    ),
    "overlayAutoConnectDesc": MessageLookupByLibrary.simpleMessage(
      "Join the network as soon as the proxy starts or the config reloads",
    ),
    "overlayCommentEasytierDhcp": MessageLookupByLibrary.simpleMessage(
      "Auto-assign IPv4 address, or set ipv4 manually",
    ),
    "overlayCommentEasytierNetwork": MessageLookupByLibrary.simpleMessage(
      "Required; network name and secret shared with your peers",
    ),
    "overlayCommentEasytierPeers": MessageLookupByLibrary.simpleMessage(
      "Entry peer; can be replaced with your own server",
    ),
    "overlayCommentHostname": MessageLookupByLibrary.simpleMessage(
      "Device name shown in the network",
    ),
    "overlayCommentTailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "Accept subnet routes advertised by peers",
    ),
    "overlayCommentTailscaleAuthKey": MessageLookupByLibrary.simpleMessage(
      "Optional; leave blank to sign in from the status card",
    ),
    "overlayCommentZerotierNetwork": MessageLookupByLibrary.simpleMessage(
      "Required; copy the 16-character network ID from the ZeroTier console",
    ),
    "overlayConnect": MessageLookupByLibrary.simpleMessage("Connect"),
    "overlayConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "overlayDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "overlayError": MessageLookupByLibrary.simpleMessage("Error"),
    "overlayHelp": MessageLookupByLibrary.simpleMessage("Guide"),
    "overlayHelpEasytier1": MessageLookupByLibrary.simpleMessage(
      "Fill in matching network-name, network-secret, and peers, save, then tap Connect in Network status",
    ),
    "overlayHelpEasytier2": MessageLookupByLibrary.simpleMessage(
      "No web login or approval is needed; your IP and peers appear once connected",
    ),
    "overlayHelpEasytier3": MessageLookupByLibrary.simpleMessage(
      "Tap Add routing rules to route network subnets to this node (IPv4 only)",
    ),
    "overlayHelpTailscale1": MessageLookupByLibrary.simpleMessage(
      "Save, then tap Connect in Network status (auth-key can be left blank)",
    ),
    "overlayHelpTailscale2": MessageLookupByLibrary.simpleMessage(
      "Tap Sign in to authorize in your browser; approve the device in the admin console if required",
    ),
    "overlayHelpTailscale3": MessageLookupByLibrary.simpleMessage(
      "Once connected, tap Add routing rules to route Tailnet subnets to this node",
    ),
    "overlayHelpTitle": m84,
    "overlayHelpZerotier1": MessageLookupByLibrary.simpleMessage(
      "Enter the 16-character network ID, save, then tap Connect in Network status",
    ),
    "overlayHelpZerotier2": MessageLookupByLibrary.simpleMessage(
      "For private networks, authorize the shown device ID in the ZeroTier console",
    ),
    "overlayHelpZerotier3": MessageLookupByLibrary.simpleMessage(
      "Once approved and connected, tap Add routing rules to route network subnets to this node",
    ),
    "overlayIdle": MessageLookupByLibrary.simpleMessage(
      "Not started, connects on first use",
    ),
    "overlayLogin": MessageLookupByLibrary.simpleMessage("Sign in"),
    "overlayNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "Waiting for admin approval",
    ),
    "overlayNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "Sign-in required",
    ),
    "overlayOffline": MessageLookupByLibrary.simpleMessage("Offline"),
    "overlayOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "overlayPeers": MessageLookupByLibrary.simpleMessage("Peers"),
    "overlayRelay": MessageLookupByLibrary.simpleMessage("Relayed"),
    "overlayRoutes": MessageLookupByLibrary.simpleMessage("Network routes"),
    "overlayRoutingTip": MessageLookupByLibrary.simpleMessage(
      "To reach devices in this network, add a rule that routes their addresses to this node",
    ),
    "overlayRulesExist": MessageLookupByLibrary.simpleMessage(
      "Routing rules already exist",
    ),
    "overlayStarting": MessageLookupByLibrary.simpleMessage("Connecting"),
    "overlayStatus": MessageLookupByLibrary.simpleMessage("Network status"),
    "overlayUnloaded": MessageLookupByLibrary.simpleMessage(
      "Not loaded, takes effect once saved and injected",
    ),
    "overlayUnsupported": MessageLookupByLibrary.simpleMessage(
      "Only supported in the Standard build",
    ),
    "override": MessageLookupByLibrary.simpleMessage("Override"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "Override proxy configurations",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Override Destination",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "Override destination with sniffed result",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Override DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s DNS settings",
    ),
    "overrideDnsInactive": MessageLookupByLibrary.simpleMessage(
      "With managed mode or an override script on, the built-in DNS is used and the override options below no longer apply",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "Override Experimental",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Experimental settings",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("Override NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s NTP settings",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("Override Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Sniffer settings",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("Override Config"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("Override Tunnel"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Tunnel settings",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Permission denied. Cannot access app list.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Permission to access installed apps is required. Grant now?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("Palette"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Parse Pure IP"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Parse pure IP connections",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "phosphorIcons": MessageLookupByLibrary.simpleMessage("Phosphor Icons"),
    "phosphorIconsDesc": MessageLookupByLibrary.simpleMessage(
      "Use modern, minimalist Phosphor icons",
    ),
    "pianoWave": MessageLookupByLibrary.simpleMessage("Piano Wave"),
    "pick": MessageLookupByLibrary.simpleMessage("Select"),
    "pin": MessageLookupByLibrary.simpleMessage("Pin"),
    "pingTrace": MessageLookupByLibrary.simpleMessage("Ping & Trace"),
    "pingTraceDesc": MessageLookupByLibrary.simpleMessage(
      "Direct latency, loss and hop-by-hop path",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Please bind WebDAV",
    ),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "Please close System Proxy first",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "Please close TUN first",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Please enter a script name",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter the admin password",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "Please upload a file",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Please upload a valid QR code",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a different port",
    ),
    "portInUse": m85,
    "portTip": m86,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage(
      "Pouring Hourglass",
    ),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage(
      "Refined Hourglass",
    ),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("Power"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Prioritize DoH HTTP/3",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("Press a key"),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "privacyDesc": MessageLookupByLibrary.simpleMessage(
      "Bettbox does not collect any personal data, and all your data stays on this device. It may access the third-party services below",
    ),
    "privacyNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Uses free public third-party APIs to look up the location and details of your current IP (the services may change, and the actual requests prevail)\nTo turn off: Home menu → Edit, then remove \"Network\"",
    ),
    "privacyTitle": MessageLookupByLibrary.simpleMessage("Privacy"),
    "privacyUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Uses the official open-source GitHub repository and checks only after the service has started. Updates are never forced",
    ),
    "privateIp": MessageLookupByLibrary.simpleMessage(
      "Private / LAN IP Address",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Process"),
    "processPath": MessageLookupByLibrary.simpleMessage("Process Path"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("Profile & Rules"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("Please enter a valid interval"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("Please enter update interval"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Profile modified. Disable auto-update?",
    ),
    "profileImportFailed": m87,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a profile name",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "Profile parse error",
    ),
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage(
      "Profile Switching",
    ),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a profile URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Profile Sorting"),
    "progress": MessageLookupByLibrary.simpleMessage("Progress"),
    "project": MessageLookupByLibrary.simpleMessage("Project"),
    "providers": MessageLookupByLibrary.simpleMessage("Providers"),
    "providersCount": m88,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("Province / City"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("Proxy Settings"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Proxy Chains"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy Group"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("Proxy Groups"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("Proxy Nameserver"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve proxy node domains",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("Proxy Port"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "Set the Clash listening port",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Proxy Providers"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Proxy Providers",
    ),
    "pulse": MessageLookupByLibrary.simpleMessage("Pulse"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("Pulsing Grid"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("Pumping Heart"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR Code"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan a subscription or node QR code",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC ECN",
    ),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC ECN",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC GSO",
    ),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC GSO",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage(
      "QUIC Port Sniffing",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("Quick Response"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "Close connections on network change or node switch",
    ),
    "quickScore": MessageLookupByLibrary.simpleMessage("Quick score"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Rainbow"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("Real-time Speed"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("Reclaimable"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage(
      "Record latency history",
    ),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "Store test results locally to score health, kept up to 7 days. Turning off deletes all records",
    ),
    "recoveredProfiles": m89,
    "recoveredProfilesNoUrl": MessageLookupByLibrary.simpleMessage(
      "Profile URLs were not included in the backup. Edit the profiles to add URLs for auto-update",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("Restore"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("Restore All Data"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "Decrypted and restored with the current password",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage(
      "Restore Profiles Only",
    ),
    "recoverySkipInvalidProfiles": MessageLookupByLibrary.simpleMessage(
      "These profiles failed validation. Confirm to skip them and restore the rest:",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "Recovery Strategy",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "Keep local items, merge backup by ID",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "Clear local items and replace with backup",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Override",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage(
      "Restore Successful",
    ),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir Port"),
    "redo": MessageLookupByLibrary.simpleMessage("Redo"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("Refresh App List"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "Refresh the app list?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("RegExp"),
    "regenerate": MessageLookupByLibrary.simpleMessage("Regenerate"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid regular expression",
    ),
    "regionExample": MessageLookupByLibrary.simpleMessage(
      "Turkey|Türkiye|🇹🇷",
    ),
    "regionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "\"Turkey 01\" and \"Türkiye 02\" both go into Turkey",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("Region groups"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "Regions without matching nodes are skipped; nodes that match no region go to 其他节点 (other nodes)",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("Region Name"),
    "regionRule": MessageLookupByLibrary.simpleMessage(
      "Separate keywords with |, not commas. Regular expressions also work. Case is ignored",
    ),
    "regionTip": MessageLookupByLibrary.simpleMessage(
      "Nodes whose names contain any of the keywords are placed in this region",
    ),
    "registerWarp": MessageLookupByLibrary.simpleMessage("WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "Create a Cloudflare WireGuard landing node",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage(
      "WARP registration failed",
    ),
    "registerWarpTip": m90,
    "regularNode": MessageLookupByLibrary.simpleMessage("Regular node"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Connects directly and joins the selected proxy groups",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("Block"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("Remaining"),
    "remote": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup data to WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Remote Destination",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Restore data from WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "rename": MessageLookupByLibrary.simpleMessage("Rename"),
    "replace": MessageLookupByLibrary.simpleMessage("Replace"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Replace All"),
    "request": MessageLookupByLibrary.simpleMessage("Request"),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("Reset Icon Cache"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Reset the local icon cache? This is safe, the app will fetch icons from their remote links again automatically.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to reset?",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("External Resources"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "View external resources and rule sets",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respect Rules"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS connections follow Rules",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Restart"),
    "restartApp": MessageLookupByLibrary.simpleMessage("Restart App"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "Manually restart the core?",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("Restart Core"),
    "restartTip": MessageLookupByLibrary.simpleMessage(
      "Restart TUN for changes to take effect",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Restore"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage(
      "Restore built-in version",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("Right Click"),
    "ring": MessageLookupByLibrary.simpleMessage("Ring"),
    "ripple": MessageLookupByLibrary.simpleMessage("Ripple"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("Rotating Circle"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("Rotating Plain"),
    "routeAddCount": m91,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("Developer"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("Finance"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("Gaming"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("Social"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("Streaming"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("Tech"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "Name cannot contain commas or line breaks",
    ),
    "routeRemoveCount": m92,
    "routeTarget": MessageLookupByLibrary.simpleMessage("Default target"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("Proxy Chain"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage(
      "Checked Rules",
    ),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS Resolution"),
    "routeTraceDnsBy": m93,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage(
      "The target is an IP, no resolution needed",
    ),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "No IP resolution was needed while matching",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("Final Outbound"),
    "routeTraceHostsHit": m94,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("Target"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "Direct mode: all traffic goes direct",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "Global mode: all traffic uses GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "No rule matched, using DIRECT",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("Rule Matching"),
    "routeTraceRulesSummary": m95,
    "routeTraceRulesTotal": m96,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage(
      "Skipped, target not found",
    ),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage(
      "Skipped by PASS",
    ),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage(
      "Skipped, no UDP support",
    ),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "Proxy is not running, route trace is unavailable",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("Triggered DNS"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage(
      "Only the first 3000 rules are shown",
    ),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "This outbound does not support UDP",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage(
      "View checked rules",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("Rule added"),
    "ruleCount": m97,
    "ruleCountIncluded": m98,
    "ruleHits": MessageLookupByLibrary.simpleMessage("Rule hits"),
    "ruleLinesIgnored": m99,
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule Providers"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Rule Providers",
    ),
    "ruleScope": MessageLookupByLibrary.simpleMessage("Scope"),
    "ruleSets": MessageLookupByLibrary.simpleMessage("Rule sets"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("Group Order"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule Target"),
    "ruleTypeDesc": m100,
    "ruleTypeName": m101,
    "rulesCount": MessageLookupByLibrary.simpleMessage("Rules"),
    "runTime": MessageLookupByLibrary.simpleMessage("Uptime"),
    "runningMode": MessageLookupByLibrary.simpleMessage("Running Mode"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("Runtime Config"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Save changes?"),
    "saveImage": MessageLookupByLibrary.simpleMessage("Save image"),
    "saveTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to save?",
    ),
    "scopeGlobal": MessageLookupByLibrary.simpleMessage("All profiles"),
    "scopeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to every profile regardless of Enable Override. MATCH follows the default outbound of the current subscription",
    ),
    "scopeManaged": MessageLookupByLibrary.simpleMessage("Managed"),
    "scopeManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to every profile in managed mode",
    ),
    "scopeProfile": MessageLookupByLibrary.simpleMessage("This profile"),
    "scopeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to this profile only and needs Enable Override",
    ),
    "scoredCount": m102,
    "script": MessageLookupByLibrary.simpleMessage("Override Script"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "Configure JavaScript override scripts",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage(
      "Other Settings",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("Search icons"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("Search rule sets"),
    "searchServices": MessageLookupByLibrary.simpleMessage("Search services"),
    "seconds": MessageLookupByLibrary.simpleMessage("Seconds"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "Secret copied to clipboard",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select All"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "Select Backup Version",
    ),
    "selectIcon": MessageLookupByLibrary.simpleMessage("Select icon"),
    "selected": MessageLookupByLibrary.simpleMessage("Selected"),
    "selectedCountTitle": m103,
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage("Send HWID"),
    "serviceReady": MessageLookupByLibrary.simpleMessage("Service Ready"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("Service Running"),
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "Could not grant file capabilities, falling back to setuid",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap is not installed, falling back to setuid",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "share": MessageLookupByLibrary.simpleMessage("Share"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("Shared Address"),
    "show": MessageLookupByLibrary.simpleMessage("Show"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage(
      "Show Hidden Groups",
    ),
    "showMenu": MessageLookupByLibrary.simpleMessage("Open Menu"),
    "showPanel": MessageLookupByLibrary.simpleMessage("Show Window"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("Linkage Switch"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Show standalone switch on homepage",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("Compact"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("Hover Panel"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("Trigger Delay"),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage(
      "Show sidebar settings hover card",
    ),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("Entries"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "Only show outside the “Tools” page",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Silent Launch"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Start in the background",
    ),
    "singleNode": MessageLookupByLibrary.simpleMessage("Single nodes"),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Skip certificate verification",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Skip Domain"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Skip Destination IP",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage(
      "Skip Local Authentication",
    ),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "Allow local access without credentials",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("Skip Source IP"),
    "slow": MessageLookupByLibrary.simpleMessage("Slow"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("Smart Auto-Stop"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "Stop VPN on specific networks",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Smart Auto-Stop running",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("Smart Delay"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Launch after network connected",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("Per-Network Records"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "When on, records are kept separately for the current network type for more accurate Smart takeover",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage(
      "Switch Sensitivity",
    ),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("Active"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "Switch to better-performing nodes sooner",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage(
      "Balanced",
    ),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "Balance stability and speed",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("Lazy"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "Stay on the current node and switch only when it gets clearly worse",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("Smart Takeover"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "When on, Smart health scores take over the core\'s url-test switching",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("Sniffed Host"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage(
      "One address per line",
    ),
    "snifferDesc": MessageLookupByLibrary.simpleMessage(
      "Modify domain sniffer config",
    ),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage(
      "One domain per line",
    ),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("Ports"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("Status"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Enable Sniffer service",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks Port"),
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Special Proxy"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Special Rules"),
    "speedTest": MessageLookupByLibrary.simpleMessage("Speed Test"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("Test Again"),
    "speedTestAverage": MessageLookupByLibrary.simpleMessage("Avg"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage(
      "Change Outbound",
    ),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "Clear all speed test history?",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("Connecting"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("Connections"),
    "speedTestConnectionsDesc": m104,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage(
      "Not started · Direct test",
    ),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "Speed test servers are provided by public third parties. Special thanks to Apple, Cloudflare and Speedtest by Ookla.",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("Data Used"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("Test Duration"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "Speed test unavailable",
    ),
    "speedTestErrorBlockedDesc": m105,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Check whether the outbound is available, then retry.",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "Blocked by rules",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "The current rules route the test domain to REJECT. Choose another outbound and retry.",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Speed test timed out",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Cannot reach the speed test service",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("Exit Node"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage(
      "Follow Rules",
    ),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("Test History"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No test history yet",
    ),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "Kept for 14 days",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("Jitter"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage(
      "Loaded Latency",
    ),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("Manual"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "You are on mobile data. One test may use hundreds of MB. Continue?",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("Multi"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("Outbound"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("Packet Loss"),
    "speedTestPeak": MessageLookupByLibrary.simpleMessage("Peak"),
    "speedTestPickNode": MessageLookupByLibrary.simpleMessage("Select Node"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage(
      "Detecting outbound…",
    ),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("Protocol"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 runs over QUIC (UDP); if unavailable it falls back to HTTP/2, and to HTTP/1.1 if HTTP/2 is unavailable too",
    ),
    "speedTestProtocolFallback": m106,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("Network Quality"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("Ready"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage(
      "Realtime Throughput",
    ),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage(
      "Responsiveness",
    ),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("Route Rule"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("Test Server"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Automatically select Speedtest server",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage(
      "Speed Test Settings",
    ),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("Single"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("Start Test"),
    "speedTestStreams": m107,
    "speedTestSwitchProvider": m108,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "Resolve with System DNS",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "When enabled, the selected speed test server is always resolved with system DNS, which is useful for special direct connection tests",
    ),
    "spikeRate": MessageLookupByLibrary.simpleMessage("High latency"),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("Spinning Circle"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("Spinning Lines"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("Square Circle"),
    "stability": MessageLookupByLibrary.simpleMessage("Health"),
    "stabilityAvailabilityNote": m109,
    "stabilityGrade": m110,
    "stabilityNoRankHint": MessageLookupByLibrary.simpleMessage(
      "Test more to rank",
    ),
    "stabilityPendingHint": m111,
    "stabilityRank": m112,
    "stabilityScore": MessageLookupByLibrary.simpleMessage("Score"),
    "stabilityVariationNote": m113,
    "stackMode": MessageLookupByLibrary.simpleMessage("Stack Mode"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "start": MessageLookupByLibrary.simpleMessage("Start"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage(
      "Text when off",
    ),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("Text when on"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("Outlined"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage(
      "Personalized Display",
    ),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("Style"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("Tonal"),
    "startTest": MessageLookupByLibrary.simpleMessage("Delay Test"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting..."),
    "startup": MessageLookupByLibrary.simpleMessage("Startup"),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Uses system DNS when disabled",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping..."),
    "storeFix": MessageLookupByLibrary.simpleMessage("Store Fix"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Fix Play Store download issues",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Strict Route"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Use TUN strict routing mode",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "subRule": MessageLookupByLibrary.simpleMessage("Sub Rule"),
    "subdomains": MessageLookupByLibrary.simpleMessage("Subdomains"),
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "success": MessageLookupByLibrary.simpleMessage("Success"),
    "supportedFormats": MessageLookupByLibrary.simpleMessage("Formats"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("Switch"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "syncAll": MessageLookupByLibrary.simpleMessage("Sync All"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "Sync animation to other pages",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("Sync Failed"),
    "system": MessageLookupByLibrary.simpleMessage("System"),
    "systemApp": MessageLookupByLibrary.simpleMessage("System App"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("System Font"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("System Proxy"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("Set system proxy"),
    "tab": MessageLookupByLibrary.simpleMessage("Tab"),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage(
      "Join a tailnet, sign in from the status card after saving",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP Concurrent"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Allow concurrent TCP connections",
    ),
    "testFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "testInterval": MessageLookupByLibrary.simpleMessage("Test Interval"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "How often auto groups test node delay",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("Delay Tolerance"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "Adjust the switching tolerance of auto test groups",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("Test URL"),
    "testing": MessageLookupByLibrary.simpleMessage("Testing"),
    "textScale": MessageLookupByLibrary.simpleMessage("Text Scaling"),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Theme Color"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Set theme color options",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Theme Mode"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("This Month"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("This Week"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("Three Bounce"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3 Columns"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("Three In Out"),
    "tight": MessageLookupByLibrary.simpleMessage("Compact"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "tip": MessageLookupByLibrary.simpleMessage("Tip"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage(
      "Title is too long, maximum 20 characters supported",
    ),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS Port Sniffing"),
    "today": MessageLookupByLibrary.simpleMessage("Today"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Tonal Spot"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("Max 5 rules allowed"),
    "toolConnectivityDesc": MessageLookupByLibrary.simpleMessage(
      "Check common services, with per-node batch testing",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("Clear history"),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "Measure download, upload and latency",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("Toolbox"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage(
      "Network diagnostics, debugging and utilities",
    ),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "Tap a card to change its size, long-press and drag to rearrange",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "Click a card to change its size, drag to rearrange",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage(
      "Select a card and press OK to change its size",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Total Traffic"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy Port"),
    "traceroute": MessageLookupByLibrary.simpleMessage("Traceroute"),
    "tracerouteContinuous": MessageLookupByLibrary.simpleMessage("Continuous"),
    "tracerouteDone": MessageLookupByLibrary.simpleMessage("Trace Complete"),
    "tracerouteHops": MessageLookupByLibrary.simpleMessage("Hops"),
    "tracerouteNoReply": MessageLookupByLibrary.simpleMessage("No reply"),
    "tracerouteNotReached": MessageLookupByLibrary.simpleMessage(
      "Target not reached",
    ),
    "traceroutePrivate": MessageLookupByLibrary.simpleMessage(
      "Private address",
    ),
    "tracerouteQuick": MessageLookupByLibrary.simpleMessage("Quick"),
    "tracerouteReached": m114,
    "tracerouteReady": MessageLookupByLibrary.simpleMessage(
      "Enter a target to start tracing",
    ),
    "tracerouteResult": MessageLookupByLibrary.simpleMessage("Trace Result"),
    "tracerouteRound": m115,
    "tracerouteRounds": MessageLookupByLibrary.simpleMessage("Rounds"),
    "tracerouteRunning": MessageLookupByLibrary.simpleMessage("Tracing"),
    "tracerouteShort": MessageLookupByLibrary.simpleMessage("Trace"),
    "tracerouteStandard": MessageLookupByLibrary.simpleMessage("Standard"),
    "tracerouteStart": MessageLookupByLibrary.simpleMessage("Start Trace"),
    "tracerouteTip": MessageLookupByLibrary.simpleMessage(
      "Traceroute bypasses the proxy and sends ICMP straight from this device\'s network interface, showing the real path of the local network. A hop with no reply usually means the router ignores probes, not packet loss",
    ),
    "trafficDailyAvg": MessageLookupByLibrary.simpleMessage("Daily avg"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("Ranking"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "Clear all traffic statistics?",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "See exactly where your traffic goes by day, week and month",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage(
      "Record details",
    ),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "Record domains, processes, nodes and rules. When off, only totals are kept",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "Off by default. Once on, traffic is recorded on this device only",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage(
      "Traffic statistics",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage(
      "Data retention",
    ),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage(
      "Show site icons",
    ),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "Fetch icons from the sites first, use Google\'s icon service when a site has no sharp icon, and cache them locally",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("Trend"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic Usage"),
    "trafficViewDay": MessageLookupByLibrary.simpleMessage("View day"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Tray Click Behavior",
    ),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("Tray Enhancement"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "Control proxy groups via tray menu",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("Invert Tray Icon"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "Invert the current tray icon color",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "Please try manual refresh",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "Use TUN to take over device traffic",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "Enabling the TUN virtual network adapter requires Administrator or ROOT privileges.",
    ),
    "tunForwardingConflict": m116,
    "tunStartFailed": m117,
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN Virtual Network Adapter",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("Listen Address"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Use traffic forwarding tunnel",
    ),
    "tunnelList": MessageLookupByLibrary.simpleMessage("Forwarding List"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("Network Protocol"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("e.g.: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("Proxy Name"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: proxy (optional)",
    ),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("Target Address"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("Scan / LAN Import"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "Scan QR or push profile to TV via LAN",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "Or enter directly in phone browser:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "No available LAN detected, please check Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "Ensure phone and TV are on the same Wi-Fi network",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "Scan the QR code with a supported camera or browser",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "Paste subscription URL or upload profile on the webpage and push",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "Profile received, importing...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "Waiting for profile from phone...",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2 Columns"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Unable to update current profile",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("Unauthorized"),
    "undo": MessageLookupByLibrary.simpleMessage("Undo"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Unified Delay"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Exclude handshake delays from testing",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("Unlock"),
    "unlocked": MessageLookupByLibrary.simpleMessage("Completed"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "unpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "update": MessageLookupByLibrary.simpleMessage("Update"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Update download failed",
    ),
    "updateDownloaded": MessageLookupByLibrary.simpleMessage(
      "Update downloaded",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "Update is downloading",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "Update install failed",
    ),
    "updateReadyAppTip": m118,
    "updateTime": MessageLookupByLibrary.simpleMessage("Update Time"),
    "updateTip": MessageLookupByLibrary.simpleMessage("Upgrade Notice"),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "uriShareUnsupported": MessageLookupByLibrary.simpleMessage(
      "This node can\'t be shared as a URI",
    ),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("Get profile via URL"),
    "urlTip": m119,
    "usageStyle": MessageLookupByLibrary.simpleMessage("Usage Style"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("Bars"),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage(
      "Concentric Rings",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("Rings"),
    "usageStyleSingle": MessageLookupByLibrary.simpleMessage("Single row"),
    "useCustomUa": MessageLookupByLibrary.simpleMessage("Use specified UA"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "Script per Profile",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Use Hosts"),
    "useHttpsLink": MessageLookupByLibrary.simpleMessage("Use HTTPS links"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("Use System Hosts"),
    "userAuth": MessageLookupByLibrary.simpleMessage("User Authentication"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "No authentication configured, LAN connections do not require credentials",
    ),
    "username": MessageLookupByLibrary.simpleMessage("Username"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "Username cannot contain colons",
    ),
    "value": MessageLookupByLibrary.simpleMessage("Value"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Vibrant"),
    "view": MessageLookupByLibrary.simpleMessage("View"),
    "viewChangelog": MessageLookupByLibrary.simpleMessage("View Changelog"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage(
      "View Detailed IP Data",
    ),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN-related settings"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Route traffic via VpnService",
    ),
    "vpnRouteTip": MessageLookupByLibrary.simpleMessage(
      "Note: On Android, the IP ranges in this list go through the VPN Service, and all others bypass it automatically",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN failed to start, please try again later",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Attach HTTP proxy to VpnService",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "Restart VPN to apply changes",
    ),
    "wakelock": MessageLookupByLibrary.simpleMessage("Wakelock"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "Keeps the screen on and app active in the background without requiring special CPU wakelock permissions.",
    ),
    "wallpaper": MessageLookupByLibrary.simpleMessage("Custom background"),
    "wallpaperAdjust": MessageLookupByLibrary.simpleMessage(
      "Image adjustments",
    ),
    "wallpaperBlur": MessageLookupByLibrary.simpleMessage("Blur"),
    "wallpaperCards": MessageLookupByLibrary.simpleMessage("Cards"),
    "wallpaperClear": MessageLookupByLibrary.simpleMessage("Clear"),
    "wallpaperDecodeFailed": MessageLookupByLibrary.simpleMessage(
      "Unable to read this image",
    ),
    "wallpaperDesc": MessageLookupByLibrary.simpleMessage(
      "Customize the app\'s background and wallpaper",
    ),
    "wallpaperEditor": MessageLookupByLibrary.simpleMessage("Editor"),
    "wallpaperEffect": MessageLookupByLibrary.simpleMessage("Effect"),
    "wallpaperEmpty": MessageLookupByLibrary.simpleMessage("No wallpaper set"),
    "wallpaperFade": MessageLookupByLibrary.simpleMessage("Wallpaper overlay"),
    "wallpaperFadeOut": MessageLookupByLibrary.simpleMessage("Fade out"),
    "wallpaperFocus": MessageLookupByLibrary.simpleMessage("Framing"),
    "wallpaperFocusDesc": MessageLookupByLibrary.simpleMessage(
      "Drag the frame to adjust framing",
    ),
    "wallpaperFollow": MessageLookupByLibrary.simpleMessage("Same as cards"),
    "wallpaperGallery": MessageLookupByLibrary.simpleMessage("Gallery"),
    "wallpaperImages": MessageLookupByLibrary.simpleMessage("Images"),
    "wallpaperLegible": MessageLookupByLibrary.simpleMessage(
      "Adaptive backing",
    ),
    "wallpaperLegibleDesc": MessageLookupByLibrary.simpleMessage(
      "Adjusts backing to match wallpaper colors",
    ),
    "wallpaperMuted": MessageLookupByLibrary.simpleMessage("Soft"),
    "wallpaperNavBar": MessageLookupByLibrary.simpleMessage(
      "Bottom navigation bar",
    ),
    "wallpaperOpacity": MessageLookupByLibrary.simpleMessage("Opacity"),
    "wallpaperOriginal": MessageLookupByLibrary.simpleMessage("Original"),
    "wallpaperPages": MessageLookupByLibrary.simpleMessage("Applies to"),
    "wallpaperPick": MessageLookupByLibrary.simpleMessage("Choose image"),
    "wallpaperProfilePages": MessageLookupByLibrary.simpleMessage(
      "Profiles subpages",
    ),
    "wallpaperProxyPages": MessageLookupByLibrary.simpleMessage(
      "Proxies subpages",
    ),
    "wallpaperRemove": MessageLookupByLibrary.simpleMessage("Remove wallpaper"),
    "wallpaperSeparate": MessageLookupByLibrary.simpleMessage(
      "Per-image settings",
    ),
    "wallpaperSeparateDesc": MessageLookupByLibrary.simpleMessage(
      "Remember adjustments and effect for each wallpaper",
    ),
    "wallpaperSettingPages": MessageLookupByLibrary.simpleMessage(
      "App settings",
    ),
    "wallpaperShownPages": MessageLookupByLibrary.simpleMessage("Shown on"),
    "wallpaperSidebar": MessageLookupByLibrary.simpleMessage("Sidebar"),
    "wallpaperSidebarCard": MessageLookupByLibrary.simpleMessage(
      "Floating card",
    ),
    "wallpaperSidebarFade": MessageLookupByLibrary.simpleMessage("Soft mist"),
    "wallpaperSidebarStyle": MessageLookupByLibrary.simpleMessage(
      "Sidebar style",
    ),
    "wallpaperSidebarTitleBar": MessageLookupByLibrary.simpleMessage(
      "Sidebar and title bar",
    ),
    "wallpaperTitleFade": MessageLookupByLibrary.simpleMessage("Top overlay"),
    "wallpaperTooLarge": MessageLookupByLibrary.simpleMessage(
      "This image is too large; use one under 50 megapixels or a JPEG",
    ),
    "wallpaperToolPages": MessageLookupByLibrary.simpleMessage(
      "Toolbox subpages",
    ),
    "wallpaperTop": MessageLookupByLibrary.simpleMessage("Top only"),
    "wallpaperVeil": MessageLookupByLibrary.simpleMessage("Page overlay"),
    "wallpaperVeilDesc": MessageLookupByLibrary.simpleMessage(
      "Improves readability on content pages",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("Wandering Cubes"),
    "wave": MessageLookupByLibrary.simpleMessage("Wave"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("Wave Spinner"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "WebDAV Configuration",
    ),
    "webDAVTip": m120,
    "whitelist": MessageLookupByLibrary.simpleMessage("Whitelist"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Whitelist Mode"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("Write to System"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Requires administrator privileges",
    ),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "The filesystem does not support file capabilities, falling back to setuid",
    ),
    "years": m121,
    "zerotierDesc": MessageLookupByLibrary.simpleMessage(
      "Join a ZeroTier network by its network ID",
    ),
  };
}
