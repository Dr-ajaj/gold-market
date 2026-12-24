import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'store.dart';

/// تبديل المظهر: ألوان الفاتح تنسحب إلى الأعلى، وتنزل من جديد عند الرجوع.
class ThemeCurtain extends StatefulWidget {
  const ThemeCurtain({super.key, required this.child});
  final Widget child;

  static _ThemeCurtainState? _s;
  static void set(bool light) {
    final s = _s;
    if (s == null) {
      Store.i.setLight(light);
    } else {
      s._switch(light);
    }
  }

  @override
  State<ThemeCurtain> createState() => _ThemeCurtainState();
}

class _ThemeCurtainState extends State<ThemeCurtain> with SingleTickerProviderStateMixin {
  final _key = GlobalKey();
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 780));
  ui.Image? _old;
  bool _up = true;

  @override
  void initState() {
    super.initState();
    ThemeCurtain._s = this;
  }

  @override
  void dispose() {
    if (ThemeCurtain._s == this) ThemeCurtain._s = null;
    _c.dispose();
    _old?.dispose();
    super.dispose();
  }

  Future<void> _switch(bool light) async {
    if (_old != null || light == Store.i.light) return;
    final box = _key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (box == null || MediaQuery.disableAnimationsOf(context)) return Store.i.setLight(light);
    final image = await box.toImage(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    if (!mounted) return image.dispose();
    _c.value = 0;
    setState(() {
      _old = image;
      _up = !light;
    });
    Store.i.setLight(light);
    await _c.forward();
    if (!mounted) return;
    setState(() => _old = null);
    image.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(textDirection: TextDirection.ltr, fit: StackFit.expand, children: [
        RepaintBoundary(key: _key, child: widget.child),
        if (_old != null) IgnorePointer(child: CustomPaint(painter: _Curtain(_old!, _c, _up))),
      ]);
}

class _Curtain extends CustomPainter {
  _Curtain(this.image, this.t, this.up) : super(repaint: t);
  final ui.Image image;
  final Animation<double> t;
  final bool up;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    const soft = 150.0;
    final v = Curves.easeInOutCubic.transform(t.value);
    // حدّ الفصل: يصعد عند الذهاب إلى الداكن، وينزل عند الرجوع.
    final y = up ? s.height - v * (s.height + soft) : v * (s.height + soft) - soft;
    canvas.saveLayer(r, Paint());
    canvas.drawImageRect(image, Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), r, Paint());
    const a = Color(0xFFFFFFFF), z = Color(0x00FFFFFF);
    canvas.drawRect(
        r,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + soft), up ? [a, z] : [z, a]));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Curtain o) => o.image != image;
}
