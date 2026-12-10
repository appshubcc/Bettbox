import 'package:bett_box/common/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isExcludedLocalInterface', () {
    test('excludes app TUN and virtual/bridge adapters', () {
      expect(isExcludedLocalInterface(tunDeviceName), isTrue);
      expect(isExcludedLocalInterface('Bettbox'), isTrue);
      expect(isExcludedLocalInterface('utun3'), isTrue);
      expect(isExcludedLocalInterface('Meta Tunnel'), isTrue);
      expect(isExcludedLocalInterface('docker0'), isTrue);
      expect(isExcludedLocalInterface('wg0'), isTrue);
      expect(isExcludedLocalInterface('Tailscale'), isTrue);
    });

    test('keeps physical adapters including non-ASCII Windows names', () {
      expect(isExcludedLocalInterface('Wi-Fi'), isFalse);
      expect(isExcludedLocalInterface('Ethernet'), isFalse);
      expect(isExcludedLocalInterface('en0'), isFalse);
      expect(isExcludedLocalInterface('Беспроводная сеть'), isFalse);
    });
  });
}
