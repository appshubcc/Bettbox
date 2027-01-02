import 'dart:math';

import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:yaml/yaml.dart';

typedef RuleText = ({List<ParsedRule> rules, int ignored});

final _ruleActions = {
  for (final action in RuleAction.values) action.value: action,
  RuleAction.IP_CIDR6.value: RuleAction.IP_CIDR,
  'SOURCE-IP-CIDR': RuleAction.SRC_IP_CIDR,
  'FINAL': RuleAction.MATCH,
};

const _noResolve = 'no-resolve';
const _src = 'src';

final _keyRegex = RegExp(r'''^(?:-\s+)?["']?([\w.+-]+)["']?\s*:(?:\s|$)''');
final _itemRegex = RegExp(r'^-\s+');
final _quotedRegex = RegExp(r'''^(?:"(?:[^"\\]|\\.)*"|'(?:[^']|'')*')''');
final _tailRegex = RegExp(r'(?:\s+#.*|\s*,)$');
final _bracketRegex = RegExp(r'[()\[\]{}]');
final _typeRegex = RegExp(r'^[A-Z][A-Z\d-]+$');
final _removedRegex = RegExp('delete|remove');
final _nestedRuleSetRegex = RegExp(
  r'\(\s*RULE-SET\s*,\s*([^,)]+)',
  caseSensitive: false,
);

extension ParsedRuleSets on ParsedRule {
  Iterable<String> get ruleSets => [
    ?ruleProvider,
    for (final match in _nestedRuleSetRegex.allMatches(content ?? ''))
      ?match[1]?.trim(),
  ];
}

RuleText? parseRuleText(String text) {
  final rules = <ParsedRule>[];
  final appended = <ParsedRule>[];
  var key = '';
  var ignored = 0;
  var matched = false;
  for (final line in text.split('\n').map((line) => line.trim())) {
    if (line.isEmpty || line.startsWith('#') || line.startsWith('//')) {
      continue;
    }
    if (_keyRegex.firstMatch(line)?[1] case final value?) {
      key = value;
      continue;
    }
    final parts = _splitRule(_unwrap(line));
    final action = _ruleActions[parts.first.toUpperCase()];
    final rule = action == null || parts.length == 1
        ? null
        : _parseRule(action, parts);
    matched =
        matched ||
        rule != null ||
        (parts.length > 2 && _typeRegex.hasMatch(parts.first));
    final isAppended = key.startsWith('append');
    if (rule == null ||
        key.contains(_removedRegex) ||
        (isAppended && action == RuleAction.MATCH)) {
      ignored++;
    } else {
      (isAppended ? appended : rules).add(rule);
    }
  }
  return matched ? (rules: [...rules, ...appended], ignored: ignored) : null;
}

String _unwrap(String line) {
  final item = line.replaceFirst(_itemRegex, '');
  final quoted = _quotedRegex.stringMatch(item);
  if (quoted == null) return item.replaceFirst(_tailRegex, '');
  if (quoted.startsWith('"') && quoted.contains(r'\')) {
    try {
      return '${loadYaml(quoted)}';
    } on YamlException {
      return quoted.substring(1, quoted.length - 1);
    }
  }
  final value = quoted.substring(1, quoted.length - 1);
  return quoted.startsWith("'") ? value.replaceAll("''", "'") : value;
}

List<String> _splitRule(String value) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var index = 0; index < value.length; index++) {
    switch (value[index]) {
      case r'\' when value.startsWith(_bracketRegex, index + 1):
        index++;
      case '(' || '[' || '{':
        depth++;
      case ')' || ']' || '}':
        depth = max(0, depth - 1);
      case ',' when depth == 0:
        parts.add(value.substring(start, index).trim());
        start = index + 1;
    }
  }
  return parts..add(value.substring(start).trim());
}

ParsedRule? _parseRule(RuleAction action, List<String> parts) {
  if (action == RuleAction.MATCH) {
    return ParsedRule(
      ruleAction: action,
      ruleTarget: parts
          .skip(1)
          .firstWhere((item) => item.isNotEmpty, orElse: () => ''),
    );
  }
  final content = parts[1];
  if (content.isEmpty) return null;
  final options = parts.skip(2);
  final target = options.firstWhere(
    (item) => item != _noResolve && item != _src,
    orElse: () => '',
  );
  final isRuleSet = action == RuleAction.RULE_SET;
  final isSubRule = action == RuleAction.SUB_RULE;
  return ParsedRule(
    ruleAction: action,
    content: isRuleSet ? null : content,
    ruleProvider: isRuleSet ? content : null,
    ruleTarget: isSubRule ? null : target,
    subRule: isSubRule ? target : null,
    noResolve: options.contains(_noResolve),
    src: options.contains(_src),
  );
}
