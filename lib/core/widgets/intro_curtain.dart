import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import 'brand.dart';

/// Opening animation shown once per app launch, on top of the app:
///
/// 1. The logo fades in on a dark velvet curtain.
/// 2. A hair clipper buzzes up the middle, cutting a glowing gold seam.
/// 3. The curtain splits along the seam and slides open onto the app.
///
/// Tap to skip. Skipped entirely when the system asks for reduced motion.
class IntroCurtain extends StatefulWidget {
  const IntroCurtain({super.key, required this.onDone});

  final VoidCallback onDone;

  static const duration = Duration(milliseconds: 2900);

  @override
  State<IntroCurtain> createState() => _IntroCurtainState();
}

class _IntroCurtainState extends State<IntroCurtain>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: IntroCurtain.duration)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) widget.onDone();
        });

  // Timeline, as fractions of [IntroCurtain.duration].
  static const _logoIn = Interval(0, 0.16, curve: Curves.easeOutCubic);
  static const _rise = Interval(0.12, 0.62, curve: Curves.easeInOutCubic);
  static const _overlayOut = Interval(0.62, 0.72, curve: Curves.easeOut);
  static const _open = Interval(0.64, 1, curve: Curves.easeInOutCubic);
  static const _openAt = 0.64;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
    } else {
      // Wait for the logo (max 700 ms) so it's on the curtain from the start.
      Future.any([
        precacheImage(const AssetImage(AppImages.logo), context),
        Future<void>.delayed(const Duration(milliseconds: 700)),
      ]).whenComplete(() {
        if (mounted && !_c.isAnimating && _c.value == 0) _c.forward();
      });
    }
  }

  void _skip() {
    if (_c.value < _openAt) {
      _c.value = _openAt;
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skip,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          return AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final open = _open.transform(t);
              final shift = open * (size.width / 2 + 40);
              final face = _CurtainFace(logo: _logoIn.transform(t));
              return Stack(
                fit: StackFit.expand,
                children: [
                  _Half(
                    left: true,
                    size: size,
                    shift: shift,
                    open: open,
                    face: face,
                  ),
                  _Half(
                    left: false,
                    size: size,
                    shift: shift,
                    open: open,
                    face: face,
                  ),
                  if (t < 0.75)
                    IgnorePointer(
                      child: Opacity(
                        opacity: 1 - _overlayOut.transform(t),
                        child: CustomPaint(
                          size: size,
                          painter: _ClipperPainter(
                            t: t,
                            rise: _rise.transform(t),
                            gold: context.palette.gold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// One half of the curtain: the full face, clipped to its half, with a gold
/// trim on the inner edge and a shadow cast onto the app as it opens.
class _Half extends StatelessWidget {
  const _Half({
    required this.left,
    required this.size,
    required this.shift,
    required this.open,
    required this.face,
  });

  final bool left;
  final Size size;
  final double shift;
  final double open;
  final Widget face;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final half = size.width / 2;
    return Positioned(
      top: 0,
      bottom: 0,
      left: left ? -shift : half + shift,
      width: half,
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            if (open > 0)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6 * (1 - open)),
                blurRadius: 30,
                spreadRadius: 4,
              ),
          ],
        ),
        child: ClipRect(
          child: Stack(
            children: [
              OverflowBox(
                minWidth: size.width,
                maxWidth: size.width,
                alignment: left ? Alignment.centerLeft : Alignment.centerRight,
                child: face,
              ),
              // Gold trim along the cut edge, once the curtain parts.
              if (open > 0)
                Positioned(
                  top: 0,
                  bottom: 0,
                  width: 3,
                  left: left ? null : 0,
                  right: left ? 0 : null,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [p.goldDeep, p.gold, p.goldDeep],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Velvet folds, a soft spotlight and the logo.
class _CurtainFace extends StatelessWidget {
  const _CurtainFace({required this.logo});

  /// 0 → 1 logo entrance.
  final double logo;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1, 0),
              end: Alignment(-0.82, 0),
              tileMode: TileMode.mirror,
              colors: [Color(0xFF070707), Color(0xFF181614), Color(0xFF0C0B0A)],
              stops: [0, 0.55, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 0.9,
              colors: [
                p.gold.withValues(alpha: 0.10),
                Colors.black.withValues(alpha: 0),
                Colors.black.withValues(alpha: 0.55),
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
        ),
        Center(
          child: Opacity(
            opacity: logo,
            child: Transform.scale(
              scale: 0.92 + 0.08 * logo,
              child: const ShopLogo(height: 92),
            ),
          ),
        ),
      ],
    );
  }
}

/// The clipper, its cord, the seam it cuts and the sparks it throws.
class _ClipperPainter extends CustomPainter {
  _ClipperPainter({required this.t, required this.rise, required this.gold});

  final double t;
  final double rise;
  final Color gold;

  static const _w = 64.0;
  static const _h = 196.0;
  static const _ms = 2900.0;

  double _topAt(double r, Size s) =>
      s.height + 30 + (-_h - 60 - s.height - 30) * r;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final top = _topAt(rise, size);
    final cutY = (top + 6).clamp(0.0, size.height);

    // Seam: everything below the blade has been cut.
    if (rise > 0) {
      final seam = Rect.fromLTRB(cx - 1, cutY, cx + 1, size.height);
      canvas.drawRect(
        seam.inflate(5),
        Paint()
          ..color = gold.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawRect(seam, Paint()..color = const Color(0xFFFFF1D0));
    }

    _paintSparks(canvas, size, cx);

    if (top > size.height + 20 || top < -_h - 40) return;

    // Buzz: a fast, tiny side-to-side shake while it runs.
    final buzz = math.sin(t * _ms / 1000 * 2 * math.pi * 48) * 1.1;
    final x = cx - _w / 2 + buzz;

    // Cord trailing to the bottom of the screen.
    final cordStart = Offset(cx + buzz, top + _h - 4);
    final cord = Path()
      ..moveTo(cordStart.dx, cordStart.dy)
      ..cubicTo(
        cx + 26,
        cordStart.dy + 120,
        cx - 30,
        size.height - 80,
        cx + 10,
        size.height + 40,
      );
    canvas.drawPath(
      cord,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF050505),
    );
    canvas.drawPath(
      cord,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.12),
    );

    // Glow where the blade meets the curtain.
    canvas.drawCircle(
      Offset(cx, top + 8),
      46,
      Paint()
        ..shader =
            RadialGradient(
              colors: [gold.withValues(alpha: 0.45), gold.withValues(alpha: 0)],
            ).createShader(
              Rect.fromCircle(center: Offset(cx, top + 8), radius: 46),
            ),
    );

    canvas.save();
    canvas.translate(x, top);
    _paintClipper(canvas);
    canvas.restore();
  }

  void _paintSparks(Canvas canvas, Size size, double cx) {
    const n = 46;
    for (var i = 0; i < n; i++) {
      final spawnT = 0.14 + i * (0.44 / n);
      final age = (t - spawnT) * _ms / 1000; // seconds
      if (age < 0 || age > 0.8) continue;
      final r1 = _rand(i * 3.1);
      final r2 = _rand(i * 7.7);
      final r3 = _rand(i * 1.9);
      final spawnRise = _rise.transform(spawnT.clamp(0, 1));
      final y0 = _topAt(spawnRise, size) + 10;
      final vx = (r1 - 0.5) * 220;
      final vy = -40 - r2 * 120;
      final p = Offset(
        cx + (r3 - 0.5) * 40 + vx * age,
        y0 + vy * age + 0.5 * 1100 * age * age,
      );
      final fade = 1 - age / 0.8;
      final len = 3 + r2 * 5;
      final angle = r1 * math.pi;
      canvas.drawLine(
        p,
        p + Offset(math.cos(angle) * len, math.sin(angle) * len),
        Paint()
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round
          ..color = (i.isEven ? gold : const Color(0xFFFFF1D0)).withValues(
            alpha: 0.85 * fade,
          ),
      );
    }
  }

  static const _rise = Interval(0.12, 0.62, curve: Curves.easeInOutCubic);

  static double _rand(double seed) {
    final v = math.sin(seed * 12.9898) * 43758.5453;
    return v - v.floorToDouble();
  }

  void _paintClipper(Canvas canvas) {
    const steel = [
      Color(0xFFE9E9E9),
      Color(0xFF9A9A9A),
      Color(0xFFD5D5D5),
      Color(0xFF6E6E6E),
    ];

    // Comb blade with teeth.
    final blade = RRect.fromRectAndCorners(
      const Rect.fromLTWH(1, 0, _w - 2, 16),
      topLeft: const Radius.circular(3),
      topRight: const Radius.circular(3),
      bottomLeft: const Radius.circular(2),
      bottomRight: const Radius.circular(2),
    );
    canvas.drawRRect(
      blade,
      Paint()
        ..shader = const LinearGradient(
          colors: steel,
        ).createShader(const Rect.fromLTWH(0, 0, _w, 16)),
    );
    final teeth = Paint()
      ..color = const Color(0xFF2A2A2A)
      ..strokeWidth = 1.2;
    for (var tx = 4.0; tx < _w - 2; tx += 3.6) {
      canvas.drawLine(Offset(tx, 0), Offset(tx, 9), teeth);
    }

    // Gold cutting blade just under the comb.
    canvas.drawRect(
      const Rect.fromLTWH(4, 14, _w - 8, 6),
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFF8A6A35), gold, const Color(0xFF8A6A35)],
        ).createShader(const Rect.fromLTWH(4, 14, _w - 8, 6)),
    );

    // Neck.
    final neck = Path()
      ..moveTo(3, 20)
      ..lineTo(_w - 3, 20)
      ..lineTo(_w - 6, 34)
      ..lineTo(6, 34)
      ..close();
    canvas.drawPath(neck, Paint()..color = const Color(0xFF1C1C1C));

    // Body: a cylinder lit from the left.
    const bodyRect = Rect.fromLTWH(5, 28, _w - 10, _h - 36);
    final body = RRect.fromRectAndRadius(bodyRect, const Radius.circular(24));
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF3A3A3A),
            Color(0xFF5A5A5A),
            Color(0xFF1E1E1E),
            Color(0xFF0B0B0B),
          ],
          stops: [0, 0.25, 0.65, 1],
        ).createShader(bodyRect),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.08),
    );

    // Gold band.
    canvas.save();
    canvas.clipRRect(body);
    canvas.drawRect(
      const Rect.fromLTWH(0, 44, _w, 8),
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF8A6A35),
            gold,
            const Color(0xFFF3DDA8),
            const Color(0xFF6B5228),
          ],
          stops: const [0, 0.3, 0.45, 1],
        ).createShader(const Rect.fromLTWH(0, 44, _w, 8)),
    );

    // Grip ridges.
    for (var y = 122.0; y < _h - 26; y += 7) {
      canvas.drawLine(
        Offset(8, y),
        Offset(_w - 8, y),
        Paint()
          ..strokeWidth = 2
          ..color = Colors.black.withValues(alpha: 0.55),
      );
      canvas.drawLine(
        Offset(8, y + 2),
        Offset(_w - 8, y + 2),
        Paint()
          ..strokeWidth = 0.8
          ..color = Colors.white.withValues(alpha: 0.10),
      );
    }

    // Specular highlight.
    canvas.drawRect(
      const Rect.fromLTWH(15, 30, 4, _h - 40),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.restore();

    // Power switch.
    final sw = RRect.fromRectAndRadius(
      const Rect.fromLTWH(_w / 2 - 7, 68, 14, 30),
      const Radius.circular(7),
    );
    canvas.drawRRect(sw, Paint()..color = const Color(0xFF0A0A0A));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(_w / 2 - 5, 70, 10, 13),
        const Radius.circular(5),
      ),
      Paint()..color = gold,
    );

    // Tail cap.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(_w / 2 - 12, _h - 12, 24, 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF8A6A35),
    );
  }

  @override
  bool shouldRepaint(_ClipperPainter old) => old.t != t;
}
