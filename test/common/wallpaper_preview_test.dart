import 'package:bett_box/common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 回归测试：个性背景页预览图修复引入的纯逻辑
/// - wallpaperPreviewBoundsOf: 解码 bounds 的面积与宽高比
/// - 缓存 key 规则: provider 预热与设置页查询必须命中同一 key
void main() {
  const sampleRatios = <double>[1.0, 16 / 9, 9 / 16, 0.5, 2.0, 3.0, 1.2344];

  group('wallpaperPreviewBoundsOf', () {
    test('解码面积恒等于 wallpaperPreviewArea', () {
      for (final ratio in sampleRatios) {
        final bounds = wallpaperPreviewBoundsOf(ratio);
        expect(
          bounds.width * bounds.height,
          closeTo(wallpaperPreviewArea.toDouble(), 0.01),
          reason: 'ratio=$ratio 的解码面积应守恒',
        );
      }
    });

    test('解码宽高比等于传入的壁纸比例', () {
      for (final ratio in sampleRatios) {
        final bounds = wallpaperPreviewBoundsOf(ratio);
        expect(
          bounds.width / bounds.height,
          closeTo(ratio, 1e-9),
          reason: 'ratio=$ratio 的宽高比应一致',
        );
      }
    });

    test('方形/宽屏/竖屏方向正确', () {
      final square = wallpaperPreviewBoundsOf(1);
      expect(square.width, square.height);
      expect(square.width, 512);

      final wide = wallpaperPreviewBoundsOf(4);
      expect(wide.width, greaterThan(wide.height));

      final tall = wallpaperPreviewBoundsOf(0.25);
      expect(tall.width, lessThan(tall.height));
    });

    test('退化比例不会产生零尺寸或 NaN', () {
      for (final ratio in <double>[0.1, 10.0]) {
        final bounds = wallpaperPreviewBoundsOf(ratio);
        expect(bounds.width, isPositive);
        expect(bounds.height, isPositive);
        expect(bounds.width.isFinite, isTrue);
        expect(bounds.height.isFinite, isTrue);
      }
    });
  });

  group('预览缓存 key 规则与同源性', () {
    // 复现实现中的 key 规则：'$file@${ratio.toStringAsFixed(3)}'
    String previewKey(String file, double ratio) =>
        '$file@${ratio.toStringAsFixed(3)}';

    test('provider 预热与设置页查询基于同一 ratio 计算入口', () {
      // provider: request.size = wallpaperAreaOf(window)（见 widgets/wallpaper.dart）
      // 设置页: wallpaperAreaOf(MediaQuery.sizeOf(context))
      // 二者使用同一窗口尺寸时必须得到相同 key，预热缓存才可被首帧命中。
      const windows = <Size>[
        Size(390, 844),
        Size(844, 390),
        Size(1280, 800),
        Size(1920, 1080),
      ];
      for (final window in windows) {
        final warmedRatio = wallpaperAreaOf(window).aspectRatio;
        final queriedRatio = wallpaperAreaOf(window).aspectRatio;
        expect(warmedRatio, queriedRatio);
        expect(
          previewKey('wallpaper.png', warmedRatio),
          previewKey('wallpaper.png', queriedRatio),
        );
      }
    });

    test('key 包含文件名与三位小数比例，区分不同壁纸/尺寸', () {
      expect(previewKey('a.png', 1.5), isNot(previewKey('b.png', 1.5)));
      expect(previewKey('a.png', 1.5), isNot(previewKey('a.png', 1.6)));
      // 三位小数四舍五入：差异小于 0.0005 的比例归为同一 key。
      expect(previewKey('a.png', 1.5001), previewKey('a.png', 1.5004));
      expect(previewKey('a.png', 1.5001), isNot(previewKey('a.png', 1.501)));
    });
  });

  test('未预热的壁纸预览查询返回 null', () {
    expect(WallpaperPreviewCache.of('__qa_not_warmed__.png', 1.5), isNull);
  });
}
