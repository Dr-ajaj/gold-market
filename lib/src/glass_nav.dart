import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'top_bar.dart';

const _wine = Color(0xFF4B0C1D);

/// أيقونات بخط رفيع واحد، من روح حرف A.
class LineIcon extends StatelessWidget {
  const LineIcon(this.k, {super.key, required this.color, this.on = false, this.size = 25});
  final int k;
  final Color color;
  final bool on;
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _IconP(k, color, on));
}

class _IconP extends CustomPainter {
  _IconP(this.k, this.c, this.on);
  final int k;
  final Color c;
  final bool on;
  @override
  void paint(Canvas canvas, Size s) {
    canvas.scale(s.width / 24);
    final line = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = on ? 1.6 : 1.35
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = c.withValues(alpha: c.a * .2);
    void d(Path p, {bool body = false}) {
      if (body && on) canvas.drawPath(p, fill);
      canvas.drawPath(p, line);
    }

    switch (k) {
      case 0:
        d(Path()
          ..moveTo(4.3, 11.2)
          ..quadraticBezierTo(4.3, 10.1, 5.2, 9.4)
          ..lineTo(10.8, 4.7)
          ..quadraticBezierTo(12, 3.7, 13.2, 4.7)
          ..lineTo(18.8, 9.4)
          ..quadraticBezierTo(19.7, 10.1, 19.7, 11.2)
          ..lineTo(19.7, 17.4)
          ..quadraticBezierTo(19.7, 20, 17.1, 20)
          ..lineTo(6.9, 20)
          ..quadraticBezierTo(4.3, 20, 4.3, 17.4)
          ..close(), body: true);
        d(Path()..moveTo(9.6, 16.2)..lineTo(14.4, 16.2));
      case 1:
        d(Path()
          ..moveTo(6.2, 4.4)
          ..lineTo(17.8, 4.4)
          ..quadraticBezierTo(18.7, 4.4, 19, 5.3)
          ..lineTo(20.4, 9.3)
          ..arcToPoint(const Offset(14.8, 9.6), radius: const Radius.circular(2.8))
          ..arcToPoint(const Offset(9.2, 9.6), radius: const Radius.circular(2.8))
          ..arcToPoint(const Offset(3.6, 9.3), radius: const Radius.circular(2.8))
          ..lineTo(5, 5.3)
          ..quadraticBezierTo(5.3, 4.4, 6.2, 4.4)
          ..close(), body: true);
        d(Path()
          ..moveTo(5.2, 14.4)
          ..lineTo(5.2, 17.6)
          ..quadraticBezierTo(5.2, 20, 7.6, 20)
          ..lineTo(16.4, 20)
          ..quadraticBezierTo(18.8, 20, 18.8, 17.6)
          ..lineTo(18.8, 14.4));
      case 2:
        d(Path()..addRRect(RRect.fromLTRBR(4, 4, 20, 20, const Radius.circular(5.2))), body: true);
        d(Path()
          ..moveTo(10.2, 9.4)
          ..quadraticBezierTo(10.2, 8.5, 11, 9)
          ..lineTo(14.9, 11.4)
          ..quadraticBezierTo(15.8, 12, 14.9, 12.6)
          ..lineTo(11, 15)
          ..quadraticBezierTo(10.2, 15.5, 10.2, 14.6)
          ..close());
      case 3:
        d(Path()
          ..moveTo(12, 19.9)
          ..cubicTo(5.6, 15.9, 3.6, 12.6, 3.6, 9.4)
          ..cubicTo(3.6, 6.6, 5.7, 4.7, 8, 4.7)
          ..cubicTo(9.8, 4.7, 11.2, 5.6, 12, 7.1)
          ..cubicTo(12.8, 5.6, 14.2, 4.7, 16, 4.7)
          ..cubicTo(18.3, 4.7, 20.4, 6.6, 20.4, 9.4)
          ..cubicTo(20.4, 12.6, 18.4, 15.9, 12, 19.9)
          ..close(), body: true);
      default:
        d(Path()..addOval(Rect.fromCircle(center: const Offset(12, 8), radius: 3.9)), body: true);
        d(Path()
          ..moveTo(4.9, 20)
          ..cubicTo(5.4, 16.6, 8.2, 14.9, 12, 14.9)
          ..cubicTo(15.8, 14.9, 18.6, 16.6, 19.1, 20));
    }
  }

  @override
  bool shouldRepaint(_IconP o) => o.k != k || o.c != c || o.on != on;
}

/// زجاج: ضبابية حقيقية، حافة ضوء علوية، وظل ناعم خارجي فقط.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, required this.fill, this.edge = .8});
  final Widget child;
  final Color fill;
  final double edge;
  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: const _Shadow(),
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
            child: CustomPaint(
              foregroundPainter: _Edge(edge),
              child: ColoredBox(color: fill, child: child),
            ),
          ),
        ),
      );
}

/// ظل ناعم مقصوص من تحت الزجاج، حتى لا يعتم الزجاج ولا يظهر له حدّ سفلي.
class _Shadow extends CustomPainter {
  const _Shadow();
  @override
  void paint(Canvas canvas, Size s) {
    final shape = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.height / 2));
    canvas.save();
    canvas.clipPath(Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & s).inflate(70))
      ..addRRect(shape));
    canvas.drawRRect(
        shape.shift(const Offset(0, 5)),
        Paint()
          ..color = const Color(0x2E180408)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Shadow o) => false;
}

class _Edge extends CustomPainter {
  _Edge(this.a);
  final double a;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.drawRRect(
        RRect.fromRectAndRadius(r.deflate(.5), Radius.circular(s.height / 2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [
            Colors.white.withValues(alpha: a),
            Colors.white.withValues(alpha: a * .12),
            Colors.white.withValues(alpha: a * .4),
          ], stops: const [0, .55, 1]).createShader(r));
  }

  @override
  bool shouldRepaint(_Edge o) => o.a != a;
}

/// مساحة تتركها الصفحات أسفلها حتى لا يغطي الشريط آخر عنصر.
double navSpace(BuildContext context) => MediaQuery.sizeOf(context).width >= kWide ? 0 : 74 + MediaQuery.viewPaddingOf(context).bottom;

/// شريط زجاجي عائم: العدسة تنساب إلى الخانة المختارة، وتكبر قليلاً عند الكبس.
class GlassNav extends StatefulWidget {
  const GlassNav({super.key, required this.names, required this.i, required this.onTap, this.badge = 0});
  final List<String> names;
  final int i, badge;
  final ValueChanged<int> onTap;
  @override
  State<GlassNav> createState() => _GlassNavState();
}

class _GlassNavState extends State<GlassNav> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 460), value: 1);
  late int _from = widget.i;
  int? _down;

  @override
  void didUpdateWidget(GlassNav old) {
    super.didUpdateWidget(old);
    if (old.i != widget.i) {
      _from = old.i;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.i, n = widget.names.length;
    final dark = !C.light;
    final ink = dark ? Colors.white : _wine;
    final rest = dark ? Colors.white.withValues(alpha: .72) : const Color(0xFF3B2A2F);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: Glass(
          fill: dark ? const Color(0xFF2A2125).withValues(alpha: .58) : Colors.white.withValues(alpha: .66),
          edge: dark ? .28 : .95,
          child: SizedBox(
            height: 50,
            child: LayoutBuilder(builder: (context, box) {
              const pad = 4.0;
              final w = (box.maxWidth - pad * 2) / n;
              return Stack(children: [
                AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) {
                    final fast = Curves.easeOutCubic.transform(_c.value), slow = Curves.easeInOutCubic.transform(_c.value);
                    final fwd = i > _from;
                    final d = (i - _from).toDouble();
                    final a = _from + d * (fwd ? slow : fast), b = _from + d * (fwd ? fast : slow);
                    return PositionedDirectional(
                      start: pad + a * w,
                      top: pad,
                      bottom: pad,
                      width: (b - a + 1) * w,
                      child: AnimatedScale(
                        scale: _down == i ? 1.06 : 1,
                        duration: const Duration(milliseconds: 160),
                        child: DecoratedBox(
                            decoration: ShapeDecoration(shape: const StadiumBorder(), color: ink.withValues(alpha: dark ? .14 : .09))),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: pad),
                  child: Row(children: [
                    for (var k = 0; k < n; k++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == k,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (_) => setState(() => _down = k),
                            onTapCancel: () => setState(() => _down = null),
                            onTap: () {
                              setState(() => _down = null);
                              widget.onTap(k);
                            },
                            child: AnimatedScale(
                              scale: _down == k ? .88 : 1,
                              duration: const Duration(milliseconds: 160),
                              curve: Curves.easeOut,
                              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Badge(
                                  isLabelVisible: k == n - 1 && widget.badge > 0,
                                  label: Text('${widget.badge}'),
                                  backgroundColor: dark ? C.thumbRing : _wine,
                                  textColor: dark ? _wine : Colors.white,
                                  child: LineIcon(k, color: i == k ? ink : rest, on: i == k, size: 21.5),
                                ),
                                const SizedBox(height: 1.5),
                                Text(widget.names[k],
                                    maxLines: 1,
                                    style: TextStyle(
                                        fontSize: 10,
                                        height: 1.1,
                                        color: i == k ? ink : rest,
                                        fontWeight: i == k ? FontWeight.w700 : FontWeight.w400)),
                              ]),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}
