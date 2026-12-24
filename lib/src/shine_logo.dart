import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Gold «G» logo with a light that runs along the stroke, then fades out.
///
/// One run takes [runTime]; with [loop] it starts again every [every].
/// Drawn in code over the sharp icon, so it stays crisp at any size.
class ShineLogo extends StatefulWidget {
  final double size;
  final bool loop;
  final Duration every;
  final Duration runTime;
  final Duration delay;
  /// الحرف وحده بلا مربع الأيقونة (رأس الصفحة).
  final bool bare;
  const ShineLogo({
    super.key,
    required this.size,
    this.bare = false,
    this.loop = true,
    this.every = const Duration(seconds: 6),
    this.runTime = const Duration(milliseconds: 2200),
    this.delay = const Duration(milliseconds: 300),
  });

  @override
  State<ShineLogo> createState() => _ShineLogoState();
}

class _ShineLogoState extends State<ShineLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  // Geometry of the G inside icon.png (fractions of the side).
  static const _cx = 0.508, _cy = 0.498, _r = 0.338;
  static const _start = -60.0 * math.pi / 180; // tail end, top right
  static const _sweep = 340.0 * math.pi / 180; // counter-clockwise run

  @override
  void initState() {
    super.initState();
    final total = widget.loop ? widget.every : widget.runTime + widget.delay;
    _c = AnimationController(vsync: this, duration: total);
    if (widget.loop) {
      _c.repeat();
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0..1 progress of the light inside the current cycle, or null when resting.
  double? _phase() {
    final ms = _c.value * _c.duration!.inMilliseconds - widget.delay.inMilliseconds;
    if (ms < 0 || ms > widget.runTime.inMilliseconds) return null;
    return ms / widget.runTime.inMilliseconds;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final Widget icon = widget.bare
        ? const Opacity(
            opacity: .8, child: Image(image: AssetImage('assets/brand/stroke.png'), fit: BoxFit.cover))
        : const Image(image: AssetImage('assets/brand/icon.png'), fit: BoxFit.cover);
    return SizedBox.square(
      dimension: s,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.bare ? 0 : s * 0.22),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final p = _phase();
            if (p == null) return icon;
            // Ease the run; fade in quickly, fade out smoothly at the end.
            final e = Curves.easeInOutCubic.transform(p);
            final head = _start - _sweep * e;
            final fade = (p < 0.12 ? p / 0.12 : (p > 0.7 ? (1 - p) / 0.3 : 1.0)).clamp(0.0, 1.0);
            final hx = (_cx + _r * math.cos(head)) * s, hy = (_cy + _r * math.sin(head)) * s;

            Widget litStroke(double sigma) {
              final w = ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => SweepGradient(
                  center: Alignment(_cx * 2 - 1, _cy * 2 - 1),
                  colors: const [
                    Colors.white,
                    Color(0xCCFFFFFF),
                    Color(0x00FFFFFF),
                    Color(0x00FFFFFF),
                    Colors.white,
                  ],
                  stops: const [0.0, 0.14, 0.38, 0.985, 1.0],
                  transform: GradientRotation(head),
                ).createShader(rect),
                child: const Image(image: AssetImage('assets/brand/stroke.png'), fit: BoxFit.cover),
              );
              return sigma == 0 ? w : ImageFiltered(imageFilter: _blur(sigma), child: w);
            }

            return Stack(fit: StackFit.expand, children: [
              icon,
              Opacity(
                opacity: fade,
                child: Stack(fit: StackFit.expand, children: [
                  litStroke(s * 0.035), // wide bloom
                  litStroke(s * 0.012), // tight bloom
                  litStroke(0), // sharp bright line
                  litStroke(0),
                  Positioned(
                    left: hx - s * 0.11,
                    top: hy - s * 0.11,
                    width: s * 0.22,
                    height: s * 0.22,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          Color(0xEEFFF8E6),
                          Color(0x33F5C76A),
                          Color(0x00F5C76A),
                        ], stops: [0.0, 0.3, 1.0]),
                      ),
                    ),
                  ),
                  CustomPaint(painter: _Sparks(e, s, head)),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

ImageFilter _blur(double sigma) => ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);

/// Small sparks left behind the head, drifting outward and fading.
class _Sparks extends CustomPainter {
  final double e, s, head;
  _Sparks(this.e, this.s, this.head);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    const n = 9;
    for (var i = 1; i <= n; i++) {
      final back = i * 0.045; // radians-fraction behind the head
      final a = head + back * 2 * math.pi * 0.35;
      final age = i / n;
      final drift = 1 + 0.05 * age + 0.02 * math.sin(i * 7.3);
      final x = (_ShineLogoState._cx + _ShineLogoState._r * drift * math.cos(a)) * s;
      final y = (_ShineLogoState._cy + _ShineLogoState._r * drift * math.sin(a)) * s - age * s * 0.02;
      final o = (1 - age) * (e < 0.98 ? 1.0 : 0.0);
      paint.color = Color.fromRGBO(255, 236, 190, o.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), s * (0.006 + 0.004 * ((i * 37) % 3) / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_Sparks old) => old.e != e || old.s != s;
}

/// Launch screen: the logo shines once, then the app fades in.
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  /// مرة واحدة لكل تشغيل، حتى لا تتكرر عند تبديل المظهر.
  static bool _shown = false;
  bool _done = _shown;
  @override
  void initState() {
    super.initState();
    if (_done) return;
    Future.delayed(const Duration(milliseconds: 2700), () {
      _shown = true;
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: _done
            ? widget.child
            : const ColoredBox(
                key: ValueKey('splash'),
                color: Color(0xFF16171B),
                child: Center(child: ShineLogo(size: 150, loop: false)),
              ),
      );
}
