import 'package:bett_box/common/control_cli.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ControlCli.parse 基本语法', () {
    test('裸作用域等价 --status', () {
      final command = ControlCli.parse('profiles');
      expect(command.scope, 'profiles');
      expect(command.option, '--status');
      expect(command.key, 'profiles --status');
    });

    test('作用域 + 选项 + 值', () {
      final command = ControlCli.parse('profiles --select 魔戒');
      expect(command.key, 'profiles --select');
      expect(command.value, '魔戒');
      expect(command.json, isFalse);
    });

    test('顶层选项不加作用域', () {
      final command = ControlCli.parse('--status');
      expect(command.scope, '');
      expect(command.key, '--status');
    });

    test('--json 前置与后置等价', () {
      expect(ControlCli.parse('--json status').json, isTrue);
      expect(ControlCli.parse('status --json').json, isTrue);
      expect(ControlCli.parse('--json status').key, '--status');
    });

    test('多词值保留', () {
      final command = ControlCli.parse('settings --set secret a b c');
      expect(command.key, 'settings --set');
      expect(command.args, ['secret', 'a', 'b', 'c']);
    });
  });

  group('ControlCli.parse 旧命令别名', () {
    test('扁平动作映射到新作用域', () {
      expect(ControlCli.parse('apply').key, 'profiles --reapply');
      expect(ControlCli.parse('dns').key, '--refresh-dns');
      expect(ControlCli.parse('show').key, '--show');
      expect(ControlCli.parse('exit').key, '--exit');
      expect(ControlCli.parse('restart').key, '--restart');
      expect(ControlCli.parse('ping').key, '--ping');
    });

    test('profile / profile-update / set', () {
      expect(ControlCli.parse('profile 魔戒').key, 'profiles --select');
      expect(ControlCli.parse('profile 魔戒').value, '魔戒');
      expect(ControlCli.parse('profile-update all').key, 'profiles --update');
      expect(ControlCli.parse('set mixed-port 7890').key, 'settings --set');
      expect(ControlCli.parse('set mixed-port 7890').args, [
        'mixed-port',
        '7890',
      ]);
    });

    test('mode / tun / core 位置写法', () {
      expect(ControlCli.parse('mode global').key, 'mode --switch');
      expect(ControlCli.parse('tun on').key, 'tun --enable');
      expect(ControlCli.parse('tun off').key, 'tun --disable');
      expect(ControlCli.parse('core restart').key, 'core --restart');
    });

    test('已是新语法时不会被别名二次展开', () {
      expect(ControlCli.parse('profiles --list').key, 'profiles --list');
    });
  });

  group('ControlCli.parse 错误与帮助', () {
    test('未知作用域', () {
      expect(
        () => ControlCli.parse('nope --status'),
        throwsA(isA<ControlCliError>()),
      );
    });

    test('未知选项带作用域提示', () {
      expect(
        () => ControlCli.parse('mode --nope'),
        throwsA(
          isA<ControlCliError>().having(
            (e) => e.message,
            'message',
            contains('unknown option: --nope'),
          ),
        ),
      );
    });

    test('缺少必需参数', () {
      expect(
        () => ControlCli.parse('mode --switch'),
        throwsA(isA<ControlCliError>()),
      );
    });

    test('一个命令只允许一个选项', () {
      expect(
        () => ControlCli.parse('tun --enable --disable'),
        throwsA(isA<ControlCliError>()),
      );
    });

    test('空命令报错', () {
      expect(() => ControlCli.parse('   '), throwsA(isA<ControlCliError>()));
    });

    test('-h 与 --help 都置 help', () {
      expect(ControlCli.parse('--help').help, isTrue);
      expect(ControlCli.parse('-h').help, isTrue);
      expect(ControlCli.parse('tun -h').help, isTrue);
      expect(ControlCli.parse('tun -h').scope, 'tun');
    });

    test('全局帮助列出全部作用域', () {
      for (final scope in ControlCli.scopeNames()) {
        expect(ControlCli.globalHelp, contains(scope));
        expect(ControlCli.help(scope), contains('--status'));
      }
    });
  });
}
