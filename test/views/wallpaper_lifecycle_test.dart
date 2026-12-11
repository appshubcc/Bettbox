import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:material_ui/material_ui.dart';

/// 回归：进入个性背景设置页时，_WallpaperSettingsState 若在 initState 阶段
/// 读取 MediaQuery，Flutter 会抛
/// `dependOnInheritedWidgetOfExactType<MediaQuery>()` was called before
/// initState() completed`（真机红屏）。
///
/// 说明局限：_WallpaperSettings 是私有类，且外层 WallpaperView 依赖大量平台
/// 服务（appPath.dataDir 是测试环境永不 complete 的 Completer），直接 pump
/// 整页会在测试环境挂起。因此采用两段式验证：
///  1) 真正 pump 一个复刻被测生命周期结构的探针 widget（含“故意违规”对照组，
///     证明该手段确实能捕获 initState 读 MediaQuery 的违规）；
///  2) 源码级断言：解析 lib/views/wallpaper.dart，确认真实
///     _WallpaperSettingsState.initState 方法体不含任何 InheritedWidget 读取，
///     且 MediaQuery 读取已迁到 didChangeDependencies 并带 _initialized 守卫。

// ---- 1) 运行时探针 --------------------------------------------------------

/// 与修复后的 _WallpaperSettingsState 生命周期结构一致：initState 只读 super，
/// MediaQuery 在 didChangeDependencies 中读取。
class _SafeLifecycle extends ConsumerStatefulWidget {
  const _SafeLifecycle();

  @override
  ConsumerState<_SafeLifecycle> createState() => _SafeLifecycleState();
}

class _SafeLifecycleState extends ConsumerState<_SafeLifecycle> {
  bool _initialized = false;
  Size? _size;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _size = MediaQuery.sizeOf(context);
  }

  @override
  Widget build(BuildContext context) => Text('safe:${_size?.width ?? 0}');
}

/// 故意违规的对照组：在 initState 里读 MediaQuery，用于证明本测试的 pump
/// 手段确实能捕获该类生命周期违规（而非永远通过）。
class _UnsafeLifecycle extends ConsumerStatefulWidget {
  const _UnsafeLifecycle();

  @override
  ConsumerState<_UnsafeLifecycle> createState() => _UnsafeLifecycleState();
}

class _UnsafeLifecycleState extends ConsumerState<_UnsafeLifecycle> {
  @override
  void initState() {
    super.initState();
    MediaQuery.sizeOf(context); // 预期触发生命周期断言
  }

  @override
  Widget build(BuildContext context) => const Text('unsafe');
}

Widget _host(Widget child) => ProviderScope(
  child: MaterialApp(
    home: MediaQuery(data: const MediaQueryData(), child: child),
  ),
);

// ---- 2) 源码解析辅助 ------------------------------------------------------

/// 提取指定类中某个方法的方法体（按大括号配对截取）。
String methodBodyOf(String source, String className, String signature) {
  final classIndex = source.indexOf('class $className');
  expect(classIndex, greaterThanOrEqualTo(0), reason: '未找到 $className');
  final methodIndex = source.indexOf(signature, classIndex);
  expect(methodIndex, greaterThanOrEqualTo(0), reason: '未找到 $signature');
  final open = source.indexOf('{', methodIndex);
  var depth = 0;
  for (var i = open; i < source.length; i++) {
    if (source[i] == '{') depth++;
    if (source[i] == '}') {
      depth--;
      if (depth == 0) return source.substring(open + 1, i);
    }
  }
  fail('方法体括号未闭合: $signature');
}

void main() {
  // 对照组故意在 initState 抛异常，其 element 会被测试框架标记为未 dispose；
  // 本文件验证的是生命周期而非内存泄漏，故忽略 widget element 的 leak 上报。
  LeakTesting.settings = LeakTesting.settings.withIgnored(
    classes: ['ConsumerStatefulElement', 'StatefulElement'],
  );

  testWidgets('合法生命周期：didChangeDependencies 读 MediaQuery 不抛异常', (tester) async {
    await tester.pumpWidget(_host(const _SafeLifecycle()));
    expect(tester.takeException(), isNull);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('safe:'), findsOneWidget);
  });

  testWidgets('对照组：initState 读 MediaQuery 确实会抛生命周期断言', (tester) async {
    await tester.pumpWidget(_host(const _UnsafeLifecycle()));
    expect(tester.takeException(), isNotNull);
  });

  group('真实源码生命周期守卫', () {
    late String source;
    setUpAll(() {
      final file = File('lib/views/wallpaper.dart');
      expect(file.existsSync(), isTrue, reason: '找不到 ${file.path}');
      source = file.readAsStringSync();
    });

    test('_WallpaperSettingsState.initState 不读取任何 InheritedWidget', () {
      final body = methodBodyOf(
        source,
        '_WallpaperSettingsState',
        'void initState()',
      );
      for (final forbidden in ['MediaQuery', 'Theme', 'context', 'inherit']) {
        expect(
          body.contains(forbidden),
          isFalse,
          reason: 'initState 不应读取 $forbidden，实际方法体: $body',
        );
      }
    });

    test('MediaQuery 读取已迁至 didChangeDependencies 且带 _initialized 守卫', () {
      final body = methodBodyOf(
        source,
        '_WallpaperSettingsState',
        'void didChangeDependencies()',
      );
      expect(body.contains('super.didChangeDependencies()'), isTrue);
      expect(
        body.indexOf('super.didChangeDependencies()'),
        lessThan(body.indexOf('_initialized')),
      );
      expect(body.contains('if (_initialized) return;'), isTrue);
      // 注释里提到 MediaQuery 是允许的；只禁止真实的 MediaQuery API 调用。
      for (final api in [
        'MediaQuery.sizeOf',
        'MediaQuery.of(',
        'MediaQuery.maybeOf',
      ]) {
        expect(
          body.contains(api),
          isFalse,
          reason:
              'didChangeDependencies 不应直接调用 $api，应经 _cachedPictures/_load 间接读取',
        );
      }
      expect(body.contains('_cachedPictures()'), isTrue);
      expect(body.contains('unawaited(_load())'), isTrue);
    });
  });
}
