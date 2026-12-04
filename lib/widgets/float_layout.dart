import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/wallpaper.dart';
import 'package:material_ui/material_ui.dart';

class FloatLayout extends StatelessWidget {
  final Widget floatingWidget;

  final Widget child;

  const FloatLayout({
    super.key,
    required this.floatingWidget,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (globalState.isAndroidTV) {
      return Column(
        children: [
          Expanded(child: Center(child: child)),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SafeArea(top: false, child: floatingWidget),
          ),
        ],
      );
    }
    return Stack(
      fit: StackFit.loose,
      children: [
        Center(child: child),
        Positioned(
          bottom: 0,
          right: 0,
          child: SafeArea(top: false, left: false, child: floatingWidget),
        ),
      ],
    );
  }
}

class FloatWrapper extends StatelessWidget {
  final Widget child;

  const FloatWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(kFloatingActionButtonMargin),
      child: WallpaperFab(child: child),
    );
  }
}
