import 'dart:convert';

import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VpnProps 托盘点击行为', () {
    test('默认保留托盘增强关闭，左键显示面板、右键显示菜单', () {
      const props = VpnProps();

      expect(props.trayEnhancement, isFalse);
      expect(props.trayLeftClickBehavior, TrayClickBehavior.showPanel);
      expect(props.trayRightClickBehavior, TrayClickBehavior.showMenu);
    });

    test('序列化后能够独立恢复左右键设置及托盘增强设置', () {
      const props = VpnProps(
        trayEnhancement: true,
        trayLeftClickBehavior: TrayClickBehavior.showMenu,
        trayRightClickBehavior: TrayClickBehavior.showPanel,
      );

      final restored = VpnProps.fromJson(
        jsonDecode(jsonEncode(props.toJson())) as Map<String, dynamic>,
      );

      expect(restored.trayEnhancement, isTrue);
      expect(restored.trayLeftClickBehavior, TrayClickBehavior.showMenu);
      expect(restored.trayRightClickBehavior, TrayClickBehavior.showPanel);
    });
  });

  group('VpnProps 断网保护', () {
    test('默认关闭断网保护、允许局域网并开启自动断网', () {
      const props = VpnProps();

      expect(props.killSwitchEnabled, isFalse);
      expect(props.killSwitchAllowLan, isTrue);
      expect(props.killSwitchStrictMode, isFalse);
      expect(props.killSwitchAutoCutoff, isTrue);
    });

    test('旧配置缺少断网保护字段时回退到安全默认值', () {
      final restored = VpnProps.fromJson({'enable': true, 'systemProxy': true});

      expect(restored.killSwitchEnabled, isFalse);
      expect(restored.killSwitchAllowLan, isTrue);
      expect(restored.killSwitchStrictMode, isFalse);
      expect(restored.killSwitchAutoCutoff, isTrue);
      expect(restored.enable, isTrue);
    });

    test('断网保护设置可以序列化并独立恢复', () {
      const props = VpnProps(
        killSwitchEnabled: true,
        killSwitchAllowLan: false,
        killSwitchStrictMode: true,
        killSwitchAutoCutoff: false,
      );

      final restored = VpnProps.fromJson(
        jsonDecode(jsonEncode(props.toJson())) as Map<String, dynamic>,
      );

      expect(restored.killSwitchEnabled, isTrue);
      expect(restored.killSwitchAllowLan, isFalse);
      expect(restored.killSwitchStrictMode, isTrue);
      expect(restored.killSwitchAutoCutoff, isFalse);
    });
  });
}
