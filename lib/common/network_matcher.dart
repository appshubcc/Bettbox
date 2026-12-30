class NetworkRule {
  static const cellular = 'Cellular';
  static const _connectPrefix = 'Connect:';

  final String target;
  final bool connect;

  const NetworkRule(this.target, {this.connect = false});

  factory NetworkRule.parse(String value) {
    final rule = value.trim();
    final connect = rule.toLowerCase().startsWith(_connectPrefix.toLowerCase());
    return NetworkRule(
      connect ? rule.substring(_connectPrefix.length).trim() : rule,
      connect: connect,
    );
  }

  bool get isCellular => target.toLowerCase() == cellular.toLowerCase();

  String? get targetKey {
    if (isCellular) return cellular;
    final gateway = NetworkMatcher._gatewayTarget(target);
    final cidr = NetworkMatcher.parseCIDR(gateway ?? target);
    if (cidr == null) return null;
    final (network, prefix) = cidr;
    final address = NetworkMatcher.formatIPv4(network);
    return "${gateway == null ? '' : 'Gateway:'}$address/$prefix";
  }

  String encode() => connect ? '$_connectPrefix$target' : target;
}

class NetworkMatcher {
  static const maxRules = 5;
  static const _gatewayPrefix = 'gateway:';
  static final _octetRegExp = RegExp(r'^\d{1,3}$');
  static final _prefixRegExp = RegExp(r'^\d{1,2}$');

  static int? parseIPv4(String ip) {
    final parts = ip.trim().split('.');
    if (parts.length != 4) return null;

    int result = 0;
    for (final part in parts) {
      final trimmed = part.trim();
      if (!_octetRegExp.hasMatch(trimmed)) return null;
      final value = int.parse(trimmed);
      if (value > 255) return null;
      result = (result << 8) | value;
    }
    return result;
  }

  static String formatIPv4(int ip) {
    return '${(ip >> 24) & 0xFF}.${(ip >> 16) & 0xFF}.${(ip >> 8) & 0xFF}.${ip & 0xFF}';
  }

  static (int, int)? parseCIDR(String cidr) {
    final parts = cidr.trim().split('/');

    if (parts.length == 1) {
      final ip = parseIPv4(parts[0]);
      return ip != null ? (ip, 32) : null;
    }

    if (parts.length != 2) return null;

    final ip = parseIPv4(parts[0]);
    if (ip == null) return null;

    final prefixText = parts[1].trim();
    if (!_prefixRegExp.hasMatch(prefixText)) return null;
    final prefix = int.parse(prefixText);
    if (prefix > 32) return null;

    final mask = prefix == 0 ? 0 : (0xFFFFFFFF << (32 - prefix)) & 0xFFFFFFFF;
    return (ip & mask, prefix);
  }

  static bool isIPInCIDR(String ip, String cidr) {
    final ipInt = parseIPv4(ip);
    if (ipInt == null) return false;

    final parsed = parseCIDR(cidr);
    if (parsed == null) return false;

    final (network, prefix) = parsed;
    if (prefix == 0) return true;

    final mask = (0xFFFFFFFF << (32 - prefix)) & 0xFFFFFFFF;
    return (ipInt & mask) == network;
  }

  static bool matchRule(String ip, String rule) {
    final trimmed = rule.trim();
    if (trimmed.isEmpty) return false;

    if (trimmed.contains('/')) {
      return isIPInCIDR(ip, trimmed);
    }

    final ipInt = parseIPv4(ip);
    final ruleInt = parseIPv4(trimmed);
    return ipInt != null && ruleInt != null && ipInt == ruleInt;
  }

  static String? _gatewayTarget(String rule) {
    final trimmed = rule.trim();
    if (!trimmed.toLowerCase().startsWith(_gatewayPrefix)) return null;
    return trimmed.substring(_gatewayPrefix.length).trim();
  }

  static bool matchAny(String? ip, String rules) =>
      shouldStop(ips: [?ip], gateways: const [], rules: rules);

  static bool matchAnyGateway(String? gateway, String rules) =>
      shouldStop(ips: const [], gateways: [?gateway], rules: rules);

  static bool shouldStop({
    required Iterable<String> ips,
    required Iterable<String> gateways,
    required String rules,
  }) {
    var stop = false;
    for (final rule in parseRules(rules)) {
      if (rule.isCellular) continue;
      final gateway = _gatewayTarget(rule.target);
      final matches = gateway == null
          ? ips.any((ip) => matchRule(ip, rule.target))
          : gateways.any((ip) => matchRule(ip, gateway));
      if (!matches) continue;
      if (rule.connect) return false;
      stop = true;
    }
    return stop;
  }

  static String networkKey(Iterable<String> ips) {
    return (ips.toSet().toList()..sort()).join(',');
  }

  static bool isValidRule(String rule) =>
      NetworkRule.parse(rule).targetKey != null;

  static List<NetworkRule> parseRules(String rules) => rules
      .split(',')
      .where((rule) => rule.trim().isNotEmpty)
      .map(NetworkRule.parse)
      .toList();

  static bool isValidRules(String rules) => getValidationError(rules) == null;

  static String? getValidationError(
    String rules, {
    String invalidFormatMsg = 'Invalid IP or CIDR format',
    String tooManyRulesMsg = 'Maximum 5 rules allowed',
    String duplicateMsg = 'Duplicate network target',
  }) {
    final entries = parseRules(rules);
    if (entries.length > maxRules) return tooManyRulesMsg;
    final targets = <String>{};
    for (final rule in entries) {
      final key = rule.targetKey;
      if (key == null) return invalidFormatMsg;
      if (!targets.add(key)) return duplicateMsg;
    }
    return null;
  }
}
