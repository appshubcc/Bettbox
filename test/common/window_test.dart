import 'package:bett_box/common/window.dart';
import 'package:bett_box/models/models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const minimumSize = Window.minimumSize;

  group('resolveWindowPlacement', () {
    test('centers on primary display and clamps oversized size when position is missing', () {
      const primary = WindowDisplayInfo(
        visiblePosition: Offset.zero,
        visibleSize: Size(1280, 720),
        scaleFactor: 1.5,
      );

      final placement = resolveWindowPlacement(
        props: const WindowProps(width: 1800, height: 1100, scaleFactor: 2.0),
        minimumSize: minimumSize,
        displays: const [primary],
        primaryDisplay: primary,
      );

      expect(placement.physicalPosition, isNull);
      expect(placement.size, const Size(1280, 720));
      expect(placement.targetScaleFactor, 1.5);
    });

    test('falls back to primary centered when saved secondary monitor is disconnected', () {
      const primary = WindowDisplayInfo(
        visiblePosition: Offset.zero,
        visibleSize: Size(1920, 1040),
        scaleFactor: 1.0,
      );

      final placement = resolveWindowPlacement(
        props: const WindowProps(
          width: 1000,
          height: 700,
          left: 2200,
          top: 100,
          scaleFactor: 1.25,
        ),
        minimumSize: minimumSize,
        displays: const [primary],
        primaryDisplay: primary,
      );

      expect(placement.physicalPosition, isNull);
      expect(placement.size, const Size(1000, 700));
      expect(placement.targetScaleFactor, 1.0);
    });

    test('clamps oversized 4K window to 1080p@150% and tiny displays without throwing', () {
      const smallDisplay = WindowDisplayInfo(
        visiblePosition: Offset.zero,
        visibleSize: Size(1280, 680),
        scaleFactor: 1.5,
      );
      const tinyDisplay = WindowDisplayInfo(
        visiblePosition: Offset.zero,
        visibleSize: Size(300, 400),
        scaleFactor: 1.0,
      );

      final smallPlacement = resolveWindowPlacement(
        props: const WindowProps(
          width: 1800,
          height: 1100,
          left: 200,
          top: 150,
          scaleFactor: 1.5,
        ),
        minimumSize: minimumSize,
        displays: const [smallDisplay],
        primaryDisplay: smallDisplay,
      );
      expect(smallPlacement.size, const Size(1280, 680));
      expect(smallPlacement.physicalPosition, Offset.zero);

      final tinyPlacement = resolveWindowPlacement(
        props: const WindowProps(
          width: 910,
          height: 620,
          left: 50,
          top: 50,
          scaleFactor: 1.0,
        ),
        minimumSize: minimumSize,
        displays: const [tinyDisplay],
        primaryDisplay: tinyDisplay,
      );
      expect(tinyPlacement.size, const Size(300, 400));
      expect(tinyPlacement.physicalPosition, Offset.zero);
    });

    test('picks display with largest overlap across mixed DPI and negative coordinates', () {
      const primary = WindowDisplayInfo(
        visiblePosition: Offset.zero,
        visibleSize: Size(1920, 1040),
        scaleFactor: 1.0,
      );
      // Secondary 1.5x monitor placed to the left of primary.
      // Logical work origin (-1280, 0), logical work size (1280, 680)
      // => physical bounds (-1920, 0) .. (0, 1020).
      const leftSecondary = WindowDisplayInfo(
        visiblePosition: Offset(-1280, 0),
        visibleSize: Size(1280, 680),
        scaleFactor: 1.5,
      );

      // Saved at 1.5x, physical rect: (-900, 150) size (1200, 900) => x: [-900, 300]
      // Overlap with leftSecondary: 900 * 870, overlap with primary: 300 * 890.
      final leftPlacement = resolveWindowPlacement(
        props: const WindowProps(
          width: 800,
          height: 600,
          left: -600,
          top: 100,
          scaleFactor: 1.5,
        ),
        minimumSize: minimumSize,
        displays: const [primary, leftSecondary],
        primaryDisplay: primary,
      );

      expect(leftPlacement.targetScaleFactor, 1.5);
      expect(leftPlacement.size, const Size(800, 600));
      // Clamped inside leftSecondary physical bounds (-1920, 0) .. (0, 1020).
      expect(leftPlacement.physicalPosition, const Offset(-1200, 120));

      // Secondary 1.0x monitor to the right of a 1.5x primary.
      const scaledPrimary = WindowDisplayInfo(
        visiblePosition: Offset.zero,
        visibleSize: Size(1280, 680),
        scaleFactor: 1.5,
      );
      const rightSecondary = WindowDisplayInfo(
        visiblePosition: Offset(1920, 0),
        visibleSize: Size(1920, 1040),
        scaleFactor: 1.0,
      );

      final rightPlacement = resolveWindowPlacement(
        props: const WindowProps(
          width: 900,
          height: 600,
          left: 2000,
          top: 50,
          scaleFactor: 1.0,
        ),
        minimumSize: minimumSize,
        displays: const [scaledPrimary, rightSecondary],
        primaryDisplay: scaledPrimary,
      );

      expect(rightPlacement.targetScaleFactor, 1.0);
      expect(rightPlacement.size, const Size(900, 600));
      expect(rightPlacement.physicalPosition, const Offset(2000, 50));
    });
  });

  group('compensateSizeForDpr', () {
    test(
      'scales logical size proportionally when target and current DPR differ',
      () {
        expect(
          compensateSizeForDpr(
            const Size(900, 600),
            targetDpr: 1.5,
            currentDpr: 1.0,
          ),
          const Size(1350, 900),
        );
        expect(
          compensateSizeForDpr(
            const Size(900, 600),
            targetDpr: 1.0,
            currentDpr: 1.5,
          ),
          const Size(600, 400),
        );
      },
    );

    test('returns original size when DPR matches or is invalid', () {
      const input = Size(910, 620);

      expect(
        compensateSizeForDpr(input, targetDpr: 1.25, currentDpr: 1.2504),
        input,
      );
      expect(compensateSizeForDpr(input, targetDpr: 0, currentDpr: 1.5), input);
      expect(
        compensateSizeForDpr(input, targetDpr: 1.5, currentDpr: -1),
        input,
      );
      expect(
        compensateSizeForDpr(input, targetDpr: double.nan, currentDpr: 1.0),
        input,
      );
    });
  });
}
