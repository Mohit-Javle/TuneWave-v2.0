import 'dart:math' as math;
import 'package:flutter/material.dart';

enum WrappedAuraStyle {
  sonarPulse,
  thermalSwirl,
  limeCoralHeat,
  rainbowRipple,
  violetChemistry,
  crimsonMosaic,
  crateAurora,
  cyberFinale,
}

class ThermalAuraBackground extends StatefulWidget {
  final WrappedAuraStyle style;
  final Widget child;

  const ThermalAuraBackground({
    super.key,
    required this.style,
    required this.child,
  });

  @override
  State<ThermalAuraBackground> createState() => _ThermalAuraBackgroundState();
}

class _ThermalAuraBackgroundState extends State<ThermalAuraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF121214),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _ThermalAuraPainter(
                  style: widget.style,
                  progress: _controller.value,
                ),
              );
            },
          ),
          // Matte analog film grain overlay
          const IgnorePointer(
            child: CustomPaint(
              painter: _FilmGrainPainter(),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _ThermalAuraPainter extends CustomPainter {
  final WrappedAuraStyle style;
  final double progress;

  _ThermalAuraPainter({
    required this.style,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final drift = math.sin(progress * math.pi * 2) * 14.0;

    switch (style) {
      case WrappedAuraStyle.sonarPulse:
        _paintSonarBands(
          canvas,
          size,
          topCenter: Offset(w * 0.5, -h * 0.04 + drift * 0.3),
          bottomCenter: Offset(w * 0.5, h * 1.04 - drift * 0.3),
          palette: const [
            Color(0xFF7B4DFF),
            Color(0xFF39D2FF),
            Color(0xFF94C914),
            Color(0xFFFFC145),
          ],
        );
        break;
      case WrappedAuraStyle.thermalSwirl:
        _paintThermalBlob(
          canvas,
          Offset(w * 0.62 + drift, h * 0.04),
          w * 0.72,
          const [
            Color(0xFFFF3D2E),
            Color(0xFF93D500),
            Color(0xFF19D8FF),
            Color(0xFF7B4DFF),
          ],
        );
        _paintThermalBlob(
          canvas,
          Offset(w * 0.88 - drift, h * 0.45),
          w * 0.55,
          const [
            Color(0xFF00D4FF),
            Color(0xFF91D900),
            Color(0xFFFF422E),
          ],
        );
        _paintThermalBlob(
          canvas,
          Offset(w * 0.12 + drift * 0.6, h * 0.92),
          w * 0.65,
          const [
            Color(0xFF7C4DFF),
            Color(0xFFFF4A3D),
            Color(0xFF30E0FF),
          ],
        );
        break;
      case WrappedAuraStyle.limeCoralHeat:
        _paintThermalBlob(
          canvas,
          Offset(w * 0.25 + drift, h * 0.02),
          w * 0.78,
          const [
            Color(0xFF8BD800),
            Color(0xFF28E0FF),
            Color(0xFF7A4DFF),
            Color(0xFFFF473A),
          ],
        );
        _paintThermalBlob(
          canvas,
          Offset(w * 0.85 - drift, h * 0.96),
          w * 0.84,
          const [
            Color(0xFF28E0FF),
            Color(0xFF7A4DFF),
            Color(0xFFFF473A),
            Color(0xFF9AE000),
          ],
        );
        break;
      case WrappedAuraStyle.rainbowRipple:
        _paintConcentricWaveCorner(
          canvas,
          Offset(w * 0.42 + drift * 0.4, -h * 0.04),
          w * 0.78,
          const [
            Color(0xFFFF4028),
            Color(0xFF93E000),
            Color(0xFF23DEFF),
            Color(0xFF8347FF),
          ],
        );
        _paintConcentricWaveCorner(
          canvas,
          Offset(w * 0.78 - drift * 0.4, h * 1.02),
          w * 0.72,
          const [
            Color(0xFFFF7B3D),
            Color(0xFF29E3FF),
            Color(0xFF9DFF1A),
            Color(0xFF7C4DFF),
          ],
        );
        break;
      case WrappedAuraStyle.violetChemistry:
        _paintAmbientGlow(
          canvas,
          Offset(w * 0.5, h * 0.5),
          w * 0.75,
          const [
            Color(0xFF6B3DFF),
            Color(0xFF1EC8FF),
            Color(0xFFFF3D71),
          ],
          alpha: 0.42,
        );
        _paintAmbientGlow(
          canvas,
          Offset(w * 0.15 + drift, h * 0.96),
          w * 0.65,
          const [
            Color(0xFF5D35FF),
            Color(0xFF8F5BFF),
          ],
          alpha: 0.55,
        );
        break;
      case WrappedAuraStyle.crimsonMosaic:
        _paintAmbientGlow(
          canvas,
          Offset(w * 0.15 + drift * 0.5, h * 0.12),
          w * 0.75,
          const [
            Color(0xFFFF3F2E),
            Color(0xFFFF8C42),
            Color(0xFF6D2632),
          ],
          alpha: 0.38,
        );
        _paintAmbientGlow(
          canvas,
          Offset(w * 0.85 - drift * 0.5, h * 0.95),
          w * 0.7,
          const [
            Color(0xFFA8202D),
            Color(0xFF42121C),
          ],
          alpha: 0.42,
        );
        break;
      case WrappedAuraStyle.crateAurora:
        _paintThermalBlob(
          canvas,
          Offset(w * 0.82 - drift, h * 0.08),
          w * 0.76,
          const [
            Color(0xFF8DD900),
            Color(0xFF26DCFF),
            Color(0xFF7A4BFF),
            Color(0xFFFFA534),
          ],
        );
        _paintThermalBlob(
          canvas,
          Offset(w * 0.18 + drift, h * 0.94),
          w * 0.68,
          const [
            Color(0xFF94DC00),
            Color(0xFF33E2FF),
            Color(0xFF834DFF),
          ],
        );
        break;
      case WrappedAuraStyle.cyberFinale:
        _paintThermalBlob(
          canvas,
          Offset(w * 0.2 + drift, h * 0.06),
          w * 0.8,
          const [
            Color(0xFFFF5E2B),
            Color(0xFFFF007F),
            Color(0xFF7D3CFF),
          ],
        );
        _paintThermalBlob(
          canvas,
          Offset(w * 0.85 - drift, h * 0.92),
          w * 0.82,
          const [
            Color(0xFF1EE2FF),
            Color(0xFF9CFF1E),
            Color(0xFF7D3CFF),
          ],
        );
        break;
    }
  }

  void _paintSonarBands(
    Canvas canvas,
    Size size, {
    required Offset topCenter,
    required Offset bottomCenter,
    required List<Color> palette,
  }) {
    final maxR = size.width * 0.82;
    for (final center in [topCenter, bottomCenter]) {
      for (int i = 5; i >= 1; i--) {
        final frac = i / 5.0;
        final rx = maxR * frac * 0.92;
        final ry = size.height * 0.24 * frac;
        final rect = Rect.fromCenter(center: center, width: rx * 2, height: ry * 2);
        final color = palette[(i + 1) % palette.length];
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22 * (0.65 + (1 - frac) * 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18)
          ..color = color.withValues(alpha: 0.58 - (frac * 0.16));
        canvas.drawOval(rect, paint);
      }
      final corePaint = Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26)
        ..color = palette.last.withValues(alpha: 0.45);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: size.width * 0.36,
          height: size.height * 0.10,
        ),
        corePaint,
      );
    }
  }

  void _paintThermalBlob(
    Canvas canvas,
    Offset center,
    double radius,
    List<Color> colors,
  ) {
    final step = radius / colors.length;
    for (int i = colors.length - 1; i >= 0; i--) {
      final r = step * (i + 1.2);
      final paint = Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30)
        ..color = colors[i].withValues(alpha: 0.42);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: r * 1.9,
          height: r * 1.15,
        ),
        paint,
      );
    }
  }

  void _paintConcentricWaveCorner(
    Canvas canvas,
    Offset center,
    double radius,
    List<Color> colors,
  ) {
    for (int i = colors.length - 1; i >= 0; i--) {
      final r = radius * ((i + 1) / colors.length);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 26
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16)
        ..color = colors[i].withValues(alpha: 0.62);
      canvas.drawOval(
        Rect.fromCenter(center: center, width: r * 1.85, height: r * 1.05),
        paint,
      );
    }
  }

  void _paintAmbientGlow(
    Canvas canvas,
    Offset center,
    double radius,
    List<Color> colors, {
    double alpha = 0.4,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          ...colors.map((c) => c.withValues(alpha: alpha)),
          Colors.transparent,
        ],
      ).createShader(rect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _ThermalAuraPainter oldDelegate) {
    return oldDelegate.style != style ||
        (oldDelegate.progress - progress).abs() > 0.005;
  }
}

class _FilmGrainPainter extends CustomPainter {
  const _FilmGrainPainter();

  static final List<Offset> _dots = _generateDots();

  static List<Offset> _generateDots() {
    final rand = math.Random(2026);
    return List<Offset>.generate(
      900,
      (_) => Offset(rand.nextDouble(), rand.nextDouble()),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1.2;
    final darkPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.05)
      ..strokeWidth = 1.2;

    for (int i = 0; i < _dots.length; i++) {
      final p = Offset(_dots[i].dx * size.width, _dots[i].dy * size.height);
      canvas.drawCircle(p, 0.75, i.isEven ? lightPaint : darkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FilmGrainPainter oldDelegate) => false;
}

class IridescentLogoBadge extends StatelessWidget {
  final double size;

  const IridescentLogoBadge({super.key, this.size = 134});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const SweepGradient(
          colors: [
            Color(0xFFFFC13B),
            Color(0xFF7FA814),
            Color(0xFF28D6FF),
            Color(0xFF7B4DFF),
            Color(0xFFFF5F3A),
            Color(0xFFFFC13B),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7B4DFF).withValues(alpha: 0.45),
            blurRadius: 40,
            spreadRadius: 6,
          ),
          BoxShadow(
            color: const Color(0xFF93D500).withValues(alpha: 0.28),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.72,
          height: size * 0.72,
          padding: EdgeInsets.all(size * 0.12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF141417).withValues(alpha: 0.85),
          ),
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Icons.graphic_eq_rounded,
              color: Colors.white,
              size: size * 0.42,
            ),
          ),
        ),
      ),
    );
  }
}

enum ChromaticIconKind {
  dice,
  heart,
  lock,
  binoculars,
  clover,
  bolt,
  moon,
}

class Chromatic3DIcon extends StatelessWidget {
  final ChromaticIconKind kind;
  final double size;

  const Chromatic3DIcon({
    super.key,
    required this.kind,
    this.size = 160,
  });

  static ChromaticIconKind fromSoundStatus(String kindStr) {
    switch (kindStr) {
      case 'heart':
        return ChromaticIconKind.heart;
      case 'bolt':
        return ChromaticIconKind.bolt;
      case 'moon':
        return ChromaticIconKind.moon;
      case 'dice':
      default:
        return ChromaticIconKind.dice;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7D4CFF).withValues(alpha: 0.35),
            blurRadius: 42,
            spreadRadius: 4,
          ),
        ],
      ),
      child: CustomPaint(
        painter: _ChromaticIconPainter(kind: kind),
      ),
    );
  }
}

class _ChromaticIconPainter extends CustomPainter {
  final ChromaticIconKind kind;

  _ChromaticIconPainter({required this.kind});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    switch (kind) {
      case ChromaticIconKind.dice:
        _paintIsometricDice(canvas, size);
        break;
      case ChromaticIconKind.heart:
        _paintChromaticHeart(canvas, size);
        break;
      case ChromaticIconKind.lock:
        _paintGlyphOrb(canvas, center, w * 0.44, Icons.lock_rounded, const [
          Color(0xFF28E0FF),
          Color(0xFF7B4DFF),
          Color(0xFFFF466E),
        ]);
        break;
      case ChromaticIconKind.binoculars:
        _paintGlyphOrb(canvas, center, w * 0.44, Icons.visibility_rounded, const [
          Color(0xFFFFB74D),
          Color(0xFFFF3D5E),
          Color(0xFF73EC55),
        ]);
        break;
      case ChromaticIconKind.clover:
        _paintGlyphOrb(canvas, center, w * 0.44, Icons.spa_rounded, const [
          Color(0xFFFF4B4B),
          Color(0xFFFFC145),
          Color(0xFF2FE47E),
        ]);
        break;
      case ChromaticIconKind.bolt:
        _paintGlyphOrb(canvas, center, w * 0.44, Icons.bolt_rounded, const [
          Color(0xFFFFE042),
          Color(0xFFFF4B3E),
          Color(0xFF26E3FF),
        ]);
        break;
      case ChromaticIconKind.moon:
        _paintGlyphOrb(canvas, center, w * 0.44, Icons.nightlight_round, const [
          Color(0xFF9C7CFF),
          Color(0xFF2BE0FF),
          Color(0xFF96FF3D),
        ]);
        break;
    }
  }

  void _paintIsometricDice(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    final top = Offset(cx, cy - r);
    final topLeft = Offset(cx - r * 0.86, cy - r * 0.42);
    final topRight = Offset(cx + r * 0.86, cy - r * 0.42);
    final mid = Offset(cx, cy + r * 0.08);
    final botLeft = Offset(cx - r * 0.86, cy + r * 0.48);
    final botRight = Offset(cx + r * 0.86, cy + r * 0.48);
    final bottom = Offset(cx, cy + r * 1.0);

    // Top face (crimson/coral metallic)
    final topFace = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(topRight.dx, topRight.dy)
      ..lineTo(mid.dx, mid.dy)
      ..lineTo(topLeft.dx, topLeft.dy)
      ..close();
    canvas.drawPath(
      topFace,
      Paint()
        ..shader = LinearGradient(
          colors: const [Color(0xFFFF3A44), Color(0xFFFF7D5E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );

    // Left face (cyan/violet iridescent)
    final leftFace = Path()
      ..moveTo(topLeft.dx, topLeft.dy)
      ..lineTo(mid.dx, mid.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(botLeft.dx, botLeft.dy)
      ..close();
    canvas.drawPath(
      leftFace,
      Paint()
        ..shader = LinearGradient(
          colors: const [
            Color(0xFFFF6E7F),
            Color(0xFF28D6FF),
            Color(0xFF4259FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );

    // Right face (emerald/neon lime metallic)
    final rightFace = Path()
      ..moveTo(mid.dx, mid.dy)
      ..lineTo(topRight.dx, topRight.dy)
      ..lineTo(botRight.dx, botRight.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..close();
    canvas.drawPath(
      rightFace,
      Paint()
        ..shader = LinearGradient(
          colors: const [
            Color(0xFF009B3E),
            Color(0xFF17662B),
            Color(0xFF93F03B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );

    // Specular edge highlight
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = Colors.white.withValues(alpha: 0.48);
    canvas.drawLine(topLeft, mid, edgePaint);
    canvas.drawLine(mid, topRight, edgePaint);
    canvas.drawLine(mid, bottom, edgePaint);

    // Dark recessed icons on faces (flame, heart, bolt)
    final cutoutPaint = Paint()..color = const Color(0xFF0E0F12);
    // Heart on left face
    final hc = Offset(cx - r * 0.42, cy + r * 0.25);
    final hr = r * 0.22;
    final heartPath = Path()
      ..moveTo(hc.dx, hc.dy + hr * 0.75)
      ..cubicTo(hc.dx - hr * 1.2, hc.dy + hr * 0.1, hc.dx - hr * 0.8, hc.dy - hr * 0.9, hc.dx, hc.dy - hr * 0.25)
      ..cubicTo(hc.dx + hr * 0.8, hc.dy - hr * 0.9, hc.dx + hr * 1.2, hc.dy + hr * 0.1, hc.dx, hc.dy + hr * 0.75);
    canvas.drawPath(heartPath, cutoutPaint);

    // Bolt on right face
    final bc = Offset(cx + r * 0.42, cy + r * 0.24);
    final br = r * 0.26;
    final boltPath = Path()
      ..moveTo(bc.dx + br * 0.15, bc.dy - br)
      ..lineTo(bc.dx - br * 0.55, bc.dy + br * 0.08)
      ..lineTo(bc.dx - br * 0.02, bc.dy + br * 0.08)
      ..lineTo(bc.dx - br * 0.22, bc.dy + br)
      ..lineTo(bc.dx + br * 0.55, bc.dy - br * 0.08)
      ..lineTo(bc.dx + br * 0.02, bc.dy - br * 0.08)
      ..close();
    canvas.drawPath(boltPath, cutoutPaint);

    // Flame oval on top face
    final tc = Offset(cx, cy - r * 0.44);
    canvas.drawOval(
      Rect.fromCenter(center: tc, width: r * 0.56, height: r * 0.34),
      cutoutPaint,
    );
  }

  void _paintChromaticHeart(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.38;

    for (int layer = 2; layer >= 0; layer--) {
      final dy = layer * (r * 0.22);
      final heartPath = Path()
        ..moveTo(cx, cy + r * 0.8 + dy)
        ..cubicTo(cx - r * 1.35, cy + r * 0.15 + dy, cx - r * 1.05, cy - r * 0.95 + dy, cx, cy - r * 0.35 + dy)
        ..cubicTo(cx + r * 1.05, cy - r * 0.95 + dy, cx + r * 1.35, cy + r * 0.15 + dy, cx, cy + r * 0.8 + dy)
        ..close();

      final paint = Paint()
        ..shader = LinearGradient(
          colors: layer == 0
              ? const [Color(0xFF2AF598), Color(0xFF009EFD), Color(0xFFFF3D5E)]
              : const [Color(0xFFFF3D2E), Color(0xFF0D8E45), Color(0xFF7B4DFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset(cx, cy + dy), radius: r));
      canvas.drawPath(heartPath, paint);
      canvas.drawPath(
        heartPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = Colors.white.withValues(alpha: 0.42),
      );
    }
  }

  void _paintGlyphOrb(
    Canvas canvas,
    Offset center,
    double radius,
    IconData icon,
    List<Color> colors,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = SweepGradient(colors: [...colors, colors.first]).createShader(rect);
    canvas.drawCircle(center, radius, paint);

    canvas.drawCircle(
      center,
      radius * 0.82,
      Paint()..color = const Color(0xFF15161B).withValues(alpha: 0.55),
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: radius * 1.05,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white.withValues(alpha: 0.92),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _ChromaticIconPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

class TradingCardSpecklePainter extends CustomPainter {
  const TradingCardSpecklePainter();

  static final List<Offset> _specks = _generateSpecks();

  static List<Offset> _generateSpecks() {
    final rand = math.Random(91);
    return List<Offset>.generate(
      260,
      (_) => Offset(rand.nextDouble(), rand.nextDouble()),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cyanPaint = Paint()..color = const Color(0xFF7BE9FF).withValues(alpha: 0.22);
    final whitePaint = Paint()..color = Colors.white.withValues(alpha: 0.20);
    for (int i = 0; i < _specks.length; i++) {
      final p = Offset(_specks[i].dx * size.width, _specks[i].dy * size.height);
      canvas.drawCircle(p, i % 5 == 0 ? 1.3 : 0.85, i % 3 == 0 ? cyanPaint : whitePaint);
    }
  }

  @override
  bool shouldRepaint(covariant TradingCardSpecklePainter oldDelegate) => false;
}

class FoilPackCrimpPainter extends CustomPainter {
  const FoilPackCrimpPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1.0;
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.14)
      ..strokeWidth = 1.0;

    for (double y = 3; y <= 14; y += 3.5) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
      canvas.drawLine(Offset(0, y + 1.4), Offset(size.width, y + 1.4), shadowPaint);

      final by = size.height - y;
      canvas.drawLine(Offset(0, by), Offset(size.width, by), linePaint);
      canvas.drawLine(Offset(0, by - 1.4), Offset(size.width, by - 1.4), shadowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant FoilPackCrimpPainter oldDelegate) => false;
}

class FourPointStarBadge extends StatelessWidget {
  final double size;
  const FourPointStarBadge({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FourPointStarPainter()),
    );
  }
}

class _FourPointStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = size.width / 2;
    final ry = size.height / 2;

    final path = Path()
      ..moveTo(cx, 0)
      ..quadraticBezierTo(cx, cy, size.width, cy)
      ..quadraticBezierTo(cx, cy, cx, size.height)
      ..quadraticBezierTo(cx, cy, 0, cy)
      ..quadraticBezierTo(cx, cy, cx, 0)
      ..close();

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF42E8FF),
            Color(0xFFFFA149),
            Color(0xFF834DFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.7),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      math.min(rx, ry) * 0.18,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _FourPointStarPainter oldDelegate) => false;
}

