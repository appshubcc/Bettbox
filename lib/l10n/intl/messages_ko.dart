// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ko locale. All the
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
  String get localeName => 'ko';

  static String m0(count, skipped) => "${count}개 추가, 이미 있는 ${skipped}개는 건너뜀";

  static String m1(count) => "${count}개 추가";

  static String m2(log) => "Bettbox(Mihomo) 로그 분석: ${log}";

  static String m3(error) => "자동 백업 실패: ${error}";

  static String m4(minutes) => "업데이트 간격은 ${minutes}분 이상이어야 합니다";

  static String m5(count) => "${count}개 실패";

  static String m6(message) => "마지막 생성 실패: ${message}";

  static String m7(count) => "최대 ${count}개의 구독을 병합할 수 있습니다";

  static String m8(count) => "노드 ${count}개";

  static String m9(proxies, duplicates, time) =>
      "노드 ${proxies}개 · 중복 ${duplicates}개 제거 · ${time}";

  static String m10(count) => "프로필 ${count}개 병합";

  static String m11(value) => "평균 ${value}";

  static String m12(count) => "${Intl.plural(count, other: '일')}";

  static String m13(mode) =>
      "${Intl.select(mode, {'bars': '막대', 'other': '점'})}";

  static String m14(count, start, end) => "${count}회 · ${start} – ${end}";

  static String m15(size, count) => "사용 용량 ${size} · 현재 프로필 ${count}개";

  static String m16(count) => "선택한 ${count}개 항목을 삭제하시겠습니까?";

  static String m17(count) => "포함된 노드 ${count}개도 함께 삭제됩니다";

  static String m18(label) =>
      "이 프로필은 \"${label}\"에 병합되어 있습니다. 삭제하면 병합 구독에서 제외됩니다.";

  static String m19(label) => "선택한 ${label} 항목들을 삭제하시겠습니까?";

  static String m20(count) => "연결된 라우팅 규칙 ${count}개도 함께 삭제됩니다";

  static String m21(label) => "선택한 ${label} 항목을 삭제하시겠습니까?";

  static String m22(range) => "가상 주소 ${range}";

  static String m23(domains) => "${domains}에는 항상 사용";

  static String m24(code) => "결과가 ${code}이(가) 아닐 때 사용";

  static String m25(cidr) => "결과가 ${cidr}에 속할 때 사용";

  static String m26(count) => "블랙리스트 ${count}개";

  static String m27(count) => "규칙 ${count}개";

  static String m28(count) => "화이트리스트 ${count}개";

  static String m29(ips) => "연결 시 Hosts 주소 ${ips}를 직접 사용";

  static String m30(domain) => "${domain}(으)로 매핑";

  static String m31(count) => "외 ${count}개";

  static String m32(match) => "${match} 일치";

  static String m33(reason) => "Fake-IP · ${reason}: 실제 IP를 반환합니다";

  static String m34(reason, range) =>
      "Fake-IP · ${reason}: ${range} 대역의 가상 주소를 반환합니다";

  static String m35(ips) => "Hosts 일치: ${ips} 반환 예정";

  static String m36(outbound) => "최종 출구는 \"${outbound}\", 노드가 도메인 확인";

  static String m37(outbound) => "최종 출구는 \"${outbound}\", 노드가 Hosts 주소로 직접 연결";

  static String m38(index) => "${index}번째";

  static String m39(label) => "${label} 항목은 비워둘 수 없습니다";

  static String m40(label) => "${label} 항목이 이미 존재합니다";

  static String m41(name) => "전치 ${name}이(가) 없어 직접 연결합니다";

  static String m42(name) => "${name} 설명";

  static String m43(count) => "${Intl.plural(count, other: '${count}회')}";

  static String m44(count) => "${Intl.plural(count, other: '시간')}";

  static String m45(count) => "아이콘 ${count}개";

  static String m46(inbound, user) => "${inbound} (사용자 ${user})";

  static String m47(value) => "올바른 IP 또는 서브넷이 아닙니다: ${value}";

  static String m48(score) =>
      "Scamalytics는 이 IP의 웹 트래픽을 직접 관측합니다. 점수 ${score}은(는) 그중 사기로 의심되는 트래픽의 비율을 나타냅니다.";

  static String m49(score, isp) =>
      "Scamalytics는 이 IP의 웹 트래픽을 직접 관측할 수 없습니다. 점수 ${score}은(는) ${isp}이(가) 운영하는 IP 전체의 위험도를 바탕으로 추정한 값입니다.";

  static String m50(code) => "서버가 테스트를 거부했습니다 (오류 ${code})";

  static String m51(lost, total) => "${lost}/${total} 패킷";

  static String m52(name) => "스캔됨: ${name}";

  static String m53(value) => "${value}초";

  static String m54(port) => "포트 ${port}에서 대기 중";

  static String m55(count) => "스트림 ${count}개";

  static String m56(count) => "${count}";

  static String m57(count) => "${count}바이트";

  static String m58(address) => "${address}에서";

  static String m59(count) => "최근 ${count}개만 표시합니다. 결과를 복사하면 모두 볼 수 있습니다";

  static String m60(min, avg, max, jitter) =>
      "왕복 시간: 최소 ${min} / 평균 ${avg} / 최대 ${max} / 지터 ${jitter} ms";

  static String m61(target) => "${target}의 Ping 통계";

  static String m62(sent, received, lost, loss) =>
      "보냄 ${sent}, 받음 ${received}, 손실 ${lost} (${loss}% 손실)";

  static String m63(level) => "${level} 모드는 네트워크 디버깅용입니다. 평소에는 끄는 것을 권장합니다";

  static String m64(enabled, total) => "${total}개 중 ${enabled}개 사용";

  static String m65(done, total, unlocked) =>
      "${done}/${total} 검사 · 사용 가능 ${unlocked}";

  static String m66(value) => "중앙 ${value}ms";

  static String m67(size) => "${size} 확보됨";

  static String m68(index) => "병합 구독 ${index}";

  static String m69(count) => "${Intl.plural(count, other: '분')}";

  static String m70(count) => "${Intl.plural(count, other: '개월')}";

  static String m71(count) => "${count}개";

  static String m72(ip) => "${ip}로 일치";

  static String m73(count) => "새 로그 ${count}개";

  static String m74(count) => "유효하지 않은 노드 ${count}개를 건너뛰었습니다";

  static String m75(scheme) => "${scheme}:// 링크는 아직 지원되지 않습니다";

  static String m76(name) => "현재 코어는 ${name}을(를) 지원하지 않습니다";

  static String m77(prefix) => "노드 접두사: ${prefix}";

  static String m78(count, label) => "「${label}」에 노드 ${count}개를 추가했습니다";

  static String m79(label) => "${label} 항목이 없습니다";

  static String m80(min, max) => "${min}~${max} 사이의 정수를 입력하세요";

  static String m81(label) => "${label} 항목은 숫자여야 합니다";

  static String m82(label) => "${label}만 보기";

  static String m83(name) => "${name} 열기";

  static String m84(name) => "${name} 사용 안내";

  static String m85(port) =>
      "포트 ${port}이(가) 이미 사용 중입니다. 포트를 변경하거나 해당 포트를 사용하는 다른 앱을 종료하세요";

  static String m86(label) => "${label} 항목은 1024~49151 사이여야 합니다 (0은 비활성화)";

  static String m87(statusCode) =>
      "프로필 가져오기에 실패했습니다. 네트워크 상태를 확인하거나 구독 링크를 재설정해 보세요 ( HTTP 오류 코드: ${statusCode} )";

  static String m88(count) => "제공자 ${count}개";

  static String m89(count) => "프로필 ${count}개를 복구했습니다";

  static String m90(terms) =>
      "Cloudflare에 새 WARP 기기를 등록합니다. 계속하면 ${terms}에 동의하는 것으로 간주됩니다.";

  static String m91(count) => "${count}개 추가";

  static String m92(count) => "${count}개 제거";

  static String m93(index, time) => "규칙 #${index}에서 확인 · ${time} ms";

  static String m94(ips) => "Hosts 일치: ${ips}";

  static String m95(total, index) => "총 ${total}개 규칙 중 #${index} 일치";

  static String m96(total) => "총 ${total}개 규칙";

  static String m97(count) => "규칙 ${count}개";

  static String m98(count, group) => "규칙 ${count}개, ${group} 그룹에 포함됨";

  static String m99(count) => "${count}줄 무시: 지원되지 않는 유형이거나 규칙 세트가 없음";

  static String m100(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': '도메인과 모든 하위 도메인에 일치합니다. 예: google.com은 www.google.com에도 일치', 'DOMAIN': '정확히 같은 도메인에만 일치합니다. 예: google.com은 www.google.com에 일치하지 않음', 'DOMAIN_KEYWORD': '키워드를 포함하는 도메인에 일치합니다. 예: google', 'DOMAIN_WILDCARD': '와일드카드로 도메인에 일치합니다. *는 임의의 문자열, ?는 한 글자. 예: *.google.com', 'DOMAIN_REGEX': '정규식으로 도메인에 일치합니다', 'GEOSITE': 'GeoSite 데이터베이스의 도메인 분류에 일치합니다. 예: google, cn', 'IP_CIDR': '목적지 IP 대역에 일치합니다. 예: 192.168.1.0/24. 단일 IP는 /32, IPv6은 /128', 'IP_SUFFIX': '끝부분 비트가 같은 IP에 일치합니다. 예: 8.8.8.8/24는 끝 24비트를 비교', 'IP_ASN': '목적지 IP의 AS 번호에 일치합니다. 예: 13335', 'GEOIP': '목적지 IP의 국가 또는 지역 코드에 일치합니다. 예: CN', 'SRC_IP_CIDR': '연결 출발지 IP 대역에 일치합니다. 예: 192.168.1.0/24', 'SRC_IP_SUFFIX': '끝부분 비트가 같은 출발지 IP에 일치합니다', 'SRC_IP_ASN': '출발지 IP의 AS 번호에 일치합니다', 'SRC_GEOIP': '출발지 IP의 국가 또는 지역 코드에 일치합니다', 'PROCESS_NAME': '프로세스 이름으로 일치합니다. Android에서는 앱 패키지 이름', 'PROCESS_NAME_WILDCARD': '와일드카드로 프로세스 이름에 일치합니다. *는 임의의 문자열, ?는 한 글자', 'PROCESS_NAME_REGEX': '정규식으로 프로세스 이름에 일치합니다', 'PROCESS_PATH': '프로세스 실행 파일의 전체 경로로 일치합니다', 'PROCESS_PATH_WILDCARD': '와일드카드로 프로세스 경로에 일치합니다. *는 임의의 문자열, ?는 한 글자', 'PROCESS_PATH_REGEX': '정규식으로 프로세스 경로에 일치합니다', 'UID': '프로세스의 Linux 사용자 ID로 일치합니다. 범위 지정 가능. 예: 1000-1999', 'DST_PORT': '목적지 포트에 일치합니다. 여러 개는 /로, 범위는 -로. 예: 80/443/8000-9000', 'SRC_PORT': '출발지 포트에 일치합니다. 여러 개는 /로, 범위는 -로', 'NETWORK': '전송 프로토콜에 일치합니다. tcp 또는 udp', 'IN_PORT': '로컬 인바운드 수신 포트에 일치합니다', 'IN_TYPE': '인바운드 유형에 일치합니다. 예: HTTP, SOCKS5, TUN. 여러 개는 /로 구분', 'IN_NAME': '인바운드 리스너 이름에 일치합니다. 여러 개는 /로 구분', 'IN_USER': '인바운드 인증에 사용한 사용자 이름에 일치합니다. 여러 개는 /로 구분', 'DSCP': 'IP 헤더의 DSCP 표시에 일치합니다. 범위 0~63', 'RULE_SET': '규칙 프로바이더의 내용에 일치합니다', 'AND': '모든 하위 조건을 만족하면 일치합니다. 예: ((DOMAIN,baidu.com),(NETWORK,UDP))', 'OR': '하위 조건 중 하나라도 만족하면 일치합니다. 예: ((NETWORK,UDP),(DST-PORT,443))', 'NOT': '하위 조건을 만족하지 않으면 일치합니다. 예: ((DOMAIN,baidu.com))', 'SUB_RULE': '조건을 만족하면 선택한 하위 규칙으로 계속 일치를 확인합니다. 예: (NETWORK,TCP)', 'MATCH': '모든 트래픽에 일치합니다. 이후 규칙은 적용되지 않습니다', 'other': '${type}'})}";

  static String m101(type) =>
      "${Intl.select(type, {'DOMAIN_SUFFIX': '도메인 접미사', 'DOMAIN': '전체 도메인', 'DOMAIN_KEYWORD': '도메인 키워드', 'DOMAIN_WILDCARD': '도메인 와일드카드', 'DOMAIN_REGEX': '도메인 정규식', 'GEOSITE': 'GeoSite', 'IP_CIDR': 'IP 대역', 'IP_SUFFIX': 'IP 접미사', 'IP_ASN': 'IP ASN', 'GEOIP': 'GeoIP', 'SRC_IP_CIDR': '출발지 IP 대역', 'SRC_IP_SUFFIX': '출발지 IP 접미사', 'SRC_IP_ASN': '출발지 IP ASN', 'SRC_GEOIP': '출발지 GeoIP', 'PROCESS_NAME': '프로세스 이름', 'PROCESS_NAME_WILDCARD': '프로세스 이름 와일드카드', 'PROCESS_NAME_REGEX': '프로세스 이름 정규식', 'PROCESS_PATH': '프로세스 경로', 'PROCESS_PATH_WILDCARD': '프로세스 경로 와일드카드', 'PROCESS_PATH_REGEX': '프로세스 경로 정규식', 'UID': '사용자 ID', 'DST_PORT': '목적지 포트', 'SRC_PORT': '출발지 포트', 'NETWORK': '네트워크 유형', 'IN_PORT': '인바운드 포트', 'IN_TYPE': '인바운드 유형', 'IN_NAME': '인바운드 이름', 'IN_USER': '인바운드 사용자', 'DSCP': 'DSCP', 'RULE_SET': '규칙 세트', 'AND': '논리 AND', 'OR': '논리 OR', 'NOT': '논리 NOT', 'SUB_RULE': '하위 규칙', 'MATCH': '모두 일치', 'other': '${type}'})}";

  static String m102(count, total) => "평가됨 ${count} / ${total}";

  static String m103(count) => "${count}개 선택됨";

  static String m104(count) => "다중은 ${count}개의 병렬 연결로 대역폭을 채웁니다";

  static String m105(provider) =>
      "아웃바운드가 ${provider} 속도 테스트를 차단하고 있을 수 있습니다. 측정 소스나 아웃바운드를 바꿔 보세요.";

  static String m106(protocol, fallback) =>
      "${protocol}를 사용할 수 없어 ${fallback}로 전환했습니다";

  static String m107(count) => "${count}개 연결";

  static String m108(provider) => "${provider}(으)로 전환";

  static String m109(kind) =>
      "${Intl.select(kind, {'high': '실패 적음', 'low': '가끔 실패', 'other': '실패 잦음'})}";

  static String m110(grade) =>
      "${Intl.select(grade, {'excellent': '우수', 'good': '양호', 'fair': '보통', 'poor': '불안정', 'other': '부족'})}";

  static String m111(count) => "${Intl.plural(count, other: '${count}회 더 필요')}";

  static String m112(rank, total) => "순위 ${rank}/${total}";

  static String m113(kind) =>
      "${Intl.select(kind, {'steady': '안정', 'jittery': '변동 큼', 'other': '고지연 잦음'})}";

  static String m114(hops) => "${hops}홉 만에 도달";

  static String m115(round, count) => "${round} / ${count} 라운드";

  static String m116(name) =>
      "네트워크 어댑터 \"${name}\"에 IPv4 포워딩이 켜져 있어(보통 Windows 모바일 핫스팟을 켠 경우) TUN 모드에서 IPv4 연결이 실패할 것으로 예상됩니다. 먼저 모바일 핫스팟을 끄고, 그래도 안 되면 관리자 권한 PowerShell에서 다음을 실행하세요:";

  static String m117(reason) => "TUN 가상 어댑터를 시작하지 못했습니다: ${reason}";

  static String m118(appName) =>
      "새 버전 설치 패키지가 준비되었습니다. 서비스 보호를 위해 업그레이드 전에 실행 중인 ${appName}을(를) 종료합니다. 확인을 누르면 설치를 시작합니다.";

  static String m119(label) => "${label} 항목은 올바른 URL이어야 합니다";

  static String m120(name) =>
      "저장소 서비스에서 제공하는 WebDAV 정보를 입력하세요. 백업은 ${name} 폴더에 저장되며, AES 암호화 백업을 켜는 것을 권장합니다";

  static String m121(count) => "${Intl.plural(count, other: '년')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("정보"),
    "accessControl": MessageLookupByLibrary.simpleMessage("액세스 제어"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 앱만 VPN을 통해 연결",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("앱 허용/차단 목록 설정"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 앱은 VPN 연결에서 제외",
    ),
    "account": MessageLookupByLibrary.simpleMessage("계정"),
    "action": MessageLookupByLibrary.simpleMessage("작업"),
    "actionStyle": MessageLookupByLibrary.simpleMessage("버튼 스타일"),
    "actionStyleCapsule": MessageLookupByLibrary.simpleMessage("캡슐"),
    "actionStyleCircle": MessageLookupByLibrary.simpleMessage("원형"),
    "actionStyleGroup": MessageLookupByLibrary.simpleMessage("그룹"),
    "action_mode": MessageLookupByLibrary.simpleMessage("모드 전환"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("시스템 프록시"),
    "action_start": MessageLookupByLibrary.simpleMessage("시작 / 정지"),
    "action_tun": MessageLookupByLibrary.simpleMessage("가상 어댑터 (TUN)"),
    "action_view": MessageLookupByLibrary.simpleMessage("표시 / 숨기기"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("고루틴 수"),
    "add": MessageLookupByLibrary.simpleMessage("추가"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("구성원 추가"),
    "addItemsSkippedTip": m0,
    "addItemsTip": m1,
    "addNode": MessageLookupByLibrary.simpleMessage("노드 추가"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "클립보드, QR 코드, 파일 또는 직접 입력으로 추가하거나 WARP를 등록합니다",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("프로필 추가"),
    "addRegion": MessageLookupByLibrary.simpleMessage("지역 추가"),
    "addRoute": MessageLookupByLibrary.simpleMessage("라우팅 관리"),
    "addRule": MessageLookupByLibrary.simpleMessage("규칙 추가"),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("규칙 세트 추가"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("포워딩 추가"),
    "addUser": MessageLookupByLibrary.simpleMessage("사용자 추가"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("원래 규칙에 추가"),
    "address": MessageLookupByLibrary.simpleMessage("주소"),
    "addressTip": MessageLookupByLibrary.simpleMessage("유효한 WebDAV 주소를 입력하세요"),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("관리자 권한 자동 시작"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "관리자 모드로 부팅 시 자동 실행",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("고급 설정"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "암호문 (-----BEGIN AGE ENCRYPTED FILE-----)",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage("복호화 실패"),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage("암호화 실패"),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "파일이 너무 큽니다 (최대 8MB)",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("새 키 쌍"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "내용을 입력하거나 파일을 선택하세요",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 도구"),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "양자 내성 하이브리드 키입니다. 더 안전하지만 공개 키가 길고 age v1.3 이상이 필요합니다.",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519 키 쌍이 생성되었습니다. 잘 보관하세요",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("키 유형"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage("Age 암호화 형식이 아닙니다"),
    "ageOutput": MessageLookupByLibrary.simpleMessage("결과"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("평문"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 개인키"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "올바른 Age 개인키를 먼저 입력하세요",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 공개키"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "수신자 공개 키를 하나 이상 입력하세요",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage("수신자 공개 키"),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "여러 개 가능, 한 줄에 age1… 키 하나",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "유효한 Age 개인키를 입력하세요 (AGE-SECRET-KEY-로 시작해야 함)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Age 개인키 (선택사항)",
    ),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("복호화"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("암호화"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("키"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age 암호화/복호화"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "키 생성, 텍스트·설정 암호화 및 복호화",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "모든 작업은 기기에서 처리되며 개인 키는 저장·전송되지 않습니다.",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("암호화에 사용"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage("현재 설정의 개인 키 사용"),
    "ago": MessageLookupByLibrary.simpleMessage(" 전"),
    "agree": MessageLookupByLibrary.simpleMessage("동의함"),
    "allApps": MessageLookupByLibrary.simpleMessage("모든 앱"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("할당됨"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("VPN 우회 허용"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "특정 앱의 VPN 우회 연결 허용",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN 허용"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 네트워크(LAN)를 통한 프록시 접속 허용",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "이미 배터리 최적화 예외 목록에 등록되어 있습니다",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("제목 표시줄 버튼"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "상단 오른쪽 제목 표시줄 버튼 항상 표시",
    ),
    "analyzeLogPrompt": m2,
    "app": MessageLookupByLibrary.simpleMessage("앱"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("앱 액세스 제어"),
    "appDesc": MessageLookupByLibrary.simpleMessage("앱 관련 설정 관리"),
    "appIconStyle": MessageLookupByLibrary.simpleMessage("아이콘 스타일"),
    "appIconStyleDesc": MessageLookupByLibrary.simpleMessage(
      "앱 아이콘 시각적 스타일 사용자 지정",
    ),
    "appNotInstalled": MessageLookupByLibrary.simpleMessage("앱이 설치되어 있지 않습니다"),
    "application": MessageLookupByLibrary.simpleMessage("애플리케이션"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("앱 설정 변경"),
    "applyManaged": MessageLookupByLibrary.simpleMessage("관리 모드 구성에 적용"),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "관리 모드의 모든 구성에 동시에 적용됩니다",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("인증됨"),
    "auto": MessageLookupByLibrary.simpleMessage("자동"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("자동 백업"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage("프로필 변경 시 자동 백업"),
    "autoBackupFailed": m3,
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "WebDAV에 자동 백업했습니다",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("자동 업데이트 확인"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "서비스 시작 후 업데이트 자동 확인",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("연결 자동 종료"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "노드 변경 시 기존 연결 자동 끊기",
    ),
    "autoDownloadUpdate": MessageLookupByLibrary.simpleMessage("업데이트 자동 다운로드"),
    "autoDownloadUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "새 버전을 백그라운드에서 다운로드",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("자동 시작"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("시스템 부팅 시 앱 자동 시작"),
    "autoRun": MessageLookupByLibrary.simpleMessage("자동 연결"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("앱 실행 시 자동으로 프록시 연결"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("자동 스크롤"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("펼침 고정"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("자동 업데이트"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "자동 업데이트 간격 (분)",
    ),
    "autoUpdateIntervalMin": m4,
    "autoUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "앱을 열거나 다시 전면으로 가져올 때 구독을 자동으로 확인하고 업데이트합니다",
    ),
    "availability": MessageLookupByLibrary.simpleMessage("가용률"),
    "back": MessageLookupByLibrary.simpleMessage("뒤로"),
    "backgroundDownload": MessageLookupByLibrary.simpleMessage("백그라운드 다운로드"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage("카드 워터마크"),
    "backup": MessageLookupByLibrary.simpleMessage("백업"),
    "backupAll": MessageLookupByLibrary.simpleMessage("모든 데이터 백업"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("백업 및 복구"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAV 또는 로컬로 데이터 동기화",
    ),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "AES-256으로 백업을 암호화했습니다",
    ),
    "backupFileInvalid": MessageLookupByLibrary.simpleMessage(
      "백업 파일이 손상되었거나 유효하지 않습니다",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("백업 비밀번호"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256 암호화 (비워두면 미적용)",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "이 백업은 암호화되어 있습니다. 비밀번호를 입력하세요",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "영문자, 숫자, 기호만 지원됩니다",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "백업 비밀번호가 올바르지 않습니다",
    ),
    "backupProfiles": MessageLookupByLibrary.simpleMessage("프로필만 백업"),
    "backupScopeAllDesc": MessageLookupByLibrary.simpleMessage("프로필 및 모든 앱 설정"),
    "backupScopeProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "구독, 오버라이드 스크립트, 노드, 관리 모드",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("백업 성공"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("코어 설정"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("글로벌 코어 설정 변경"),
    "batchDelete": MessageLookupByLibrary.simpleMessage("일괄 삭제"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("배터리 최적화"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "배터리 최적화 예외 권한 요청",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("연결"),
    "blacklist": MessageLookupByLibrary.simpleMessage("블랙리스트"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("블랙리스트 모드"),
    "blockComment": MessageLookupByLibrary.simpleMessage("주석"),
    "builtIn": MessageLookupByLibrary.simpleMessage("내장"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("구독 링크"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "새 구독으로 가져와 구성원에 추가",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("구성원 접기"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "활성화하면 목록에 병합된 구독 정보만 표시되며, 카드 오른쪽 아래를 탭하여 펼치거나 접을 수 있습니다",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "내용이 같은 노드는 하나만 남기며 앞선 구성원이 우선입니다",
    ),
    "bundleExpand": MessageLookupByLibrary.simpleMessage("펼치기"),
    "bundleFailures": m5,
    "bundleMemberFailed": m6,
    "bundleMemberLimit": m7,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("구성원"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "탭하여 노드 접두사 변경, 드래그하여 순서 변경",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage("구성원을 하나 이상 추가하세요"),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage("가져오기 대기"),
    "bundleProxies": m8,
    "bundleReportDesc": m9,
    "bundleSummary": m10,
    "bypassDomain": MessageLookupByLibrary.simpleMessage("우회 도메인"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 프록시 활성화 시에만 적용",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("사설 네트워크 우회"),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "사설 네트워크 IP 주소 자동 우회",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("캐시 알고리즘"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "캐시가 손상되었습니다. 초기화하시겠습니까?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "카메라 권한 거부됨",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "QR 코드 스캔을 위해 카메라 권한이 필요합니다. 설정에서 권한을 허용해 주세요.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("취소"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "시스템 앱 제외 해제",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("전체 선택 해제"),
    "cancelSelectAllConfirm": MessageLookupByLibrary.simpleMessage(
      "현재 선택한 앱을 해제할까요?",
    ),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("전체"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("중국 다이렉트"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("암호화폐"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("개발자"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("게임 센터"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("커뮤니티 플랫폼"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("스트리밍"),
    "change": MessageLookupByLibrary.simpleMessage("변경"),
    "chasingDots": MessageLookupByLibrary.simpleMessage("체이싱 도트"),
    "checkError": MessageLookupByLibrary.simpleMessage("확인 실패"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("Timeout"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "먼저 프로필을 추가해 주세요",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("업데이트 확인"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "현재 최신 버전을 사용 중입니다",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage("URL이 올바른지 확인해 주세요"),
    "checking": MessageLookupByLibrary.simpleMessage("확인 중..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("노드 또는 그룹 선택"),
    "circle": MessageLookupByLibrary.simpleMessage("서클"),
    "clear": MessageLookupByLibrary.simpleMessage("지우기"),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("캐시 지우기"),
    "clearData": MessageLookupByLibrary.simpleMessage("데이터 삭제"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "앱의 모든 설정이 초기화됩니다. 백업을 확인하세요. 계속하시겠습니까?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("위험한 작업"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("기록 삭제"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "모든 프로필의 지연 기록이 삭제되며 되돌릴 수 없습니다",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("필터 지우기"),
    "clipboard": MessageLookupByLibrary.simpleMessage("클립보드"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "구독 링크 또는 노드 공유 링크 인식",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("클립보드로 내보내기"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("클립보드에서 가져오기"),
    "close": MessageLookupByLibrary.simpleMessage("닫기"),
    "closeAll": MessageLookupByLibrary.simpleMessage("모두 닫기"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage(
      "Cloudflare 서비스 약관",
    ),
    "collapse": MessageLookupByLibrary.simpleMessage("접기"),
    "color": MessageLookupByLibrary.simpleMessage("색상"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("색상 팔레트"),
    "columns": MessageLookupByLibrary.simpleMessage("열 수"),
    "compatible": MessageLookupByLibrary.simpleMessage("호환 모드"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "일부 자체 기능을 비활성화하고 완벽한 Clash 호환성 제공",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("동시 테스트 제한"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "지연 시간 테스트 최대 동시 실행 수",
    ),
    "configInfo": MessageLookupByLibrary.simpleMessage("구성 정보"),
    "configShareYaml": MessageLookupByLibrary.simpleMessage("구성 공유(YAML)"),
    "configViewEdit": MessageLookupByLibrary.simpleMessage("구성 보기(편집)"),
    "configViewReadOnly": MessageLookupByLibrary.simpleMessage("구성 보기(읽기 전용)"),
    "confirm": MessageLookupByLibrary.simpleMessage("확인"),
    "connection": MessageLookupByLibrary.simpleMessage("활성 연결"),
    "connections": MessageLookupByLibrary.simpleMessage("연결"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("활성"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("종료됨"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("활성 및 종료된 연결 보기"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("연결 정렬"),
    "connectivity": MessageLookupByLibrary.simpleMessage("연결 상태:"),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("연결 테스트"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "현재 노드 회선이 정상인지 확인합니다",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("문의하기"),
    "content": MessageLookupByLibrary.simpleMessage("내용"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("콘텐츠 테마"),
    "continent": MessageLookupByLibrary.simpleMessage("대륙"),
    "contributors": MessageLookupByLibrary.simpleMessage("기여자 (무작위 정렬)"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("제어 비밀번호"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API 접근 비밀번호",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("클립보드에 복사되었습니다"),
    "copy": MessageLookupByLibrary.simpleMessage("복사"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("환경 변수 복사"),
    "copyLink": MessageLookupByLibrary.simpleMessage("링크 복사"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("복사 성공"),
    "core": MessageLookupByLibrary.simpleMessage("코어"),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "코어 권한 부여가 적용되지 않았습니다: 실행 중인 코어에 CAP_NET_ADMIN이 없어 TUN이 작동하지 않을 수 있습니다",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("연결됨"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("코어 정보"),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "코어가 nosuid로 마운트된 파일 시스템에 있어 파일 capability와 setuid가 적용되지 않습니다",
    ),
    "coreMountNosuidAppImage": MessageLookupByLibrary.simpleMessage(
      "코어가 nosuid로 마운트된 파일 시스템에 있어 AppImage에서는 TUN을 켤 수 없습니다. deb 또는 rpm 패키지를 사용하세요",
    ),
    "coreMountReadOnly": MessageLookupByLibrary.simpleMessage(
      "앱이 읽기 전용 위치에서 실행 중이어서 TUN을 켤 수 없습니다. 앱을 응용 프로그램 폴더로 옮긴 뒤 다시 여세요",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("코어 부하 상세"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("일시 중지됨"),
    "country": MessageLookupByLibrary.simpleMessage("지역"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("국가 / 지역"),
    "crashTest": MessageLookupByLibrary.simpleMessage("크래시 테스트"),
    "create": MessageLookupByLibrary.simpleMessage("생성"),
    "creationTime": MessageLookupByLibrary.simpleMessage("생성 시간"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("큐브 그리드"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("현재 선택"),
    "custom": MessageLookupByLibrary.simpleMessage("사용자 지정"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("사용자 지정 제목"),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage("사용자 지정 규칙 세트 주소"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("커스텀 규칙"),
    "customUrl": MessageLookupByLibrary.simpleMessage("사용자 지정 URL"),
    "cut": MessageLookupByLibrary.simpleMessage("잘라내기"),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("댄싱 스퀘어"),
    "dark": MessageLookupByLibrary.simpleMessage("다크"),
    "dashboard": MessageLookupByLibrary.simpleMessage("홈"),
    "dashboardAverage": m11,
    "dashboardPanel": MessageLookupByLibrary.simpleMessage("대시보드"),
    "dashboardPanelHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "기본적으로 암호화된 온라인 패널에 접속",
    ),
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("합계"),
    "days": m12,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("게이트웨이"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("기본 네임서버"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage("DNS 서버 해석"),
    "defaultSort": MessageLookupByLibrary.simpleMessage("기본순 정렬"),
    "defaultText": MessageLookupByLibrary.simpleMessage("기본값"),
    "delay": MessageLookupByLibrary.simpleMessage("지연 시간"),
    "delayAllFailed": MessageLookupByLibrary.simpleMessage("모두 실패"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("테스트 애니메이션"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "테스트 진행 중 표시할 애니메이션 변경",
    ),
    "delayChartMode": m13,
    "delayChartNow": MessageLookupByLibrary.simpleMessage("지금"),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage("기록 없음"),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("지연 기록이 꺼져 있음"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 측정 결과를 로컬에 기록해 추이 표시와 건강도 계산에 사용하며 최대 7일 보관합니다",
    ),
    "delayHistorySettings": MessageLookupByLibrary.simpleMessage("건강도 설정"),
    "delayHistorySummary": m14,
    "delayHistoryUsage": m15,
    "delaySort": MessageLookupByLibrary.simpleMessage("지연 시간순 정렬"),
    "delayStability": MessageLookupByLibrary.simpleMessage("지연 안정성"),
    "delayStabilityHint": MessageLookupByLibrary.simpleMessage(
      "3회 측정 후 점수화, 이후 1분에 한 번까지 기록\n데이터는 최대 7일 보관, 지난 시간은 1시간마다 1건으로 병합\n변동: 가장 느린 10% 측정이 중앙값보다 얼마나 느린지",
    ),
    "delaySwing": MessageLookupByLibrary.simpleMessage("변동"),
    "delayTrend": MessageLookupByLibrary.simpleMessage("추이"),
    "delete": MessageLookupByLibrary.simpleMessage("삭제"),
    "deleteItemsTip": m16,
    "deleteLocalNodesTip": m17,
    "deleteMemberTip": m18,
    "deleteMultipTip": m19,
    "deleteNodeRulesTip": m20,
    "deleteTip": m21,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("포워딩 삭제"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Bettbox는 강력하고 유연한 Mihomo 코어를 기반으로 깊이 있게 제작되어, 더 나은 클라이언트 경험을 제공하는 데 전념합니다. 우리의 비전: Connecting Open Source and AI, Accelerating Innovation",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("목적지 주소"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("목적지 GeoIP"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("목적지 IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("상세 정보"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "타사 API를 사용하므로 참고용으로만 확인하세요",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("개발자 모드"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "개발자 모드가 활성화되었습니다.",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("IP4P 변환 활성화"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "다이얼러 IP4P 변환 활성화",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("직접 연결"),
    "directModeNoProxy": MessageLookupByLibrary.simpleMessage(
      "직접 연결 모드, 프록시 없음",
    ),
    "directNameserver": MessageLookupByLibrary.simpleMessage("직접 연결용 네임서버"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "직접 연결 도메인 해석",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "직접 연결 DNS도 정책 준수",
    ),
    "directUpdate": MessageLookupByLibrary.simpleMessage("직접 연결로 업데이트"),
    "disableDelayHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "끄고 기록을 삭제할까요?",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("QUIC 비활성화"),
    "disableQuicBypassDirect": MessageLookupByLibrary.simpleMessage("직접 연결 우회"),
    "disableQuicBypassDirectDesc": MessageLookupByLibrary.simpleMessage(
      "직접 연결의 QUIC 트래픽을 자동으로 허용",
    ),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "특정 네트워크 문제를 완화하기 위해 QUIC 비활성화",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "스크립트 사용 시 QUIC 비활성화가 적용되지 않습니다",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("사용 안 함"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("면책 및 개인정보 안내"),
    "disclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "\"동의함\"을 누르면 위 내용을 확인한 것으로 간주됩니다",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "본 소프트웨어는 무료 오픈 소스 소프트웨어이며, 학습, 테스트, 네트워크 디버깅 등 개인적인 용도로만 제공됩니다. 프록시 제공업체나 노드 서버의 행위는 본 소프트웨어와 무관합니다",
    ),
    "disclaimerTitle": MessageLookupByLibrary.simpleMessage("면책 조항"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "새로운 버전을 발견했습니다",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("새 버전 발견"),
    "display": MessageLookupByLibrary.simpleMessage("표시"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "FakeIP 및 DNS 캐시를 지웠습니다",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS 관련 설정 업데이트"),
    "dnsFakeIpAssign": MessageLookupByLibrary.simpleMessage("가상 주소 할당"),
    "dnsFakeIpPool": m22,
    "dnsFakeIpReal": MessageLookupByLibrary.simpleMessage("실제 주소 반환"),
    "dnsFallbackDomain": m23,
    "dnsFallbackGeoip": m24,
    "dnsFallbackIpcidr": m25,
    "dnsFilterBlack": m26,
    "dnsFilterRule": m27,
    "dnsFilterWhite": m28,
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS 하이재킹"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 DNS를 인계받아 코어에서 처리",
    ),
    "dnsHostsAnswered": MessageLookupByLibrary.simpleMessage("Hosts가 응답함"),
    "dnsHostsBoth": MessageLookupByLibrary.simpleMessage("프로필 및 시스템 Hosts"),
    "dnsHostsDial": m29,
    "dnsHostsMapped": m30,
    "dnsHostsProfile": MessageLookupByLibrary.simpleMessage("프로필 Hosts"),
    "dnsMatchedRule": MessageLookupByLibrary.simpleMessage("일치한 규칙"),
    "dnsMiss": MessageLookupByLibrary.simpleMessage("일치 없음"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS 모드"),
    "dnsMoreItems": m31,
    "dnsNotConfigured": MessageLookupByLibrary.simpleMessage("설정 안 됨"),
    "dnsNotEnabled": MessageLookupByLibrary.simpleMessage(
      "현재 프로필에서 DNS가 활성화되어 있지 않습니다",
    ),
    "dnsOutbound": MessageLookupByLibrary.simpleMessage("아웃바운드"),
    "dnsPolicyHit": m32,
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("비교"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "규칙, 시스템 DNS, 지정 서버로 동시에 확인해 오염과 분류 차이를 찾습니다",
    ),
    "dnsQueryFakeIpOff": m33,
    "dnsQueryFakeIpOn": m34,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage("블랙리스트 포함"),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "블랙리스트 미포함",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "규칙 판정 fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "규칙 판정 real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage("화이트리스트 포함"),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "화이트리스트 미포함",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("도메인"),
    "dnsQueryHostsHit": m35,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("레코드 없음"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal: 실제 IP를 반환하며, 규칙은 IP로 매칭합니다",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host: 실제 IP를 반환하며, 연결 시 도메인으로 복원합니다",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS 서버"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "예: 1.1.1.1, https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "DNS 서버 형식이 올바르지 않습니다",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "프록시가 실행 중이 아니어서 \"규칙 따르기\"를 사용할 수 없습니다",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("시스템 DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "최종 출구는 DIRECT, 코어가 로컬에서 확인 후 직접 연결",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "최종 출구는 DIRECT, Hosts 주소로 직접 연결",
    ),
    "dnsQueryViaProxy": m36,
    "dnsQueryViaProxyHosts": m37,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage("규칙에 의해 거부"),
    "dnsRemoteResolve": MessageLookupByLibrary.simpleMessage("프록시 노드가 원격에서 해석"),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS 확인"),
    "dnsResolveFlow": MessageLookupByLibrary.simpleMessage("해석 과정"),
    "dnsRouting": MessageLookupByLibrary.simpleMessage("라우팅"),
    "dnsRuleIndex": m38,
    "dnsRuntimeConfig": MessageLookupByLibrary.simpleMessage(
      "현재 DNS 런타임 설정 보기",
    ),
    "dnsStageFakeIp": MessageLookupByLibrary.simpleMessage("Fake-IP 필터"),
    "dnsStageFallback": MessageLookupByLibrary.simpleMessage("대체 DNS"),
    "dnsStageMain": MessageLookupByLibrary.simpleMessage("기본 DNS"),
    "dnsStagePolicy": MessageLookupByLibrary.simpleMessage("도메인별 서버"),
    "dnsTestDomain": MessageLookupByLibrary.simpleMessage("테스트 도메인"),
    "dnsTrace": MessageLookupByLibrary.simpleMessage("확인 추적"),
    "dnsTraceDesc": MessageLookupByLibrary.simpleMessage(
      "런타임 설정을 보고 도메인 확인 과정을 추적",
    ),
    "dnsUnused": MessageLookupByLibrary.simpleMessage("사용 안 함"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("다음 요청을 허용하시겠습니까:"),
    "domain": MessageLookupByLibrary.simpleMessage("도메인"),
    "domainRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "한 줄에 도메인 하나, +. 는 모든 하위 도메인, * 는 한 단계만",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("더블 바운스"),
    "download": MessageLookupByLibrary.simpleMessage("다운로드"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("절전 모드 연동"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 Doze 절전 모드와 동기화",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("듀얼 링"),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("동적 색상"),
    "easytierDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 이름과 시크릿으로 EasyTier 네트워크에 참여",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("편집"),
    "editRoute": MessageLookupByLibrary.simpleMessage("라우팅 편집"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("포워딩 편집"),
    "editUser": MessageLookupByLibrary.simpleMessage("사용자 편집"),
    "emptyTip": m39,
    "enable": MessageLookupByLibrary.simpleMessage("켜기"),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("크래시 분석"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "필요 시 앱 크래시 로그 전송",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("오버라이드 활성화"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("속도 표시"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "메뉴 막대에 업/다운로드 속도 표시",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("사용 중"),
    "entries": MessageLookupByLibrary.simpleMessage("개 항목"),
    "example": MessageLookupByLibrary.simpleMessage("예시"),
    "exclude": MessageLookupByLibrary.simpleMessage("최근 앱 목록에서 숨기기"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("최근 실행 앱 목록에서 앱 숨기기"),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("종료"),
    "expand": MessageLookupByLibrary.simpleMessage("표준"),
    "experimental": MessageLookupByLibrary.simpleMessage("실험적 기능"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "실험적 설정 (주의해서 사용하세요)",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("만료 시간"),
    "expired": MessageLookupByLibrary.simpleMessage("만료됨"),
    "export": MessageLookupByLibrary.simpleMessage("내보내기"),
    "exportFile": MessageLookupByLibrary.simpleMessage("파일 내보내기"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("로그 내보내기"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("내보내기 성공"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("익스프레시브"),
    "externalController": MessageLookupByLibrary.simpleMessage("외부 제어"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "온라인 포트를 통해 코어 제어",
    ),
    "externalControllerPort": MessageLookupByLibrary.simpleMessage("외부 제어 포트"),
    "externalLink": MessageLookupByLibrary.simpleMessage("외부 링크"),
    "externalResources": MessageLookupByLibrary.simpleMessage("외부 리소스"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("페이딩 서클"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("페이딩 큐브"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("페이딩 포 스퀘어"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("페이딩 그리드"),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIP 필터 모드"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP 필터 동작 모드 지정",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP 필터 목록"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP 범위"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 범위"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP TTL"),
    "fallback": MessageLookupByLibrary.simpleMessage("폴백 DNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("폴백 동시 쿼리"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "기본 DNS와 폴백 DNS 동시 조회",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("주로 해외 도메인 해석에 사용"),
    "fast": MessageLookupByLibrary.simpleMessage("빠름"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      " 시스템 권한 문제로 Android에서는 더 정확한 결과를 위해 네트워크 설정의 \'VPN 우회 허용\' 옵션을 꺼야 할 수 있습니다",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM 최적화"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "FCM 직접 연결 시 네트워크 안정성 향상",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging(FCM)은 크로스 플랫폼 메시징 솔루션으로, 연결 지원 여부는 기기와 네트워크 환경에 따라 달라지므로 표시 결과는 참고용입니다.",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("피델리티"),
    "file": MessageLookupByLibrary.simpleMessage("파일"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("로컬 프로필 파일 업로드"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "파일이 수정되었습니다. 저장하시겠습니까?",
    ),
    "fileNotFound": MessageLookupByLibrary.simpleMessage("파일이 더 이상 존재하지 않습니다"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("시스템 앱 제외"),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("항상 사용"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "항상 사용하며 연결 목록에 앱 아이콘을 표시할 수 있습니다",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("프로세스 검색"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "활성화 시 프로세스 매칭 검색 가능",
    ),
    "findProcessOff": MessageLookupByLibrary.simpleMessage("사용 안 함"),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "사용하지 않으면 프로세스 규칙이 적용되지 않아 더 효율적입니다",
    ),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage("필요 시 사용"),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "관련 프로세스 규칙이 있을 때만 사용하여 더 스마트합니다",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("표시됨"),
    "fluctuation": MessageLookupByLibrary.simpleMessage("고지연"),
    "foldingCube": MessageLookupByLibrary.simpleMessage("폴딩 큐브"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("글꼴"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("강제 DNS 매핑"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 쿼리 결과를 연결에 강제 매핑",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("강제 스니핑 도메인"),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("강제 가비지 컬렉션"),
    "formatError": MessageLookupByLibrary.simpleMessage("형식이 올바른지 확인해 주세요"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4열"),
    "frontMissing": m41,
    "frontProxy": MessageLookupByLibrary.simpleMessage("전치 프록시"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "현재 전치 노드가 UDP를 지원하지 않습니다. 설정을 확인하세요",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("프루트 샐러드"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("콜드 재시작"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "코어를 완전히 재시작하여 메모리를 더 확실하게 해제",
    ),
    "fullRulesTip": MessageLookupByLibrary.simpleMessage(
      "전체 규칙이 감지되었습니다. 없는 대상은 MATCH의 대상을 사용합니다",
    ),
    "general": MessageLookupByLibrary.simpleMessage("일반"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("글로벌 일반 설정 변경"),
    "generate": MessageLookupByLibrary.simpleMessage("생성"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage("개인키에서 생성"),
    "generateQrCode": MessageLookupByLibrary.simpleMessage("QR 코드 생성"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("생성"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage("GEO 내장 리소스"),
    "geoData": MessageLookupByLibrary.simpleMessage("Geo 데이터"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO 절전 메모리"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "메모리 사용량이 적은 GEO 로더 사용",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO로드"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP 코드"),
    "global": MessageLookupByLibrary.simpleMessage("글로벌"),
    "go": MessageLookupByLibrary.simpleMessage("이동"),
    "goDownload": MessageLookupByLibrary.simpleMessage("다운로드 이동"),
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "드래그하여 그룹 순서를 변경하세요. 확인 후 저장하면 적용됩니다",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("글꼴 복구"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "표시 이상 해결을 위해 내장 글꼴 사용",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("수정 사항을 캐시하시겠습니까?"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("타임아웃 시간"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "노드 상태 점검 타임아웃 시간",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("힙 객체"),
    "helpAbout": m42,
    "helpAboutRules": MessageLookupByLibrary.simpleMessage("규칙 설명"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("사용 불가 노드 숨기기"),
    "highPriority": MessageLookupByLibrary.simpleMessage("높은 우선순위"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "메인 프로세스 및 코어 프로세스 우선순위 상향",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("노드 건강도"),
    "hitCount": m43,
    "host": MessageLookupByLibrary.simpleMessage("호스트"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("현재 프로필 Hosts 추가"),
    "hotReload": MessageLookupByLibrary.simpleMessage("핫 리로드"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "코어를 계속 실행하여 프로필을 더 빠르게 전환",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("단축키 충돌"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("단축키 관리"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "키보드로 애플리케이션 제어",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("모래시계"),
    "hours": m44,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTP 포트 스니핑"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP 포워딩"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "활성화 시 ICMP Ping 지원",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("아이콘"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("아이콘 설정"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "프록시 그룹 ICON 아이콘 사용자 지정",
    ),
    "iconCount": m45,
    "iconSets": MessageLookupByLibrary.simpleMessage("아이콘 세트"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("아이콘 스타일"),
    "iconStyleCupertino": MessageLookupByLibrary.simpleMessage("Cupertino"),
    "iconStyleCupertinoDesc": MessageLookupByLibrary.simpleMessage(
      "Apple iOS / SF Symbols 시각적 스타일",
    ),
    "iconStyleMaterial": MessageLookupByLibrary.simpleMessage("Material"),
    "iconStyleMaterialDesc": MessageLookupByLibrary.simpleMessage(
      "Google Material Design 시각적 스타일",
    ),
    "iconStylePhosphor": MessageLookupByLibrary.simpleMessage("Phosphor"),
    "iconStylePhosphorDesc": MessageLookupByLibrary.simpleMessage(
      "현대적인 기하학적 미니멀 스타일",
    ),
    "iconUrl": MessageLookupByLibrary.simpleMessage("아이콘 URL"),
    "import": MessageLookupByLibrary.simpleMessage("가져오기"),
    "importFailed": MessageLookupByLibrary.simpleMessage("가져오기 실패"),
    "importFile": MessageLookupByLibrary.simpleMessage("파일에서 가져오기"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("코드로 가져오기"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("URL에서 가져오기"),
    "importUrl": MessageLookupByLibrary.simpleMessage("URL에서 가져오기"),
    "inUse": MessageLookupByLibrary.simpleMessage("현재 사용"),
    "inbound": MessageLookupByLibrary.simpleMessage("인바운드"),
    "inboundWithUser": m46,
    "infiniteTime": MessageLookupByLibrary.simpleMessage("무제한"),
    "infoGroups": MessageLookupByLibrary.simpleMessage("그룹"),
    "infoNodes": MessageLookupByLibrary.simpleMessage("노드"),
    "infoRules": MessageLookupByLibrary.simpleMessage("규칙"),
    "init": MessageLookupByLibrary.simpleMessage("초기화"),
    "injectNode": MessageLookupByLibrary.simpleMessage("이 구성에 주입"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "관리 또는 스크립트 모드가 아니면 현재 구성에만 적용됩니다",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "현재 구성이 로드된 후 프록시 그룹을 선택할 수 있습니다",
    ),
    "injectNodeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "관리 또는 스크립트 모드에서는 기본적으로 전체에 적용됩니다",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "올바른 단축키를 입력하세요",
    ),
    "install": MessageLookupByLibrary.simpleMessage("설치"),
    "installTime": MessageLookupByLibrary.simpleMessage("설치 시간"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("스마트 선택"),
    "intelligentSelectedConfirm": MessageLookupByLibrary.simpleMessage(
      "프리셋 규칙으로 자동 선택할까요?",
    ),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("내부 트래픽"),
    "internet": MessageLookupByLibrary.simpleMessage("인터넷"),
    "interval": MessageLookupByLibrary.simpleMessage("간격"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("LAN 및 게이트웨이"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("내부 IP"),
    "invalidCidrTip": m47,
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("올바른 아이콘 세트가 아닙니다"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "유효하지 않은 IP 또는 CIDR 형식입니다",
    ),
    "ip": MessageLookupByLibrary.simpleMessage("IP"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 주소"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("표시 전환"),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage("국내 로컬 IP"),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP 또는 도메인"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "올바른 IP 또는 도메인을 입력하세요",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("로컬 네트워크"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("내 IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("기본 노드 IP"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "이 도메인을 확인할 수 없습니다",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("조회 결과"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("IP 표시 보호"),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP 위험 알림"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("많음"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("적음"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("보통"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("익명 VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("블랙리스트 등록"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("IP 순도 확인"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage("상업용 서버"),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("데이터 센터"),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("높은 위험"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("조회할 IP 입력"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage("프리미엄 주거용 IP"),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage("호스팅 또는 프록시"),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("호스트 이름"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage("유효한 공인 IP를 입력하세요"),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("낮은 위험"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("중간 위험"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage("관측된 트래픽"),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage("사업자 트래픽"),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("연결 유형"),
    "ipRiskNoteDirect": m48,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "이 평가는 웹 트래픽만을 대상으로 하며, 다른 트래픽의 위험도는 다를 수 있습니다.",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "사기 점수(0–100)는 이 IP의 웹 트래픽 중 Scamalytics가 사기로 의심하는 비율을 나타냅니다.",
    ),
    "ipRiskNoteIndirect": m49,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("소유자"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "다른 지역의 트래픽을 중계하고 있을 수 있으며, 실제 사용자는 어디에나 있을 수 있습니다",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("사기 의심"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage("사기 점수 안내"),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "이 IP의 웹 트래픽은 사기범의 활동일 가능성이 높습니다.",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "이 IP의 웹 트래픽은 사기범의 활동일 가능성이 매우 높습니다.",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("프록시 유형"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("공개 프록시"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage("주거용 프록시"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("사기 점수"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage("검색 엔진 크롤러"),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("서버"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("거의 전부"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("거의 없음"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("일부"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("데이터 출처"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor 출구 노드"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("매우 높은 위험"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("웹 프록시"),
    "ipRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "한 줄에 대역 하나, 프리픽스 길이 필수, IPv4 및 IPv6 지원",
    ),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / 서브넷 마스크"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "서버 주소 (예: 192.168.1.5)",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "서버 주소를 입력하세요",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("이 기기 주소"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("전송 속도"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("양방향"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("클라이언트"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("iperf3 명령"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("연결 중…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("방향"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("테스트 완료"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("시간"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "서버가 다른 테스트를 진행 중입니다. 잠시 후 다시 시도하세요",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "테스트가 중단되었습니다",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage("서버를 시작할 수 없습니다"),
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "응답이 올바르지 않습니다. 상대가 iPerf3 서버가 아닐 수 있습니다",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "연결이 거부되었습니다. 상대 기기에서 iPerf3 서버가 실행 중인지 확인하세요",
    ),
    "iperfErrorServer": m50,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "연결 시간이 초과되었습니다. 주소와 네트워크를 확인하세요",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "UDP 핸드셰이크에 실패했습니다. 방화벽에 차단되었을 수 있습니다",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "서버에 연결할 수 없습니다",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "다른 기기에서 연결할 수 없다면 시스템 방화벽에서 Bettbox 코어의 수신 연결을 허용하세요.",
    ),
    "iperfLostPackets": m51,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "LAN 주소를 찾을 수 없습니다. Wi-Fi 또는 유선 네트워크 연결을 확인하세요",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("병렬"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("상대"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("포트"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "1–65535 사이의 포트를 입력하세요",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("프로토콜"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "서버 주소를 입력하거나 QR 코드를 스캔해 시작하세요",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("수신"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("테스트 결과"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("다시 테스트"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("재전송"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("왕복 지연"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("테스트 중"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("스캔하여 연결"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "다른 기기의 Bettbox로 스캔하면 바로 연결됩니다",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "iPerf3 연결 QR 코드가 아닙니다",
    ),
    "iperfScanned": m52,
    "iperfSeconds": m53,
    "iperfSend": MessageLookupByLibrary.simpleMessage("송신"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("서버"),
    "iperfServerListening": m54,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("서버가 실행 중이 아닙니다"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "시작하면 다른 기기에서 QR 코드를 스캔하거나 이 기기의 주소를 입력해 연결할 수 있습니다",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("서버 시작"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("서버 중지"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "서버는 이 페이지가 열려 있을 때만 실행되며 나가면 자동으로 중지됩니다. 실행 중에는 화면이 꺼지지 않습니다.",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("테스트 시작"),
    "iperfStreams": m55,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 도구"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "LAN 내 기기 간 대역폭을 측정합니다 (공식 iperf3 호환)",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("처리량"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("전송량"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP 포트가 사용 중이어서 TCP 테스트만 가능합니다.",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("클라이언트 연결 대기 중"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("활성화 시 IPv6 트래픽 수신 허용"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("IPv6 인바운드 허용"),
    "isp": MessageLookupByLibrary.simpleMessage("통신사"),
    "itemPerLineCommaTip": MessageLookupByLibrary.simpleMessage(
      "한 줄에 하나씩, 쉼표로도 구분 가능",
    ),
    "itemPerLineTip": MessageLookupByLibrary.simpleMessage("한 줄에 하나씩"),
    "itemsCount": m56,
    "joinGroups": MessageLookupByLibrary.simpleMessage("프록시 그룹에 추가"),
    "just": MessageLookupByLibrary.simpleMessage("방금 전"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP Keep-Alive 간격",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("Dock에 고정"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage("Dock에 앱 아이콘 유지"),
    "key": MessageLookupByLibrary.simpleMessage("키"),
    "keywordMultiple": MessageLookupByLibrary.simpleMessage("키워드 여러 개"),
    "keywordSingle": MessageLookupByLibrary.simpleMessage("키워드 하나"),
    "keywords": MessageLookupByLibrary.simpleMessage("키워드"),
    "lanFirewallTip": MessageLookupByLibrary.simpleMessage(
      "시스템 방화벽에서 허용하기 전에는 LAN 기기가 Bettbox 코어에 연결할 수 없습니다. 로컬 서브넷 기기만 허용하는 방화벽 규칙을 추가할까요? 관리자 승인이 필요합니다.",
    ),
    "lanSharing": MessageLookupByLibrary.simpleMessage("LAN 공유"),
    "landingNode": MessageLookupByLibrary.simpleMessage("랜딩 노드"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 전치 프록시를 거쳐 연결되며 선택한 프록시 그룹에 추가됩니다",
    ),
    "language": MessageLookupByLibrary.simpleMessage("언어"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "큰 규칙 세트는 더 많은 메모리를 사용합니다",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage("마지막 수정"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("마지막 생성"),
    "layout": MessageLookupByLibrary.simpleMessage("레이아웃"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("좌클릭"),
    "light": MessageLookupByLibrary.simpleMessage("라이트"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("오리지널만"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("자동 줄바꿈"),
    "list": MessageLookupByLibrary.simpleMessage("목록"),
    "listen": MessageLookupByLibrary.simpleMessage("수신"),
    "local": MessageLookupByLibrary.simpleMessage("로컬"),
    "localAutoGroup": MessageLookupByLibrary.simpleMessage("자동 선택"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("로컬 파일로 데이터 백업"),
    "localFile": MessageLookupByLibrary.simpleMessage("로컬 파일"),
    "localNetworkPermissionTip": MessageLookupByLibrary.simpleMessage(
      "LAN 허용에는 \'로컬 네트워크\' 권한이 필요합니다. 시스템 설정에서 Bettbox에 허용해 주세요.",
    ),
    "localNodeDesc": MessageLookupByLibrary.simpleMessage(
      "직접 연결되며 이 프로필의 그룹에 자동으로 추가됩니다",
    ),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("평균 지연"),
    "localPingBytes": m57,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("포트 닫힘"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("횟수"),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping 완료"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "이 시스템에서는 ICMP를 보낼 수 없습니다. TCP 또는 UDP Ping을 사용하세요",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Ping 패킷을 보낼 수 없습니다",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "도메인을 확인할 수 없습니다",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage("전송 실패"),
    "localPingFrom": m58,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("게이트웨이"),
    "localPingListLimit": m59,
    "localPingMax": MessageLookupByLibrary.simpleMessage("최대"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("최소"),
    "localPingReady": MessageLookupByLibrary.simpleMessage("대상을 선택해 시작하세요"),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("받음"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("확인 중"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping 결과"),
    "localPingRttSummary": m60,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("Ping 중"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("보냄"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("패킷 크기"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("Ping 시작"),
    "localPingStats": m61,
    "localPingSummary": m62,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage("도메인 또는 IP 주소"),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping은 연결 수립 시간을 측정합니다. 연결이 거부되어도 호스트에는 도달한 것입니다",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage("요청 시간 초과"),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "포트 53은 DNS 쿼리를 보내 응답을 기다립니다. 다른 포트는 대부분 응답하지 않으므로 시간 초과가 곧 연결 불가를 뜻하지는 않습니다",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage(
      "대상에 도달할 수 없음",
    ),
    "localProfile": MessageLookupByLibrary.simpleMessage("내 프로필"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("파일에서 데이터 복구"),
    "localSelectGroup": MessageLookupByLibrary.simpleMessage("노드 선택"),
    "locate": MessageLookupByLibrary.simpleMessage("위치"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("노드 고정"),
    "log": MessageLookupByLibrary.simpleMessage("로그"),
    "logAiSearch": MessageLookupByLibrary.simpleMessage("AI 검색"),
    "logLevel": MessageLookupByLibrary.simpleMessage("로그 수준"),
    "logLevelDebugHint": m63,
    "logcat": MessageLookupByLibrary.simpleMessage("로그 캡처"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("활성화 시 로그 진입점 표시"),
    "logs": MessageLookupByLibrary.simpleMessage("로그"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("캡처된 로그 기록 보기"),
    "logsTest": MessageLookupByLibrary.simpleMessage("로그 테스트"),
    "lookupDnsGuide": MessageLookupByLibrary.simpleMessage(
      "DNS는 도메인을 IP 주소로 바꿔 줍니다. 확인 방식과 레코드 유형을 고른 뒤 조회하세요. \"비교\"를 켜면 여러 DNS의 결과를 함께 볼 수 있습니다",
    ),
    "lookupDnsGuideTitle": MessageLookupByLibrary.simpleMessage("DNS 확인 결과 조회"),
    "lookupDnsHelp": MessageLookupByLibrary.simpleMessage(
      "DNS는 도메인을 IP 주소로 바꿔 주며, DNS마다 결과가 다를 수 있습니다",
    ),
    "lookupHelpAddress": MessageLookupByLibrary.simpleMessage(
      "도메인에 해당하는 IPv4 / IPv6 주소입니다",
    ),
    "lookupHelpAsn": MessageLookupByLibrary.simpleMessage(
      "네트워크 번호로, 이 IP가 어느 기관에 속하는지 알 수 있습니다",
    ),
    "lookupHelpBundle": MessageLookupByLibrary.simpleMessage(
      "내장 규칙 묶음 안의 규칙 세트 경로입니다. 설정을 작성할 때 그대로 입력할 수 있습니다",
    ),
    "lookupHelpChain": MessageLookupByLibrary.simpleMessage(
      "프록시 그룹에서 실제 노드까지 차례로 거치는 각 단계입니다",
    ),
    "lookupHelpCname": MessageLookupByLibrary.simpleMessage(
      "도메인의 별칭으로, 다른 도메인을 가리킨다는 뜻입니다",
    ),
    "lookupHelpCustom": MessageLookupByLibrary.simpleMessage(
      "직접 지정한 DNS 서버로 확인합니다",
    ),
    "lookupHelpDomesticIp": MessageLookupByLibrary.simpleMessage(
      "중국 본토 웹사이트에 보이는 IP입니다",
    ),
    "lookupHelpFollow": MessageLookupByLibrary.simpleMessage(
      "현재 설정의 DNS 설정으로 확인합니다. 먼저 프록시를 시작해야 합니다",
    ),
    "lookupHelpGeoip": MessageLookupByLibrary.simpleMessage(
      "IP 대역을 모은 규칙 세트입니다. 예를 들어 telegram에는 Telegram 서버 IP가 들어 있습니다",
    ),
    "lookupHelpGeosite": MessageLookupByLibrary.simpleMessage(
      "도메인을 모은 규칙 세트입니다. 예를 들어 youtube에는 YouTube 관련 도메인이 들어 있습니다",
    ),
    "lookupHelpLocal": MessageLookupByLibrary.simpleMessage(
      "로컬 네트워크에서 이 기기가 사용하는 IP입니다",
    ),
    "lookupHelpMatch": MessageLookupByLibrary.simpleMessage(
      "규칙은 위에서 아래로 차례로 확인하며, 일치하면 더 이상 대조하지 않습니다",
    ),
    "lookupHelpNodeIp": MessageLookupByLibrary.simpleMessage(
      "프록시를 통해 접속할 때 웹사이트에 보이는 IP입니다",
    ),
    "lookupHelpOutbound": MessageLookupByLibrary.simpleMessage(
      "이 사이트가 최종적으로 사용하는 노드입니다. \"직접 연결\"은 프록시를 거치지 않는다는 뜻입니다",
    ),
    "lookupHelpPort": MessageLookupByLibrary.simpleMessage(
      "일부 규칙은 프로토콜과 포트를 구분합니다. 일반 웹사이트는 TCP 443을 사용하면 됩니다",
    ),
    "lookupHelpReferenced": MessageLookupByLibrary.simpleMessage(
      "현재 설정에서 이미 참조 중인 규칙 세트입니다",
    ),
    "lookupHelpResolve": MessageLookupByLibrary.simpleMessage(
      "IP로 판단하는 규칙을 만났을 때만 도메인을 IP로 확인합니다",
    ),
    "lookupHelpRisk": MessageLookupByLibrary.simpleMessage(
      "방패 아이콘을 탭하면 이 IP가 프록시나 위험한 IP로 표시되었는지 확인할 수 있습니다",
    ),
    "lookupHelpSystem": MessageLookupByLibrary.simpleMessage(
      "이 기기에 설정된 DNS로 확인합니다",
    ),
    "lookupHelpTap": MessageLookupByLibrary.simpleMessage("결과 탭하기"),
    "lookupHelpTapDesc": MessageLookupByLibrary.simpleMessage(
      "기본적으로 규칙 목록을 엽니다. 페이지 상단의 설정에서 링크 복사로 바꿀 수 있습니다",
    ),
    "lookupHelpTtl": MessageLookupByLibrary.simpleMessage(
      "결과를 캐시할 수 있는 시간(초)입니다",
    ),
    "lookupIpHelp": MessageLookupByLibrary.simpleMessage(
      "IP의 위치와 통신사를 조회합니다. 도메인은 먼저 IP로 확인한 뒤 조회하며, 비워 두면 내 IP를 보여 줍니다",
    ),
    "lookupMrsGuide": MessageLookupByLibrary.simpleMessage(
      "MRS는 Mihomo Rule Set의 약자로, 같은 종류의 사이트나 IP를 모아 둔 규칙 세트입니다. 도메인이나 IP를 입력하면 어떤 규칙 세트에 포함되는지 확인하고, 라우팅 규칙을 쓸 때 바로 참조할 수 있습니다",
    ),
    "lookupMrsGuideTitle": MessageLookupByLibrary.simpleMessage("포함된 규칙 세트 조회"),
    "lookupMrsHelp": MessageLookupByLibrary.simpleMessage(
      "MRS는 Mihomo Rule Set의 약자로, 규칙 세트를 뜻합니다. 같은 종류의 사이트나 IP를 한 파일로 묶어 규칙 하나로 전체를 매칭할 수 있습니다",
    ),
    "lookupRuleGuide": MessageLookupByLibrary.simpleMessage(
      "연결을 모의 실행해 현재 설정의 규칙을 차례로 대조하고, 이 사이트가 어떤 노드를 사용하는지와 어떤 규칙이 결정했는지 보여 줍니다. 모의 실행일 뿐 실제로 사이트에 접속하지 않습니다",
    ),
    "lookupRuleGuideTitle": MessageLookupByLibrary.simpleMessage("라우팅 결과 확인"),
    "lookupRuleHelp": MessageLookupByLibrary.simpleMessage(
      "연결을 모의 실행해 현재 설정의 규칙을 차례로 대조합니다. 실제로 사이트에 접속하지 않습니다",
    ),
    "loopback": MessageLookupByLibrary.simpleMessage("루프백 해제 도구"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("UWP 앱 루프백 제한 해제"),
    "loose": MessageLookupByLibrary.simpleMessage("여유있게"),
    "managedMode": MessageLookupByLibrary.simpleMessage("관리 모드"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "내장 스크립트로 프록시 그룹과 규칙을 생성합니다",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "전치 프록시가 없으면 일반 노드로 사용됩니다.",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage("기본 옵션"),
    "managedOptionsDesc": m64,
    "manualInput": MessageLookupByLibrary.simpleMessage("수동 입력"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("IP 다시 가져오기"),
    "matchRuleTip": MessageLookupByLibrary.simpleMessage(
      "MATCH가 포함되어 있어 이후 규칙은 적용되지 않습니다",
    ),
    "maximize": MessageLookupByLibrary.simpleMessage("최대화"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("모든 노드"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "DIRECT를 제외한 모든 노드",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("검사"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage("검사할 노드가 없습니다"),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage("검사 범위 선택"),
    "mediaBatchSummary": m65,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("노드 일괄 검사"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("연결성 테스트"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "기본적으로 컬러 아이콘 표시",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage("연결성 테스트 상세"),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("표시 설정"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "IP 상세 정보 더 보기",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("기타 설정"),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "더 많은 스트리밍 잠금 해제 항목",
    ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "위젯에 최대 3개 항목 고정",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "현재 카테고리를 기반으로 부분 새로고침",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "노드 변경 시 자동 새로고침",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "최대 3개 항목까지 선택할 수 있습니다",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("잠금 해제됨"),
    "medianDelay": MessageLookupByLibrary.simpleMessage("중앙값"),
    "medianValue": m66,
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage(
      "메모리가 이미 최적 상태입니다",
    ),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("메모리 및 런타임"),
    "memoryFreed": m67,
    "memoryInfo": MessageLookupByLibrary.simpleMessage("메모리 정보"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "표시되는 메모리 값은 코어 동적 힙 점유량이며, 전체 앱 메모리 통계가 아닙니다 (참고용).",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("구독 병합"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "여러 구독을 병합하여 라우팅 설정을 통합 관리합니다",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "병합하려면 프로필이 2개 이상 필요합니다",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("병합됨"),
    "mergedSubscriptionName": m68,
    "messageTest": MessageLookupByLibrary.simpleMessage("메시지 테스트"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("테스트 메시지입니다."),
    "min": MessageLookupByLibrary.simpleMessage("최소"),
    "minimize": MessageLookupByLibrary.simpleMessage("최소화"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("종료 시 최소화"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("기본 창 닫기 동작 변경"),
    "minutes": m69,
    "mixedPort": MessageLookupByLibrary.simpleMessage("혼합 포트 (Mixed)"),
    "mixedRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "한 줄에 규칙 하나, 앱, 도메인, IP, 포트 등을 섞을 수 있음",
    ),
    "mixedRuleSetWarning": MessageLookupByLibrary.simpleMessage(
      "IP를 섞으면 도메인 우선 분기 순서가 깨지므로 권장하지 않음",
    ),
    "mixedRules": MessageLookupByLibrary.simpleMessage("혼합 규칙"),
    "mode": MessageLookupByLibrary.simpleMessage("모드"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("모노크롬"),
    "months": m70,
    "more": MessageLookupByLibrary.simpleMessage("더보기"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("상세 IP 정보"),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("URL 복사"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage(
      "내장 BundleMRS를 찾을 수 없습니다",
    ),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("일치하는 규칙 집합이 없습니다"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "규칙 집합을 불러오지 못했습니다",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("사용 중"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage("DNS 규칙으로 도메인 확인"),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 도메인을 현재 DNS 설정으로 IP로 확인한 뒤 해당 IP도 매칭합니다",
    ),
    "mrsRules": m71,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("탭 동작"),
    "mrsVia": m72,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("규칙 목록 보기"),
    "name": MessageLookupByLibrary.simpleMessage("이름"),
    "nameSort": MessageLookupByLibrary.simpleMessage("이름순 정렬"),
    "nameserver": MessageLookupByLibrary.simpleMessage("네임서버"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("도메인 이름 해석"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("네임서버 정책"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "특정 도메인용 DNS 정책 지정",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("결과 복사"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "STUN 응답이 없습니다. 방화벽, ISP 또는 아웃바운드가 UDP를 차단했을 수 있습니다.",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "대부분의 P2P와 온라인 게임은 정상적으로 사용할 수 있습니다. 이 서버로는 NAT1–3 중 정확히 어느 유형인지 구분할 수 없으니 다른 서버로 다시 측정해 보세요.",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: 모든 외부 호스트가 접속할 수 있어 P2P, 게임, 음성 통화에 가장 좋습니다.",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "NAT가 없어 외부에서 직접 접속할 수 있으며 P2P와 게임에 최적입니다.",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: 연락한 주소와 포트만 응답할 수 있어 일부 P2P와 게임은 중계가 필요할 수 있습니다.",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: 먼저 연락한 주소만 응답할 수 있으며 대부분의 P2P와 게임이 잘 동작합니다.",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: 목적지마다 다른 포트가 매핑되어 P2P 직접 연결이 어렵고 보통 중계가 필요합니다.",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "NAT 유형을 판단할 수 없습니다.",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "STUN 서버에 연결할 수 없습니다",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "선택한 아웃바운드는 UDP를 지원하지 않습니다",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("외부 IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("외부 포트"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("필터링 동작"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("로컬 IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("매핑 동작"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("주소 종속"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage("주소 및 포트 종속"),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage("목적지 종속"),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage("엔드포인트 독립"),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("바인딩"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("필터링"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("매핑"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("포트 유지"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("유지"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "프록시를 통하면 결과는 로컬 네트워크가 아니라 아웃바운드 노드 쪽 NAT를 나타냅니다.",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("무작위"),
    "natReady": MessageLookupByLibrary.simpleMessage("아래 버튼을 눌러 시작하세요"),
    "natResult": MessageLookupByLibrary.simpleMessage("감지 결과"),
    "natRetest": MessageLookupByLibrary.simpleMessage("다시 감지"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN 서버"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("사용자 지정 서버"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "호스트:포트 (예: stun.example.com:3478)",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "올바른 호스트:포트를 입력하세요",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("감지 시작"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT 감지"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "NAT 유형, 외부 주소 및 UDP 연결 확인",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT 유형"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP 차단됨"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("콘 NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("풀 콘 NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("공인 연결"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "포트 제한 콘 NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage("제한 콘 NAT"),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("대칭형 NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("알 수 없음"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("모션 피드백"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "더 많은 애니메이션과 햅틱 피드백 활성화",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("연결"),
    "navTools": MessageLookupByLibrary.simpleMessage("도구"),
    "network": MessageLookupByLibrary.simpleMessage("네트워크"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("네트워크 관련 설정 변경"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("네트워크 진단"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "네트워크 오류가 발생했습니다. 나중에 다시 시도해 주세요",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("네트워크 복구"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 네트워크 상태 아이콘 문제 복구",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("네트워크 인터페이스"),
    "networkLookup": MessageLookupByLibrary.simpleMessage("네트워크 조회"),
    "networkLookupDesc": MessageLookupByLibrary.simpleMessage(
      "도메인·IP의 규칙, DNS, 규칙 세트, 위치 조회",
    ),
    "networkMatch": MessageLookupByLibrary.simpleMessage("네트워크 일치"),
    "networkMatchCellular": MessageLookupByLibrary.simpleMessage(
      "모바일 데이터(Android 전용)",
    ),
    "networkMatchCidr": MessageLookupByLibrary.simpleMessage("기기의 내부 IP 대역"),
    "networkMatchExampleDesc": MessageLookupByLibrary.simpleMessage(
      "기기 IP가 192.168.10.0/24 대역에 있거나 게이트웨이가 192.168.60.1이면 프록시를 중지합니다",
    ),
    "networkMatchGateway": MessageLookupByLibrary.simpleMessage("게이트웨이 IP"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "IP, CIDR 또는 Gateway:IP/CIDR 입력",
    ),
    "networkMatchIp": MessageLookupByLibrary.simpleMessage("기기의 내부 IP"),
    "networkMatchRule": MessageLookupByLibrary.simpleMessage(
      "여러 항목은 쉼표로 구분하며 최대 5개까지 입력할 수 있습니다. 하나라도 일치하면 중지합니다. Gateway와 Cellular는 대소문자를 구분하지 않습니다",
    ),
    "networkMatchTip": MessageLookupByLibrary.simpleMessage(
      "일치하는 네트워크에 연결되면 프록시를 중지하고 벗어나면 자동으로 다시 시작합니다. 라우터 등에 이미 프록시가 있는 환경에 적합합니다",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("네트워크 속도"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("속도 알림"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "알림 표시줄에 속도 및 구독 정보 표시",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("네트워크 유형"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("뉴트럴"),
    "newLogsCount": m73,
    "noAnimation": MessageLookupByLibrary.simpleMessage("기본값"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "백업 파일을 찾을 수 없습니다",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("데이터가 없습니다"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("단축키 없음"),
    "noIcon": MessageLookupByLibrary.simpleMessage("아이콘 없음"),
    "noInfo": MessageLookupByLibrary.simpleMessage("정보 없음"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("조건에 맞는 로그가 없습니다"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("추가 정보가 없습니다"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("네트워크 없음"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("네트워크 미사용 앱"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("접두사 없음"),
    "noProxy": MessageLookupByLibrary.simpleMessage("프록시 없음"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "프로필을 생성하거나 유효한 프로필을 추가하세요",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("IP 미해석"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("상태를 가져올 수 없습니다"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("사용량 통계 없음"),
    "node": MessageLookupByLibrary.simpleMessage("노드"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "공유 링크, Base64, YAML 조각 지원",
    ),
    "nodeDns": MessageLookupByLibrary.simpleMessage("노드 사설 DNS"),
    "nodeDnsDesc": MessageLookupByLibrary.simpleMessage("프로필의 사설 DNS 확인 정책 유지"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("노드 제외"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "지정한 키워드와 일치하는 노드 제외",
    ),
    "nodeExclusionExample": MessageLookupByLibrary.simpleMessage("잔여|만료|剩余|到期"),
    "nodeExclusionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "구독에서 트래픽과 만료일을 표시하는 데 쓰는 노드를 제거합니다",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|홍콩|🇭🇰",
    ),
    "nodeExclusionRule": MessageLookupByLibrary.simpleMessage(
      "여러 키워드는 쉼표가 아닌 | 로 구분하며 정규식도 사용할 수 있습니다. 대소문자를 구분하므로 HK는 hk와 일치하지 않습니다",
    ),
    "nodeExclusionTip": MessageLookupByLibrary.simpleMessage(
      "이름에 키워드가 포함된 노드를 모든 프로필에서 숨깁니다",
    ),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage("파일에서 노드 읽기"),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage(
      "유효한 노드를 찾을 수 없습니다",
    ),
    "nodeImportFullConfig": MessageLookupByLibrary.simpleMessage(
      "표준 공유 링크 또는 YAML로 가져오세요",
    ),
    "nodeImportInnerFormat": MessageLookupByLibrary.simpleMessage(
      "표준 URI 공유 링크로 가져오세요",
    ),
    "nodeImportSkipped": m74,
    "nodeImportSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "일반 구독 링크는 프로필 페이지에서 가져오세요",
    ),
    "nodeImportUnsupportedScheme": m75,
    "nodeImportUnsupportedTransport": m76,
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "공유 링크, Base64, YAML 지원",
    ),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("노드 접두사"),
    "nodePrefixValue": m77,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage("노드 공유 QR 코드 스캔"),
    "nodeRole": MessageLookupByLibrary.simpleMessage("노드 용도"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("노드 공유(URI)"),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("사용 불가"),
    "nodesAdded": m78,
    "nodesSort": MessageLookupByLibrary.simpleMessage("노드 정렬"),
    "nonManagedRuleTip": MessageLookupByLibrary.simpleMessage(
      "규칙이 추가되었습니다 (현재 프로필에만 적용)",
    ),
    "none": MessageLookupByLibrary.simpleMessage("없음"),
    "normalRange": MessageLookupByLibrary.simpleMessage("정상"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("권장하지 않음"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "현재 프록시 그룹은 선택할 수 없습니다",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("잠김"),
    "notification": MessageLookupByLibrary.simpleMessage("알림"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("높은 우선순위"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "포그라운드 높은 우선순위 알림 설정",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "높은 우선순위 알림은 일부 커스텀 OS에서 백그라운드 코어 유지 문제를 완화할 수 있습니다. 현재 VPN 서비스가 정상 작동 중이라면 비활성화를 유지하는 것이 좋습니다. 활성화하시겠습니까?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화 서비스 사용"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("업데이트 간격"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("포트"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("서버"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("상태"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화 서비스 활성화"),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "노드가 없습니다. 먼저 노드를 추가하세요",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "프로필이 없습니다. 프로필을 추가해주세요",
    ),
    "nullTip": m79,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage("UDP 연결이 없습니다"),
    "numberRangeInvalid": m80,
    "numberTip": m81,
    "oneColumn": MessageLookupByLibrary.simpleMessage("1열"),
    "onePerLineTip": MessageLookupByLibrary.simpleMessage(
      "한 줄에 하나씩, 전체 규칙 붙여넣기도 가능",
    ),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("온라인 패널"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("아이콘만"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("제3자 앱만"),
    "onlyShow": m82,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("프록시 트래픽만 집계"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "프록시를 통과하는 트래픽만 계산",
    ),
    "openDashboard": m83,
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("게이트웨이 열기"),
    "openSettings": MessageLookupByLibrary.simpleMessage("설정 열기"),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("소속 / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("옵션"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage("조직 / 도메인"),
    "other": MessageLookupByLibrary.simpleMessage("기타"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("향상된 도구"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("향상된 도구 설정 수정"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("아웃바운드 모드"),
    "overlayAddRoutingRules": MessageLookupByLibrary.simpleMessage("라우팅 규칙 추가"),
    "overlayAutoConnect": MessageLookupByLibrary.simpleMessage("시작 후 바로 연결"),
    "overlayAutoConnectDesc": MessageLookupByLibrary.simpleMessage(
      "프록시 시작 또는 설정 다시 로드 후 바로 네트워크에 참여",
    ),
    "overlayCommentEasytierDhcp": MessageLookupByLibrary.simpleMessage(
      "IPv4 주소 자동 할당 또는 ipv4로 직접 지정",
    ),
    "overlayCommentEasytierNetwork": MessageLookupByLibrary.simpleMessage(
      "필수. 다른 기기와 동일한 네트워크 이름과 시크릿",
    ),
    "overlayCommentEasytierPeers": MessageLookupByLibrary.simpleMessage(
      "진입 피어, 직접 구축한 서버 주소로 변경 가능",
    ),
    "overlayCommentHostname": MessageLookupByLibrary.simpleMessage(
      "네트워크에 표시되는 기기 이름",
    ),
    "overlayCommentTailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "다른 기기가 알린 서브넷 라우트 수락",
    ),
    "overlayCommentTailscaleAuthKey": MessageLookupByLibrary.simpleMessage(
      "선택 사항. 비워 두고 저장한 뒤 상태 카드에서 로그인",
    ),
    "overlayCommentZerotierNetwork": MessageLookupByLibrary.simpleMessage(
      "필수. ZeroTier 콘솔에서 16자리 네트워크 ID를 복사해 입력",
    ),
    "overlayConnect": MessageLookupByLibrary.simpleMessage("연결"),
    "overlayConnected": MessageLookupByLibrary.simpleMessage("연결됨"),
    "overlayDevice": MessageLookupByLibrary.simpleMessage("이 기기"),
    "overlayError": MessageLookupByLibrary.simpleMessage("오류"),
    "overlayHelp": MessageLookupByLibrary.simpleMessage("사용 안내"),
    "overlayHelpEasytier1": MessageLookupByLibrary.simpleMessage(
      "다른 기기와 동일한 network-name, network-secret, peers를 입력해 저장한 뒤 \'네트워크 상태\'에서 \'연결\'을 누르세요",
    ),
    "overlayHelpEasytier2": MessageLookupByLibrary.simpleMessage(
      "웹 로그인이나 승인 없이 연결되면 이 기기의 IP와 피어가 표시됩니다",
    ),
    "overlayHelpEasytier3": MessageLookupByLibrary.simpleMessage(
      "\'라우팅 규칙 추가\'를 눌러 네트워크 대역을 이 노드로 지정하세요(IPv4만 지원)",
    ),
    "overlayHelpTailscale1": MessageLookupByLibrary.simpleMessage(
      "저장 후 \'네트워크 상태\'에서 \'연결\'을 누르세요(auth-key는 비워 두고 저장 가능)",
    ),
    "overlayHelpTailscale2": MessageLookupByLibrary.simpleMessage(
      "\'로그인\'을 눌러 브라우저에서 인증하세요. 기기 승인이 켜져 있다면 관리 콘솔에서 승인해야 합니다",
    ),
    "overlayHelpTailscale3": MessageLookupByLibrary.simpleMessage(
      "연결되면 \'라우팅 규칙 추가\'를 눌러 Tailnet 대역을 이 노드로 지정하세요",
    ),
    "overlayHelpTitle": m84,
    "overlayHelpZerotier1": MessageLookupByLibrary.simpleMessage(
      "16자리 네트워크 ID를 입력해 저장한 뒤 \'네트워크 상태\'에서 \'연결\'을 누르세요",
    ),
    "overlayHelpZerotier2": MessageLookupByLibrary.simpleMessage(
      "비공개 네트워크는 ZeroTier 콘솔에서 표시된 기기 ID를 승인해야 합니다",
    ),
    "overlayHelpZerotier3": MessageLookupByLibrary.simpleMessage(
      "승인 후 연결되면 \'라우팅 규칙 추가\'를 눌러 네트워크 대역을 이 노드로 지정하세요",
    ),
    "overlayIdle": MessageLookupByLibrary.simpleMessage(
      "시작되지 않음, 처음 사용할 때 자동 연결",
    ),
    "overlayLogin": MessageLookupByLibrary.simpleMessage("로그인"),
    "overlayNeedsApproval": MessageLookupByLibrary.simpleMessage("관리자 승인 대기 중"),
    "overlayNeedsLogin": MessageLookupByLibrary.simpleMessage("로그인 필요"),
    "overlayOffline": MessageLookupByLibrary.simpleMessage("오프라인"),
    "overlayOnline": MessageLookupByLibrary.simpleMessage("온라인"),
    "overlayPeers": MessageLookupByLibrary.simpleMessage("피어"),
    "overlayRelay": MessageLookupByLibrary.simpleMessage("릴레이"),
    "overlayRoutes": MessageLookupByLibrary.simpleMessage("네트워크 대역"),
    "overlayRoutingTip": MessageLookupByLibrary.simpleMessage(
      "이 네트워크의 기기에 접근하려면 해당 주소를 이 노드로 보내는 규칙을 추가하세요",
    ),
    "overlayRulesExist": MessageLookupByLibrary.simpleMessage(
      "라우팅 규칙이 이미 존재합니다",
    ),
    "overlayStarting": MessageLookupByLibrary.simpleMessage("연결 중"),
    "overlayStatus": MessageLookupByLibrary.simpleMessage("네트워크 상태"),
    "overlayUnloaded": MessageLookupByLibrary.simpleMessage(
      "로드되지 않음, 저장 및 주입 후 적용",
    ),
    "overlayUnsupported": MessageLookupByLibrary.simpleMessage(
      "Standard 버전에서만 지원됩니다",
    ),
    "override": MessageLookupByLibrary.simpleMessage("오버라이드"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("프록시 관련 설정 오버라이드"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("대상 주소 덮어쓰기"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "스니핑 결과로 대상 주소 대체",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNS 오버라이드"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 DNS 설정을 덮어씁니다",
    ),
    "overrideDnsInactive": MessageLookupByLibrary.simpleMessage(
      "관리 모드 또는 오버라이드 스크립트가 켜져 있으면 자체 DNS를 사용하며 아래 덮어쓰기 옵션은 적용되지 않습니다",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "실험적 기능 오버라이드",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 실험적 설정을 덮어씁니다",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("NTP 오버라이드"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 NTP 설정을 덮어씁니다",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("스니퍼 오버라이드"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 스니퍼 설정을 덮어씁니다",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("테스트 URL 덮어쓰기"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("터널 오버라이드"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 터널 설정을 덮어씁니다",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "권한이 거부되었습니다. 앱 목록에 접근할 수 없습니다.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "설치된 앱 목록을 확인하려면 권한이 필요합니다. 허용하시겠습니까?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("팔레트"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("순수 IP 연결 분석"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("순수 IP 연결 분석"),
    "password": MessageLookupByLibrary.simpleMessage("비밀번호"),
    "paste": MessageLookupByLibrary.simpleMessage("붙여넣기"),
    "phosphorIcons": MessageLookupByLibrary.simpleMessage("Phosphor 아이콘"),
    "phosphorIconsDesc": MessageLookupByLibrary.simpleMessage(
      "모던하고 심플한 Phosphor 아이콘 사용",
    ),
    "pianoWave": MessageLookupByLibrary.simpleMessage("피아노 웨이브"),
    "pick": MessageLookupByLibrary.simpleMessage("선택"),
    "pin": MessageLookupByLibrary.simpleMessage("고정"),
    "pingTrace": MessageLookupByLibrary.simpleMessage("Ping 및 추적"),
    "pingTraceDesc": MessageLookupByLibrary.simpleMessage(
      "지연, 손실, 홉별 경로를 직접 측정",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("WebDAV를 연결해 주세요"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "먼저 시스템 프록시를 꺼주세요",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "먼저 TUN 모드를 꺼주세요",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "스크립트 이름을 입력하세요",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "관리자 비밀번호를 입력하세요",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("파일을 업로드해 주세요"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "유효한 QR 코드 이미지를 업로드해 주세요",
    ),
    "port": MessageLookupByLibrary.simpleMessage("포트"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "중복되지 않는 포트를 입력하세요",
    ),
    "portInUse": m85,
    "portTip": m86,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("흐르는 모래시계"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage("정밀 모래시계"),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("전원 스위치"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("DoH에서 HTTP/3 우선 사용"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("키를 누르세요"),
    "preview": MessageLookupByLibrary.simpleMessage("미리보기"),
    "privacyDesc": MessageLookupByLibrary.simpleMessage(
      "Bettbox는 개인 데이터를 수집하지 않으며, 모든 데이터는 기기에 저장됩니다. 접속할 수 있는 타사 서비스는 다음과 같습니다",
    ),
    "privacyNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "공개된 무료 타사 API로 현재 IP의 위치와 상세 정보를 조회합니다(서비스는 바뀔 수 있으며 실제 요청을 기준으로 합니다)\n끄는 방법: 홈 메뉴 → 편집에서 \"네트워크 진단\"을 제거하세요",
    ),
    "privacyTitle": MessageLookupByLibrary.simpleMessage("개인정보 안내"),
    "privacyUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "공식 GitHub 오픈 소스 저장소를 사용하며, 서비스가 시작된 후에만 확인합니다. 강제 업데이트는 없습니다",
    ),
    "privateIp": MessageLookupByLibrary.simpleMessage("사설 / LAN IP 주소"),
    "process": MessageLookupByLibrary.simpleMessage("프로세스"),
    "processPath": MessageLookupByLibrary.simpleMessage("프로세스 경로"),
    "profile": MessageLookupByLibrary.simpleMessage("프로필"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("프로필 및 규칙"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("올바른 시간 형식을 입력하세요"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("업데이트 간격을 입력하세요"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "프로필이 수정되었습니다. 자동 업데이트를 끄시겠습니까?",
    ),
    "profileImportFailed": m87,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "프로필 이름을 입력하세요",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "프로필 구문 분석 오류",
    ),
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage("네트워크 구성 전환"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "유효한 URL을 입력하세요",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "프로필 URL을 입력하세요",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("프로필"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("프로필 정렬"),
    "progress": MessageLookupByLibrary.simpleMessage("프로세스"),
    "project": MessageLookupByLibrary.simpleMessage("프로젝트"),
    "providers": MessageLookupByLibrary.simpleMessage("프로바이더"),
    "providersCount": m88,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("시 / 도 / 도시"),
    "proxies": MessageLookupByLibrary.simpleMessage("프록시"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("프록시 노드"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("프록시 설정"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("프록시 체인"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("프록시 그룹"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("프록시 그룹"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("프록시용 네임서버"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "프록시 노드 도메인 해석",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("프록시 포트"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("Clash 수신 포트 설정"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("프록시 프로바이더"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("프록시 세트"),
    "pulse": MessageLookupByLibrary.simpleMessage("펄스"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("펄싱 그리드"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("펌핑 하트"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR 코드"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("구독 또는 노드 QR 코드 스캔"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("QUIC ECN 비활성화"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC ECN 비활성화",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("QUIC GSO 비활성화"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC GSO 비활성화",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUIC 포트 스니핑"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("빠른 응답"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 또는 노드 변경 시 기존 연결 즉시 끊기",
    ),
    "quickScore": MessageLookupByLibrary.simpleMessage("빠른 평가"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("레인보우"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("실시간 속도"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("회수 가능"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage("지연 기록 저장"),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "측정 결과를 로컬에 저장해 건강도를 계산하며 최대 7일 보관. 끄면 모든 기록 삭제",
    ),
    "recoveredProfiles": m89,
    "recoveredProfilesNoUrl": MessageLookupByLibrary.simpleMessage(
      "백업에 프로필 URL이 포함되어 있지 않습니다. 자동 업데이트하려면 프로필을 편집해 URL을 추가하세요",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("복구"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("모든 데이터 복구"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "현재 비밀번호로 복호화하여 복구했습니다",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("프로필만 복구"),
    "recoverySkipInvalidProfiles": MessageLookupByLibrary.simpleMessage(
      "다음 프로필이 검증에 실패했습니다. 확인하면 이 프로필을 건너뛰고 나머지를 복구합니다:",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("복구 전략"),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "기존 항목 유지 및 ID 기준 백업 병합",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "기존 항목을 지우고 백업으로 전체 대체",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("호환"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("덮어쓰기"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("복구 성공"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir 포트"),
    "redo": MessageLookupByLibrary.simpleMessage("다시 실행"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("앱 목록 새로고침"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "앱 목록을 새로고치시겠습니까?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("정규식"),
    "regenerate": MessageLookupByLibrary.simpleMessage("다시 생성"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage("정규식 형식이 잘못되었습니다"),
    "regionExample": MessageLookupByLibrary.simpleMessage("튀르키예|Turkey|🇹🇷"),
    "regionExampleDesc": MessageLookupByLibrary.simpleMessage(
      "\"튀르키예 01\"과 \"Turkey 02\" 모두 튀르키예로 분류됩니다",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("지역 그룹"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "일치하는 노드가 없는 지역은 그룹을 만들지 않으며, 어느 지역에도 해당하지 않는 노드는 「其他节点」(기타 노드)로 분류됩니다",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("지역 이름"),
    "regionRule": MessageLookupByLibrary.simpleMessage(
      "여러 키워드는 쉼표가 아닌 | 로 구분하며 정규식도 사용할 수 있습니다. 대소문자는 구분하지 않습니다",
    ),
    "regionTip": MessageLookupByLibrary.simpleMessage(
      "이름에 키워드가 하나라도 포함된 노드는 이 지역으로 분류됩니다",
    ),
    "registerWarp": MessageLookupByLibrary.simpleMessage("WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "Cloudflare WireGuard 랜딩 노드 생성",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage("WARP 등록 실패"),
    "registerWarpTip": m90,
    "regularNode": MessageLookupByLibrary.simpleMessage("일반 노드"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "직접 연결되며 선택한 프록시 그룹에 추가됩니다",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("차단"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("남은 데이터"),
    "remote": MessageLookupByLibrary.simpleMessage("원격"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("WebDAV로 데이터 백업"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("원격 목적지"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAV에서 데이터 복구",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("제거"),
    "rename": MessageLookupByLibrary.simpleMessage("이름 변경"),
    "replace": MessageLookupByLibrary.simpleMessage("바꾸기"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("모두 바꾸기"),
    "request": MessageLookupByLibrary.simpleMessage("요청"),
    "reset": MessageLookupByLibrary.simpleMessage("초기화"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("아이콘 캐시 초기화"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 아이콘 캐시를 초기화하시겠습니까? 앱이 원격 링크에서 자동으로 다시 가져오므로 안전한 작업입니다.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("정말 초기화하시겠습니까?"),
    "resources": MessageLookupByLibrary.simpleMessage("외부 리소스"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("외부 리소스 및 규칙 세트 보기"),
    "respectRules": MessageLookupByLibrary.simpleMessage("규칙 준수"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 연결 시 Rules 설정 적용",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("재시작"),
    "restartApp": MessageLookupByLibrary.simpleMessage("앱 재시작"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "코어를 수동으로 재시작하시겠습니까?",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("코어 재시작"),
    "restartTip": MessageLookupByLibrary.simpleMessage("TUN 재시작 후 적용됩니다"),
    "restore": MessageLookupByLibrary.simpleMessage("이전 크기로"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage("내장 버전으로 복원"),
    "retry": MessageLookupByLibrary.simpleMessage("재시도"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("우클릭"),
    "ring": MessageLookupByLibrary.simpleMessage("링"),
    "ripple": MessageLookupByLibrary.simpleMessage("물결 리플"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("단일 회전"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("로테이팅 플레인"),
    "routeAddCount": m91,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("개발 도구"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("금융·결제"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("게임"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("소셜·메신저"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("스트리밍"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("테크"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "이름에 쉼표나 줄바꿈을 포함할 수 없습니다",
    ),
    "routeRemoveCount": m92,
    "routeTarget": MessageLookupByLibrary.simpleMessage("기본 출구"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("프록시 체인"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage("확인한 규칙"),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS 확인"),
    "routeTraceDnsBy": m93,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage("대상이 IP이므로 확인 불필요"),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "매칭 중 IP 확인이 필요하지 않았습니다",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("최종 아웃바운드"),
    "routeTraceHostsHit": m94,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("대상"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "다이렉트 모드: 모든 트래픽 직접 연결",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "글로벌 모드: 모든 트래픽이 GLOBAL 사용",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "일치하는 규칙이 없어 DIRECT 사용",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("규칙 매칭"),
    "routeTraceRulesSummary": m95,
    "routeTraceRulesTotal": m96,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage("대상이 없어 건너뜀"),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage("PASS로 건너뜀"),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage("UDP 미지원으로 건너뜀"),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "프록시가 실행 중이 아니어서 경로를 추적할 수 없습니다",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("DNS 확인 실행"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage("처음 3000개만 표시"),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "이 아웃바운드는 UDP 미지원",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage("확인한 규칙 보기"),
    "rule": MessageLookupByLibrary.simpleMessage("규칙"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("규칙이 추가되었습니다"),
    "ruleCount": m97,
    "ruleCountIncluded": m98,
    "ruleHits": MessageLookupByLibrary.simpleMessage("규칙 적중"),
    "ruleLinesIgnored": m99,
    "ruleProviders": MessageLookupByLibrary.simpleMessage("규칙 프로바이더"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("규칙 세트"),
    "ruleScope": MessageLookupByLibrary.simpleMessage("적용 범위"),
    "ruleSets": MessageLookupByLibrary.simpleMessage("규칙 세트"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("그룹 순서"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("규칙 목적지"),
    "ruleTypeDesc": m100,
    "ruleTypeName": m101,
    "rulesCount": MessageLookupByLibrary.simpleMessage("라우팅 규칙"),
    "runTime": MessageLookupByLibrary.simpleMessage("실행 시간"),
    "runningMode": MessageLookupByLibrary.simpleMessage("실행 모드"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("런타임 설정"),
    "save": MessageLookupByLibrary.simpleMessage("저장"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("변경사항을 저장하시겠습니까?"),
    "saveImage": MessageLookupByLibrary.simpleMessage("이미지 저장"),
    "saveTip": MessageLookupByLibrary.simpleMessage("저장하시겠습니까?"),
    "scopeGlobal": MessageLookupByLibrary.simpleMessage("모든 프로필"),
    "scopeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "\'오버라이드 활성화\'와 관계없이 모든 프로필에 적용됩니다. MATCH는 현재 구독의 기본 출구를 따릅니다",
    ),
    "scopeManaged": MessageLookupByLibrary.simpleMessage("관리 프로필"),
    "scopeManagedDesc": MessageLookupByLibrary.simpleMessage(
      "관리 모드의 모든 프로필에 적용됩니다",
    ),
    "scopeProfile": MessageLookupByLibrary.simpleMessage("현재 프로필"),
    "scopeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "현재 프로필에만 적용되며 \'오버라이드 활성화\'를 켜야 합니다",
    ),
    "scoredCount": m102,
    "script": MessageLookupByLibrary.simpleMessage("오버라이드 스크립트"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "JavaScript 오버라이드 스크립트 설정",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("기타 설정"),
    "search": MessageLookupByLibrary.simpleMessage("검색"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("아이콘 검색"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("규칙 세트 검색"),
    "searchServices": MessageLookupByLibrary.simpleMessage("서비스 이름 검색"),
    "seconds": MessageLookupByLibrary.simpleMessage("초"),
    "secretCopied": MessageLookupByLibrary.simpleMessage("비밀번호가 클립보드에 복사되었습니다"),
    "selectAll": MessageLookupByLibrary.simpleMessage("전체 선택"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage("백업 버전 선택"),
    "selectIcon": MessageLookupByLibrary.simpleMessage("아이콘 선택"),
    "selected": MessageLookupByLibrary.simpleMessage("선택됨"),
    "selectedCountTitle": m103,
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage("HWID 전송"),
    "serviceReady": MessageLookupByLibrary.simpleMessage("서비스 준비 완료"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("서비스 실행 중"),
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "파일 capability를 부여할 수 없어 setuid로 대체했습니다",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap이 설치되어 있지 않아 setuid로 대체했습니다",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("설정"),
    "share": MessageLookupByLibrary.simpleMessage("공유"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("공유 주소"),
    "show": MessageLookupByLibrary.simpleMessage("표시"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("숨겨진 그룹 표시"),
    "showMenu": MessageLookupByLibrary.simpleMessage("메뉴 열기"),
    "showPanel": MessageLookupByLibrary.simpleMessage("창 표시"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("스위치 버튼 표시"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "홈 화면에 독립 스위치 표시",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("축소"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("호버 패널"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("표시 지연"),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage("사이드바 호버 카드 표시"),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("표시 항목"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "“도구” 페이지 외에서만 표시",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("백그라운드 시작"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "화면을 열지 않고 백그라운드에서 실행",
    ),
    "singleNode": MessageLookupByLibrary.simpleMessage("단일 노드"),
    "size": MessageLookupByLibrary.simpleMessage("크기"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("인증서 검증 건너뛰기"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("제외 도메인"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("제외 목적지 IP"),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("로컬 인증 건너뛰기"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 기기 무인증 프록시 접근 허용",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("제외 출발지 IP"),
    "slow": MessageLookupByLibrary.simpleMessage("느림"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("스마트 자동 정지"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "지정된 네트워크 연결 시 프록시 서비스 정지",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "스마트 자동 정지 서비스 실행 중",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("지연 시작"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 연결 완료 후 시작",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("네트워크별 기록"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 현재 네트워크 유형별로 기록을 분리하여 더 정확한 Smart 전환을 수행합니다",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage("전환 민감도"),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("적극적"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "더 성능이 좋은 노드로 빠르게 전환합니다",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("균형"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "안정성과 속도 사이의 균형을 맞춥니다",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("느긋함"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "현재 노드를 최대한 유지하고 확실히 나빠졌을 때만 전환합니다",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("Smart 제어 모드"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 Smart가 계산한 건강도로 코어의 url-test 전환을 제어합니다",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("스니핑 호스트"),
    "sniffer": MessageLookupByLibrary.simpleMessage("스니퍼"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("줄당 1개 주소"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("도메인 스니핑 설정 변경"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("줄당 1개 도메인"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("포트"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "예: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("상태"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage("스니핑 서비스 활성화"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks 포트"),
    "sort": MessageLookupByLibrary.simpleMessage("정렬"),
    "source": MessageLookupByLibrary.simpleMessage("출처"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("출발지 IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("특수 프록시"),
    "specialRules": MessageLookupByLibrary.simpleMessage("특수 규칙"),
    "speedTest": MessageLookupByLibrary.simpleMessage("속도 테스트"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("다시 측정"),
    "speedTestAverage": MessageLookupByLibrary.simpleMessage("평균"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage("아웃바운드 변경"),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "모든 측정 기록을 삭제할까요?",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("연결 중"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("연결 방식"),
    "speedTestConnectionsDesc": m104,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage(
      "미실행 · 직접 연결 측정",
    ),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "속도 테스트 서버는 공개된 제3자가 제공합니다. Apple, Cloudflare, Speedtest by Ookla에 감사드립니다.",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("사용 데이터"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("측정 시간"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "속도 테스트를 사용할 수 없음",
    ),
    "speedTestErrorBlockedDesc": m105,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "아웃바운드를 사용할 수 있는지 확인한 후 다시 시도하세요.",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "규칙에 의해 차단됨",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "현재 규칙이 측정 도메인을 REJECT로 보냅니다. 다른 아웃바운드를 선택한 후 다시 시도하세요.",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "속도 테스트 시간 초과",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "속도 테스트 서비스에 연결할 수 없음",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("출구 노드"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("규칙 따르기"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("측정 기록"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "측정 기록이 없습니다",
    ),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "14일간 보관",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("지터"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage("부하 지연"),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("수동 지정"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "모바일 데이터를 사용 중입니다. 1회 측정에 수백 MB가 사용될 수 있습니다. 계속할까요?",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("다중"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("아웃바운드"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("패킷 손실"),
    "speedTestPeak": MessageLookupByLibrary.simpleMessage("최대"),
    "speedTestPickNode": MessageLookupByLibrary.simpleMessage("노드 지정"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage("아웃바운드 확인 중…"),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("프로토콜"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3는 QUIC(UDP)를 사용하며, 사용할 수 없으면 HTTP/2로, HTTP/2도 안 되면 HTTP/1.1로 전환합니다",
    ),
    "speedTestProtocolFallback": m106,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("네트워크 품질"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("준비 완료"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("실시간 속도"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("응답성"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("라우팅 규칙"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("측정 서버"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Speedtest 서버 자동 선택",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("측정 설정"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("단일"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("측정 시작"),
    "speedTestStreams": m107,
    "speedTestSwitchProvider": m108,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "시스템 DNS로 확인",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 선택한 속도 테스트 서버를 항상 시스템 DNS로 확인합니다. 특수한 직접 연결 테스트가 필요할 때 유용합니다",
    ),
    "spikeRate": MessageLookupByLibrary.simpleMessage("고지연 비율"),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("스피닝 서클"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("스핀 라인"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("스퀘어 서클"),
    "stability": MessageLookupByLibrary.simpleMessage("건강도"),
    "stabilityAvailabilityNote": m109,
    "stabilityGrade": m110,
    "stabilityNoRankHint": MessageLookupByLibrary.simpleMessage("더 측정하면 순위 표시"),
    "stabilityPendingHint": m111,
    "stabilityRank": m112,
    "stabilityScore": MessageLookupByLibrary.simpleMessage("점수"),
    "stabilityVariationNote": m113,
    "stackMode": MessageLookupByLibrary.simpleMessage("스택 모드"),
    "standard": MessageLookupByLibrary.simpleMessage("표준"),
    "start": MessageLookupByLibrary.simpleMessage("시작"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage("꺼짐 텍스트"),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("켜짐 텍스트"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("외곽선"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage("맞춤 표시"),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("스타일"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("틴트"),
    "startTest": MessageLookupByLibrary.simpleMessage("지연 시간 테스트"),
    "startVpn": MessageLookupByLibrary.simpleMessage("시작 중..."),
    "startup": MessageLookupByLibrary.simpleMessage("시작"),
    "status": MessageLookupByLibrary.simpleMessage("상태"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("끄면 시스템 DNS를 사용합니다"),
    "stop": MessageLookupByLibrary.simpleMessage("정지"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("정지 중..."),
    "storeFix": MessageLookupByLibrary.simpleMessage("스토어 복구"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Google Play 스토어 다운로드 오류 복구",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("엄격한 라우팅"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 엄격한 라우팅 모드 사용",
    ),
    "style": MessageLookupByLibrary.simpleMessage("스타일"),
    "subRule": MessageLookupByLibrary.simpleMessage("하위 규칙"),
    "subdomains": MessageLookupByLibrary.simpleMessage("하위 도메인"),
    "submit": MessageLookupByLibrary.simpleMessage("제출"),
    "success": MessageLookupByLibrary.simpleMessage("성공"),
    "supportedFormats": MessageLookupByLibrary.simpleMessage("지원 형식"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("스위치"),
    "sync": MessageLookupByLibrary.simpleMessage("동기화"),
    "syncAll": MessageLookupByLibrary.simpleMessage("모두 동기화"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "다른 페이지에 애니메이션 동기화",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("동기화 실패"),
    "system": MessageLookupByLibrary.simpleMessage("시스템"),
    "systemApp": MessageLookupByLibrary.simpleMessage("시스템 앱"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("시스템 글꼴"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("시스템 프록시"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("시스템 프록시 설정"),
    "tab": MessageLookupByLibrary.simpleMessage("탭"),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage(
      "Tailnet에 참여하고 저장 후 상태 카드에서 로그인",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP 동시 연결"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "TCP 동시 다중 연결 허용",
    ),
    "testFailed": MessageLookupByLibrary.simpleMessage("실패"),
    "testInterval": MessageLookupByLibrary.simpleMessage("테스트 간격"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "자동 테스트 그룹의 지연 측정 간격",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("지연 허용치"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "자동 테스트 그룹의 전환 허용치 조정",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("테스트 URL"),
    "testing": MessageLookupByLibrary.simpleMessage("검사 중"),
    "textScale": MessageLookupByLibrary.simpleMessage("텍스트 배율"),
    "theme": MessageLookupByLibrary.simpleMessage("테마"),
    "themeColor": MessageLookupByLibrary.simpleMessage("테마 색상"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("테마 색상 관련 설정"),
    "themeMode": MessageLookupByLibrary.simpleMessage("테마 모드"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("이번 달"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("이번 주"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("트리플 바운스"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3열"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("트리플 인아웃"),
    "tight": MessageLookupByLibrary.simpleMessage("조밀하게"),
    "time": MessageLookupByLibrary.simpleMessage("시간"),
    "tip": MessageLookupByLibrary.simpleMessage("알림"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("제목이 너무 깁니다 (최대 20자)"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS 포트 스니핑"),
    "today": MessageLookupByLibrary.simpleMessage("오늘"),
    "toggle": MessageLookupByLibrary.simpleMessage("전환"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("토널 스팟"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("규칙은 최대 5개까지 허용됩니다"),
    "toolConnectivityDesc": MessageLookupByLibrary.simpleMessage(
      "주요 서비스 가용성 확인, 노드별 일괄 검사 지원",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("기록 지우기"),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "다운로드·업로드 속도와 지연 측정",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("도구상자"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage("네트워크 진단·디버깅 및 유틸리티"),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "카드를 탭해 크기를 바꾸고, 길게 눌러 끌어서 위치를 옮기세요",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "카드를 클릭해 크기를 바꾸고, 끌어서 위치를 옮기세요",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage(
      "카드를 선택하고 확인 버튼을 누르면 크기가 바뀝니다",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("도구"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("전체 전송량"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy 포트"),
    "traceroute": MessageLookupByLibrary.simpleMessage("경로 추적"),
    "tracerouteContinuous": MessageLookupByLibrary.simpleMessage("지속"),
    "tracerouteDone": MessageLookupByLibrary.simpleMessage("추적 완료"),
    "tracerouteHops": MessageLookupByLibrary.simpleMessage("홉 수"),
    "tracerouteNoReply": MessageLookupByLibrary.simpleMessage("응답 없음"),
    "tracerouteNotReached": MessageLookupByLibrary.simpleMessage("대상에 도달하지 못함"),
    "traceroutePrivate": MessageLookupByLibrary.simpleMessage("사설 주소"),
    "tracerouteQuick": MessageLookupByLibrary.simpleMessage("빠르게"),
    "tracerouteReached": m114,
    "tracerouteReady": MessageLookupByLibrary.simpleMessage("대상을 입력해 추적 시작"),
    "tracerouteResult": MessageLookupByLibrary.simpleMessage("추적 결과"),
    "tracerouteRound": m115,
    "tracerouteRounds": MessageLookupByLibrary.simpleMessage("라운드 수"),
    "tracerouteRunning": MessageLookupByLibrary.simpleMessage("추적 중"),
    "tracerouteShort": MessageLookupByLibrary.simpleMessage("경로 추적"),
    "tracerouteStandard": MessageLookupByLibrary.simpleMessage("표준"),
    "tracerouteStart": MessageLookupByLibrary.simpleMessage("추적 시작"),
    "tracerouteTip": MessageLookupByLibrary.simpleMessage(
      "경로 추적은 프록시를 거치지 않고 기기의 네트워크 인터페이스에서 ICMP를 직접 보내 로컬 네트워크의 실제 경로를 보여줍니다. 응답 없는 홉은 대개 라우터가 프로브에 응답하지 않는 것이며 패킷 손실을 뜻하지 않습니다",
    ),
    "trafficDailyAvg": MessageLookupByLibrary.simpleMessage("일평균"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("순위"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "모든 트래픽 통계를 삭제할까요?",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "일·주·월별 트래픽의 구체적인 사용처 보기",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("상세 기록"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "도메인·프로세스·노드·규칙별로 기록합니다. 끄면 총량만 기록합니다",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "기본값은 꺼짐입니다. 켜면 기록을 시작하며 데이터는 이 기기에만 저장됩니다",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage("트래픽 통계 사용"),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage("데이터 보관 기간"),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage("사이트 아이콘 표시"),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "먼저 각 사이트에서 아이콘을 가져오고, 선명한 아이콘이 없으면 Google 아이콘 서비스를 사용해 로컬에 저장합니다",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("추이"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("트래픽 사용량"),
    "trafficViewDay": MessageLookupByLibrary.simpleMessage("해당일 보기"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("트레이 클릭 동작"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("트레이 기능 향상"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "트레이 메뉴에서 프록시 그룹 제어",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("트레이 아이콘 반전"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "현재 트레이 아이콘 색상 반전 설정",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "수동 새로고침을 시도해 보세요",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("가상 어댑터 (TUN)"),
    "tunDesc": MessageLookupByLibrary.simpleMessage("TUN 모드로 기기 전체 트래픽 제어"),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "TUN 가상 어댑터 기능을 사용하려면 관리자(ROOT) 권한이 필요합니다",
    ),
    "tunForwardingConflict": m116,
    "tunStartFailed": m117,
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN 가상 네트워크 어댑터",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("터널"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("바인딩 주소"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "예: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("포트 포워딩 터널 사용"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("포워딩 목록"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("네트워크 프로토콜"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("예: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("프록시 이름"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("예: proxy (선택사항)"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("목적지 주소"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "예: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("스캔 / LAN 가져오기"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "스마트폰으로 스캔하거나 LAN을 통해 TV로 프로필 푸시",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "스마트폰 브라우저에 직접 입력할 수도 있습니다:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 LAN을 찾을 수 없습니다. Wi-Fi를 확인하세요",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "스마트폰과 TV가 동일한 Wi-Fi 네트워크에 연결되어 있는지 확인",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "지원되는 카메라 또는 브라우저로 QR 코드를 스캔하세요",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "웹페이지에서 구독 링크를 붙여넣거나 프로필을 업로드하여 푸시하세요",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "프로필이 푸시되었습니다. 가져오는 중...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "스마트폰에서 프로필 푸시 대기 중...",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2열"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "현재 프로필을 업데이트할 수 없습니다",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("인증 안 됨"),
    "undo": MessageLookupByLibrary.simpleMessage("실행 취소"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("통합 지연 시간"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "핸드셰이크 등 추가 지연 시간 제외",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("알 수 없음"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("고정 해제"),
    "unlocked": MessageLookupByLibrary.simpleMessage("완료됨"),
    "unnamed": MessageLookupByLibrary.simpleMessage("제목 없음"),
    "unpin": MessageLookupByLibrary.simpleMessage("고정 해제"),
    "update": MessageLookupByLibrary.simpleMessage("업데이트"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "업데이트 다운로드 실패",
    ),
    "updateDownloaded": MessageLookupByLibrary.simpleMessage(
      "새 버전 다운로드가 완료되었습니다",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "새 버전을 다운로드하는 중입니다",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage("업데이트 설치 실패"),
    "updateReadyAppTip": m118,
    "updateTime": MessageLookupByLibrary.simpleMessage("업데이트 시간"),
    "updateTip": MessageLookupByLibrary.simpleMessage("업그레이드 안내"),
    "upload": MessageLookupByLibrary.simpleMessage("업로드"),
    "uriShareUnsupported": MessageLookupByLibrary.simpleMessage(
      "이 노드는 URI로 공유할 수 없습니다",
    ),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("URL 주소로 프로필 가져오기"),
    "urlTip": m119,
    "usageStyle": MessageLookupByLibrary.simpleMessage("사용량 스타일"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("막대"),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage("동심원"),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("링"),
    "usageStyleSingle": MessageLookupByLibrary.simpleMessage("한 줄"),
    "useCustomUa": MessageLookupByLibrary.simpleMessage("지정된 UA 사용"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "프로필별 스크립트",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Hosts 사용"),
    "useHttpsLink": MessageLookupByLibrary.simpleMessage("HTTPS 링크 사용"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("시스템 Hosts 사용"),
    "userAuth": MessageLookupByLibrary.simpleMessage("사용자 인증"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "인증 사용자가 설정되지 않았습니다. LAN 연결에는 자격 증명이 필요하지 않습니다",
    ),
    "username": MessageLookupByLibrary.simpleMessage("사용자 이름"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "사용자 이름에는 콜론(:)을 포함할 수 없습니다",
    ),
    "value": MessageLookupByLibrary.simpleMessage("값"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("바이브런트"),
    "view": MessageLookupByLibrary.simpleMessage("보기"),
    "viewChangelog": MessageLookupByLibrary.simpleMessage("업데이트 내역 보기"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("상세 IP 데이터 보기"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN 관련 설정 변경"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VpnService로 시스템 트래픽 라우팅",
    ),
    "vpnRouteTip": MessageLookupByLibrary.simpleMessage(
      "참고: Android에서는 이 목록의 IP 대역이 VPN Service를 거치고 나머지는 자동으로 우회합니다",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN을 시작하지 못했습니다. 나중에 다시 시도해 주세요",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "VpnService에 HTTP 프록시 연결",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("VPN 재시작 후 적용됩니다"),
    "wakelock": MessageLookupByLibrary.simpleMessage("화면 켜짐 고정"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "화면 자동 꺼짐을 방지하는 스크린 웨이크록을 활성화합니다. 백그라운드 작업을 유지할 때 유용합니다.",
    ),
    "wallpaper": MessageLookupByLibrary.simpleMessage("개인 배경"),
    "wallpaperAdjust": MessageLookupByLibrary.simpleMessage("이미지 조정"),
    "wallpaperBlur": MessageLookupByLibrary.simpleMessage("흐림"),
    "wallpaperCards": MessageLookupByLibrary.simpleMessage("카드"),
    "wallpaperClear": MessageLookupByLibrary.simpleMessage("선명"),
    "wallpaperDecodeFailed": MessageLookupByLibrary.simpleMessage(
      "이 이미지를 읽을 수 없습니다",
    ),
    "wallpaperDesc": MessageLookupByLibrary.simpleMessage(
      "앱의 배경과 배경화면을 사용자 지정",
    ),
    "wallpaperEditor": MessageLookupByLibrary.simpleMessage("편집기"),
    "wallpaperEffect": MessageLookupByLibrary.simpleMessage("효과"),
    "wallpaperEmpty": MessageLookupByLibrary.simpleMessage("배경화면이 설정되지 않음"),
    "wallpaperFade": MessageLookupByLibrary.simpleMessage("배경화면 오버레이"),
    "wallpaperFadeOut": MessageLookupByLibrary.simpleMessage("페이드"),
    "wallpaperFocus": MessageLookupByLibrary.simpleMessage("구도"),
    "wallpaperFocusDesc": MessageLookupByLibrary.simpleMessage(
      "프레임을 드래그해 구도 조정",
    ),
    "wallpaperFollow": MessageLookupByLibrary.simpleMessage("카드와 동일"),
    "wallpaperGallery": MessageLookupByLibrary.simpleMessage("갤러리"),
    "wallpaperImages": MessageLookupByLibrary.simpleMessage("이미지"),
    "wallpaperLegible": MessageLookupByLibrary.simpleMessage("배경색 자동 조절"),
    "wallpaperLegibleDesc": MessageLookupByLibrary.simpleMessage(
      "배경화면 색상에 맞춰 배경색을 자동으로 조정합니다",
    ),
    "wallpaperMuted": MessageLookupByLibrary.simpleMessage("부드럽게"),
    "wallpaperNavBar": MessageLookupByLibrary.simpleMessage("하단 내비게이션 바"),
    "wallpaperOpacity": MessageLookupByLibrary.simpleMessage("불투명도"),
    "wallpaperOriginal": MessageLookupByLibrary.simpleMessage("원본"),
    "wallpaperPages": MessageLookupByLibrary.simpleMessage("적용 범위"),
    "wallpaperPick": MessageLookupByLibrary.simpleMessage("이미지 선택"),
    "wallpaperProfilePages": MessageLookupByLibrary.simpleMessage("프로필 하위 페이지"),
    "wallpaperProxyPages": MessageLookupByLibrary.simpleMessage("프록시 하위 페이지"),
    "wallpaperRemove": MessageLookupByLibrary.simpleMessage("배경화면 제거"),
    "wallpaperSeparate": MessageLookupByLibrary.simpleMessage("이미지별 설정 저장"),
    "wallpaperSeparateDesc": MessageLookupByLibrary.simpleMessage(
      "배경화면마다 조정과 효과를 따로 기억합니다",
    ),
    "wallpaperSettingPages": MessageLookupByLibrary.simpleMessage("앱 설정"),
    "wallpaperShownPages": MessageLookupByLibrary.simpleMessage("표시할 페이지"),
    "wallpaperSidebar": MessageLookupByLibrary.simpleMessage("사이드바"),
    "wallpaperSidebarCard": MessageLookupByLibrary.simpleMessage("플로팅 카드"),
    "wallpaperSidebarFade": MessageLookupByLibrary.simpleMessage("소프트 미스트"),
    "wallpaperSidebarStyle": MessageLookupByLibrary.simpleMessage("사이드바 스타일"),
    "wallpaperSidebarTitleBar": MessageLookupByLibrary.simpleMessage(
      "사이드바와 제목 표시줄",
    ),
    "wallpaperTitleFade": MessageLookupByLibrary.simpleMessage("상단 오버레이"),
    "wallpaperTooLarge": MessageLookupByLibrary.simpleMessage(
      "이미지가 너무 큽니다. 5000만 화소 이하의 이미지나 JPEG를 사용하세요",
    ),
    "wallpaperToolPages": MessageLookupByLibrary.simpleMessage("도구상자 하위 페이지"),
    "wallpaperTop": MessageLookupByLibrary.simpleMessage("상단만"),
    "wallpaperVeil": MessageLookupByLibrary.simpleMessage("페이지 오버레이"),
    "wallpaperVeilDesc": MessageLookupByLibrary.simpleMessage(
      "콘텐츠 페이지의 가독성을 높입니다",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("원더링 큐브"),
    "wave": MessageLookupByLibrary.simpleMessage("웨이브"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("웨이브 스피너"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV 설정"),
    "webDAVTip": m120,
    "whitelist": MessageLookupByLibrary.simpleMessage("화이트리스트"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("화이트리스트 모드"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("시스템 적용"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("관리자 권한이 필요합니다"),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "파일 시스템이 파일 capability(xattr)를 지원하지 않아 setuid로 대체했습니다",
    ),
    "years": m121,
    "zerotierDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 ID로 ZeroTier 네트워크에 참여",
    ),
  };
}
