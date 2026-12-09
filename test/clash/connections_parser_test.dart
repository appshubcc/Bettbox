import 'dart:convert';

import 'package:bett_box/clash/core.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _connection({
  String id = 'connection-1',
  Object? chains = const ['DIRECT'],
  Object? rule = 'MATCH',
  Object? rulePayload = 'example.com',
  Map<String, Object?> metadata = const {
    'network': 'tcp',
    'dnsMode': 'fake-ip',
  },
  String start = '2026-12-08T12:00:00.000Z',
  int uploadSpeed = 120,
  int downloadSpeed = 340,
}) => {
  'id': id,
  'start': start,
  'metadata': metadata,
  'chains': chains,
  'rule': rule,
  'rulePayload': rulePayload,
  'upload': 12,
  'download': 34,
  'uploadSpeed': uploadSpeed,
  'downloadSpeed': downloadSpeed,
};

void main() {
  test('parses a real empty list', () {
    final parsed = parseTrackerInfoList('[]');

    expect(parsed.items, isEmpty);
    expect(parsed.failedCount, 0);
    expect(parsed.firstError, isNull);
  });

  test('parses connection traffic and metadata', () {
    final parsed = parseTrackerInfoList(jsonEncode([_connection()]));
    final connection = parsed.items.single;

    expect(parsed.failedCount, 0);
    expect(connection.id, 'connection-1');
    expect(connection.uploadSpeed, 120);
    expect(connection.downloadSpeed, 340);
    expect(connection.metadata.network, 'tcp');
    expect(connection.metadata.dnsMode, DnsMode.fakeIp);
  });

  test('normalizes nullable fields and unknown DNS modes', () {
    final parsed = parseTrackerInfoList(
      jsonEncode([
        _connection(
          chains: null,
          rule: null,
          rulePayload: null,
          metadata: const {'network': 'tcp', 'dnsMode': 'unknown'},
        ),
      ]),
    );
    final connection = parsed.items.single;

    expect(parsed.failedCount, 0);
    expect(connection.chains, isEmpty);
    expect(connection.rule, isEmpty);
    expect(connection.rulePayload, isEmpty);
    expect(connection.metadata.dnsMode, isNull);
  });

  test('skips one malformed record and preserves valid records', () {
    final parsed = parseTrackerInfoList(
      jsonEncode([
        _connection(id: 'first'),
        {'id': 'broken', 'start': 'not-a-date'},
        _connection(id: 'last'),
      ]),
    );

    expect(parsed.items.map((item) => item.id), ['first', 'last']);
    expect(parsed.failedCount, 1);
    expect(parsed.firstError, isNotNull);
  });

  test('counts all malformed records', () {
    final parsed = parseTrackerInfoList(
      jsonEncode([false, {'id': 'broken', 'start': 'not-a-date'}]),
    );

    expect(parsed.items, isEmpty);
    expect(parsed.failedCount, greaterThan(0));
    expect(parsed.firstError, isNotNull);
  });

  test('rejects invalid JSON and non-list JSON', () {
    expect(() => parseTrackerInfoList('{'), throwsFormatException);
    expect(() => parseTrackerInfoList('{}'), throwsFormatException);
    expect(() => parseTrackerInfoList('null'), throwsFormatException);
  });
}
