import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Gold «A» logo with a light that runs along the stroke, then fades out.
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

  // Geometry of the A inside icon.png (fractions of the side).
  static const _cx = 0.508, _cy = 0.498;
  static const _apex = Offset(0.543, 0.160);
  static const _start = 0.76 * math.pi; // the tail tip, bottom left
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

  /// 0..1 progress of a part that starts [from] ms into the cycle, or null outside it.
  double? _phase(int from, int length) {
    final ms = _c.value * _c.duration!.inMilliseconds - from;
    if (ms < 0 || ms > length) return null;
    return ms / length;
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
            final p = _phase(widget.delay.inMilliseconds, widget.runTime.inMilliseconds);
            // The glint on the apex comes as the light leaves.
            final g = _phase(widget.delay.inMilliseconds + widget.runTime.inMilliseconds - 450, 700);
            if (p == null && g == null) return icon;

            Widget? light;
            if (p != null) {
              // Ease the run; fade in quickly, fade out smoothly at the end.
              final head = _start - _sweep * Curves.easeInOutCubic.transform(p);
              final fade = (p < 0.12 ? p / 0.12 : (p > 0.7 ? (1 - p) / 0.3 : 1.0)).clamp(0.0, 1.0);
              Widget litStroke(double sigma) {
                final w = ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => SweepGradient(
                    center: const Alignment(_cx * 2 - 1, _cy * 2 - 1),
                    colors: const [
                      Color(0x00FFFFFF),
                      Colors.white,
                      Color(0xCCFFFFFF),
                      Color(0x00FFFFFF),
                      Color(0x00FFFFFF),
                    ],
                    stops: const [0.0, 0.02, 0.16, 0.46, 1.0],
                    transform: GradientRotation(head),
                  ).createShader(rect),
                  child: const Image(image: AssetImage('assets/brand/stroke.png'), fit: BoxFit.cover),
                );
                return sigma == 0 ? w : ImageFiltered(imageFilter: _blur(sigma), child: w);
              }

              light = Opacity(
                opacity: fade,
                child: Stack(fit: StackFit.expand, children: [
                  litStroke(s * 0.03), // wide bloom
                  litStroke(s * 0.01), // tight bloom
                  litStroke(0), // sharp bright line
                ]),
              );
            }

            return Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
              icon,
              ?light,
              if (g != null) CustomPaint(painter: _Glint(g, _apex * s)),
            ]);
          },
        ),
      ),
    );
  }
}

ImageFilter _blur(double sigma) => ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);

/// A soft glint with three fine sparks rising from the top of the letter.
class _Glint extends CustomPainter {
  final double t;
  final Offset at;
  _Glint(this.t, this.at);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final a = math.sin(math.pi * t);
    final r = s * 0.18;
    canvas.drawCircle(
      at,
      r,
      Paint()
        ..shader = RadialGradient(colors: [
          Color.fromRGBO(255, 248, 230, 0.8 * a),
          Color.fromRGBO(245, 199, 106, 0.2 * a),
          const Color(0x00F5C76A),
        ], stops: const [0.0, 0.3, 1.0]).createShader(Rect.fromCircle(center: at, radius: r)),
    );
    final out = 0.5 - math.cos(math.pi * t) / 2;
    final paint = Paint()..color = Color.fromRGBO(255, 236, 190, 0.9 * a);
    for (final (dx, dy, size) in const [(0.068, -0.044, 0.0068), (0.100, 0.012, 0.0048), (0.036, -0.088, 0.004)]) {
      canvas.drawCircle(at + Offset(dx, dy) * s * out, s * size, paint);
    }
  }

  @override
  bool shouldRepaint(_Glint old) => old.t != t || old.at != at;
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
    Future.delayed(const Duration(milliseconds: 2800), () {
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
                color: C.brand,
                child: Center(child: ShineLogo(size: 150, loop: false)),
              ),
      );
}
