import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/animation_model.dart';

class ContainerAnimation extends StatefulWidget {
  final AnimationModel animation;
  final int batteryLevel;

  const ContainerAnimation({
    super.key,
    required this.animation,
    required this.batteryLevel,
  });

  @override
  State<ContainerAnimation> createState() => _ContainerAnimationState();
}

class _ContainerAnimationState extends State<ContainerAnimation>
    with TickerProviderStateMixin {
  late AnimationController _waveCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _partCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _partCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _glowCtrl.dispose();
    _partCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_waveCtrl, _glowCtrl, _partCtrl]),
      builder: (context, _) {
        final fill = widget.batteryLevel / 100.0;
        final wave = _waveCtrl.value;
        final glow = _glowCtrl.value;
        final part = _partCtrl.value;
        final p = widget.animation.primaryColor;
        final s = widget.animation.secondaryColor;

        CustomPainter painter;
        Size sz;

        switch (widget.animation.type) {
          case AnimationType.candyJar:
            painter = _CandyJarPainter(
              fillLevel: fill,
              wavePhase: wave,
              glowOpacity: glow,
              primary: p,
              secondary: s,
            );
            sz = const Size(155, 290);
          case AnimationType.coffeeCup:
            painter = _CoffeeCupPainter(
              fillLevel: fill,
              wavePhase: wave,
              glowOpacity: glow,
              steamPhase: part,
              primary: p,
              secondary: s,
            );
            sz = const Size(190, 250);
          case AnimationType.beerGlass:
            painter = _BeerGlassPainter(
              fillLevel: fill,
              wavePhase: wave,
              glowOpacity: glow,
              bubblePhase: part,
              primary: p,
              secondary: s,
            );
            sz = const Size(155, 290);
          case AnimationType.fishTank:
            painter = _FishTankPainter(
              fillLevel: fill,
              wavePhase: wave,
              glowOpacity: glow,
              swimPhase: part,
              primary: p,
              secondary: s,
            );
            sz = const Size(250, 200);
          case AnimationType.bubbleTea:
            painter = _BubbleTeaPainter(
              fillLevel: fill,
              wavePhase: wave,
              glowOpacity: glow,
              bubblePhase: part,
              primary: p,
              secondary: s,
            );
            sz = const Size(155, 310);
          case AnimationType.potion:
            painter = _PotionPainter(
              fillLevel: fill,
              wavePhase: wave,
              glowOpacity: glow,
              bubblePhase: part,
              primary: p,
              secondary: s,
            );
            sz = const Size(160, 280);
          default:
            return const SizedBox.shrink();
        }

        return SizedBox(
          width: sz.width,
          height: sz.height + 50,
          child: Stack(
            children: [
              // Outer glow
              Positioned(
                left: 8,
                right: 8,
                top: 8,
                bottom: 46,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: p.withValues(alpha: glow * 0.55),
                        blurRadius: 32,
                        spreadRadius: 6,
                      ),
                      BoxShadow(
                        color: s.withValues(alpha: glow * 0.2),
                        blurRadius: 50,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                ),
              ),
              // Container drawing
              Positioned(
                top: 0,
                left: 0,
                width: sz.width,
                height: sz.height,
                child: CustomPaint(painter: painter, size: sz),
              ),
              // Percentage
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Text(
                  '${widget.batteryLevel}%',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: p, blurRadius: 14)],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// "?"?"? Candy Jar "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _CandyJarPainter extends CustomPainter {
  final double fillLevel, wavePhase, glowOpacity;
  final Color primary, secondary;

  static const _candyColors = [
    Color(0xFFFF6B6B),
    Color(0xFFFF8E53),
    Color(0xFFFFE66D),
    Color(0xFF7ED8A0),
    Color(0xFF88C0D0),
    Color(0xFFFF6EB4),
    Color(0xFFB388FF),
    Color(0xFFFFAA44),
  ];

  static final _candies = List.generate(
    22,
    (i) => [
      (i * 0.618034 * 0.72) % 0.72 + 0.14, // x fraction
      (i * 0.381966 * 0.88) % 0.88 + 0.04, // y fraction
      (i % 8).toDouble(), // color index
      5.5 + (i % 4) * 2.5, // radius
      (i % 2).toDouble(), // 0=circle 1=pill
      (i * 53.7) % (math.pi * 2), // rotation
    ],
  );

  const _CandyJarPainter({
    required this.fillLevel,
    required this.wavePhase,
    required this.glowOpacity,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final lidH = size.height * 0.075;
    final jL = size.width * 0.09;
    final jR = size.width * 0.91;
    final jT = lidH - 2;
    final jB = size.height;
    final jW = jR - jL;
    final jH = jB - jT;
    final fillY = jB - jH * fillLevel.clamp(0.0, 1.0);

    // Glow bg
    canvas.drawRRect(
      RRect.fromLTRBR(
        jL - 4,
        jT - 4,
        jR + 4,
        jB + 4,
        const Radius.circular(22),
      ),
      Paint()
        ..color = primary.withValues(alpha: glowOpacity * 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Clip to jar
    final jarRRect = RRect.fromLTRBR(jL, jT, jR, jB, const Radius.circular(18));
    canvas.save();
    canvas.clipRRect(jarRRect);

    // Dark interior background
    canvas.drawRRect(jarRRect, Paint()..color = Colors.black.withValues(alpha: 0.6));

    // Liquid fill
    if (fillLevel > 0.01) {
      final lPath = Path()..moveTo(jL, jB);
      lPath.lineTo(jL, fillY);
      for (int i = 0; i <= 24; i++) {
        final x = jL + jW * i / 24;
        final y =
            fillY +
            5.5 * math.sin((i / 24 * 2 * math.pi) + (wavePhase * 2 * math.pi));
        lPath.lineTo(x, y);
      }
      lPath.lineTo(jR, jB);
      lPath.close();
      canvas.drawPath(
        lPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [primary.withValues(alpha: 0.85), secondary.withValues(alpha: 0.65)],
          ).createShader(Rect.fromLTWH(jL, jT, jW, jH)),
      );
    }

    // Candies
    for (final c in _candies) {
      final cx = jL + jW * c[0];
      final cy = jT + jH * c[1];
      if (cy < fillY - 5) continue;
      final color = _candyColors[c[2].toInt()];
      final r = c[3];
      final isPill = c[4] > 0.5;
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(c[5]);
      if (isPill) {
        canvas.drawRRect(
          RRect.fromLTRBR(-r, -r * 0.48, r, r * 0.48, Radius.circular(r * 0.5)),
          Paint()..color = color,
        );
        canvas.drawRRect(
          RRect.fromLTRBR(
            -r * 0.12,
            -r * 0.48,
            r * 0.12,
            r * 0.48,
            Radius.circular(r * 0.5),
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.28),
        );
      } else {
        canvas.drawCircle(Offset.zero, r, Paint()..color = color);
        canvas.drawCircle(
          Offset(-r * 0.3, -r * 0.32),
          r * 0.26,
          Paint()..color = Colors.white.withValues(alpha: 0.5),
        );
      }
      canvas.restore();
    }

    canvas.restore();

    // Jar border
    canvas.drawRRect(
      jarRRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );

    // Glass shine
    final shine = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(jL + 9, jT + 16),
      Offset(jL + 9, jT + jH * 0.38),
      shine,
    );
    canvas.drawLine(
      Offset(jL + 16, jT + 16),
      Offset(jL + 16, jT + jH * 0.22),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Lid
    canvas.drawRRect(
      RRect.fromLTRBR(
        size.width * 0.04,
        0,
        size.width * 0.96,
        lidH,
        const Radius.circular(9),
      ),
      Paint()..color = primary.withValues(alpha: 0.9),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        size.width * 0.04,
        0,
        size.width * 0.96,
        lidH,
        const Radius.circular(9),
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    // Lid knob
    canvas.drawRRect(
      RRect.fromLTRBR(
        size.width * 0.38,
        -5.5,
        size.width * 0.62,
        1,
        const Radius.circular(4),
      ),
      Paint()..color = primary,
    );
  }

  @override
  bool shouldRepaint(_CandyJarPainter o) =>
      o.fillLevel != fillLevel ||
      o.wavePhase != wavePhase ||
      o.glowOpacity != glowOpacity;
}

// "?"?"? Coffee Cup "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _CoffeeCupPainter extends CustomPainter {
  final double fillLevel, wavePhase, glowOpacity, steamPhase;
  final Color primary, secondary;

  const _CoffeeCupPainter({
    required this.fillLevel,
    required this.wavePhase,
    required this.glowOpacity,
    required this.steamPhase,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Cup dimensions
    final topL = size.width * 0.08;
    final topR = size.width * 0.78;
    final topY = size.height * 0.14;
    final botL = size.width * 0.18;
    final botR = size.width * 0.68;
    final botY = size.height * 0.82;
    final cW = topR - topL;
    final cH = botY - topY;
    final fillY = botY - cH * fillLevel.clamp(0.0, 1.0);

    // Cup path
    final cupPath = Path()
      ..moveTo(topL, topY)
      ..lineTo(botL, botY - 8)
      ..quadraticBezierTo(botL, botY, botL + 8, botY)
      ..lineTo(botR - 8, botY)
      ..quadraticBezierTo(botR, botY, botR, botY - 8)
      ..lineTo(topR, topY)
      ..close();

    // Glow
    canvas.drawPath(
      cupPath,
      Paint()
        ..color = primary.withValues(alpha: glowOpacity * 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Clip & fill
    canvas.save();
    canvas.clipPath(cupPath);

    canvas.drawRect(
      Rect.fromLTRB(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF1A0B00),
    );

    if (fillLevel > 0.01) {
      // Coffee fill
      final fPath = Path()..moveTo(topL, botY);
      fPath.lineTo(topL, fillY);
      for (int i = 0; i <= 20; i++) {
        final x = topL + cW * i / 20;
        final y =
            fillY +
            4 * math.sin((i / 20 * 2 * math.pi) + (wavePhase * 2 * math.pi));
        fPath.lineTo(x, y);
      }
      fPath.lineTo(topR, botY);
      fPath.close();
      canvas.drawPath(
        fPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [primary.withValues(alpha: 0.9), primary.withValues(alpha: 0.65)],
          ).createShader(Rect.fromLTWH(topL, topY, cW, cH)),
      );

      // Cream/foam ring at surface
      if (fillLevel > 0.05) {
        final foamY = fillY - 1;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset((topL + topR) / 2, foamY),
            width: cW * 0.75,
            height: 9,
          ),
          Paint()..color = secondary.withValues(alpha: 0.4),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset((topL + topR) / 2, foamY),
            width: cW * 0.5,
            height: 6,
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.2),
        );
      }
    }
    canvas.restore();

    // Cup border
    canvas.drawPath(
      cupPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Handle (D-shape arc on right)
    final handleT = topY + cH * 0.28;
    final handleB = topY + cH * 0.68;
    final handleRadius = (handleB - handleT) / 2;
    canvas.drawArc(
      Rect.fromLTRB(topR - 2, handleT, topR + handleRadius * 1.8, handleB),
      -math.pi / 2,
      math.pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 5.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Saucer
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset((topL + topR) / 2, botY + 15),
        width: cW * 1.3,
        height: 16,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.1),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset((topL + topR) / 2, botY + 15),
        width: cW * 1.3,
        height: 16,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );

    // Steam lines above cup (3 wavy lines)
    if (fillLevel > 0.1) {
      final steamPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (int s = 0; s < 3; s++) {
        final sX = topL + cW * (0.25 + s * 0.25);
        final sPhase = (steamPhase + s * 0.33) % 1.0;
        final path = Path();
        path.moveTo(sX, topY - 8);
        for (int i = 1; i <= 10; i++) {
          final y = topY - 8 - i * 3.5;
          final x =
              sX +
              6 * math.sin((i / 10 * 2 * math.pi) + (sPhase * 2 * math.pi));
          if (i == 1) path.moveTo(sX, topY - 8);
          path.lineTo(x, y);
        }
        canvas.drawPath(
          path,
          steamPaint..color = Colors.white.withValues(alpha: 0.18 - s * 0.04),
        );
      }
    }

    // Cup shine
    canvas.drawLine(
      Offset(topL + 8, topY + 12),
      Offset(topL + 8, topY + cH * 0.35),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CoffeeCupPainter o) =>
      o.fillLevel != fillLevel ||
      o.wavePhase != wavePhase ||
      o.glowOpacity != glowOpacity ||
      o.steamPhase != steamPhase;
}

// "?"?"? Beer Glass "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _BeerGlassPainter extends CustomPainter {
  final double fillLevel, wavePhase, glowOpacity, bubblePhase;
  final Color primary, secondary;

  const _BeerGlassPainter({
    required this.fillLevel,
    required this.wavePhase,
    required this.glowOpacity,
    required this.bubblePhase,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Pint glass: wider at top
    final topL = size.width * 0.06;
    final topR = size.width * 0.94;
    final topY = size.height * 0.04;
    final botL = size.width * 0.18;
    final botR = size.width * 0.82;
    final botY = size.height * 0.88;
    final gW = topR - topL;
    final gH = botY - topY;
    final fillY = botY - gH * fillLevel.clamp(0.0, 1.0);

    // Glass path (trapezoid: wider at top)
    final glassPath = Path()
      ..moveTo(topL, topY)
      ..lineTo(botL, botY - 6)
      ..quadraticBezierTo(botL, botY, botL + 6, botY)
      ..lineTo(botR - 6, botY)
      ..quadraticBezierTo(botR, botY, botR, botY - 6)
      ..lineTo(topR, topY)
      ..close();

    // Base/foot
    final footL = size.width * 0.12;
    final footR = size.width * 0.88;
    canvas.drawRRect(
      RRect.fromLTRBR(
        footL,
        botY,
        footR,
        size.height,
        const Radius.circular(6),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.1),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        footL,
        botY,
        footR,
        size.height,
        const Radius.circular(6),
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.15)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );

    // Glow
    canvas.drawPath(
      glassPath,
      Paint()
        ..color = primary.withValues(alpha: glowOpacity * 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Clip & draw interior
    canvas.save();
    canvas.clipPath(glassPath);
    canvas.drawRect(
      Rect.fromLTRB(0, 0, size.width, size.height),
      Paint()..color = Colors.black.withValues(alpha: 0.5),
    );

    if (fillLevel > 0.01) {
      // Beer fill
      final fPath = Path()..moveTo(topL, botY);
      fPath.lineTo(topL, fillY);
      for (int i = 0; i <= 22; i++) {
        final x = topL + gW * i / 22;
        final y =
            fillY +
            5 * math.sin((i / 22 * 2 * math.pi) + (wavePhase * 2 * math.pi));
        fPath.lineTo(x, y);
      }
      fPath.lineTo(topR, botY);
      fPath.close();
      canvas.drawPath(
        fPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [secondary.withValues(alpha: 0.9), primary.withValues(alpha: 0.8)],
          ).createShader(Rect.fromLTWH(topL, topY, gW, gH)),
      );

      // Bubbles rising in beer
      final bubbleSeeds = [
        [0.25, 0.0],
        [0.45, 0.3],
        [0.65, 0.6],
        [0.35, 0.15],
        [0.55, 0.45],
        [0.75, 0.75],
        [0.2, 0.55],
        [0.8, 0.1],
      ];
      for (final b in bubbleSeeds) {
        final phase = (bubblePhase + b[1]) % 1.0;
        final bX = topL + gW * b[0];
        final bY = botY - gH * fillLevel * phase;
        if (bY < fillY) continue;
        final opacity = phase < 0.5 ? phase * 2 * 0.5 : (1 - phase) * 2 * 0.5;
        canvas.drawCircle(
          Offset(bX, bY),
          2.5,
          Paint()..color = Colors.white.withValues(alpha: opacity * 0.6),
        );
      }

      // Foam layer (white bumpy top)
      if (fillLevel > 0.06) {
        final foamY = fillY - 8;
        final foamPath = Path()..moveTo(topL, fillY + 2);
        for (int i = 0; i <= 16; i++) {
          final x = topL + gW * i / 16;
          final y =
              foamY +
              8 * math.sin((i / 16 * 3 * math.pi) + (wavePhase * math.pi));
          foamPath.lineTo(x, y);
        }
        foamPath.lineTo(topR, fillY + 2);
        foamPath.close();
        canvas.drawPath(
          foamPath,
          Paint()..color = Colors.white.withValues(alpha: 0.75),
        );

        // Foam texture dots
        for (int i = 0; i < 10; i++) {
          final fx = topL + gW * ((i * 0.618) % 1.0);
          canvas.drawCircle(
            Offset(fx, foamY + 2),
            3,
            Paint()..color = Colors.white.withValues(alpha: 0.5),
          );
        }
      }
    }

    canvas.restore();

    // Glass border
    canvas.drawPath(
      glassPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Glass shine
    canvas.drawLine(
      Offset(topL + 8, topY + 14),
      Offset(topL + 8, topY + gH * 0.4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_BeerGlassPainter o) =>
      o.fillLevel != fillLevel ||
      o.wavePhase != wavePhase ||
      o.glowOpacity != glowOpacity ||
      o.bubblePhase != bubblePhase;
}

// "?"?"? Fish Tank "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _FishTankPainter extends CustomPainter {
  final double fillLevel, wavePhase, glowOpacity, swimPhase;
  final Color primary, secondary;

  static const _fishColors = [
    Color(0xFFFF6B6B),
    Color(0xFFFFD700),
    Color(0xFFFF8C00),
  ];

  const _FishTankPainter({
    required this.fillLevel,
    required this.wavePhase,
    required this.glowOpacity,
    required this.swimPhase,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final frame = 10.0;
    final iL = frame;
    final iR = size.width - frame;
    final iT = frame;
    final iB = size.height - frame;
    final iW = iR - iL;
    final iH = iB - iT;

    // Sand strip at bottom (18% of interior)
    final sandH = iH * 0.18;
    final waterH = iH - sandH;
    final waterB = iT + waterH;
    final fillY = waterB - waterH * fillLevel.clamp(0.0, 1.0);

    // Tank outer frame
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, size.width, size.height, const Radius.circular(14)),
      Paint()..color = Colors.black.withValues(alpha: 0.7),
    );

    // Clip to interior
    final intRRect = RRect.fromLTRBR(iL, iT, iR, iB, const Radius.circular(8));
    canvas.save();
    canvas.clipRRect(intRRect);

    // Dark background
    canvas.drawRect(
      Rect.fromLTRB(iL, iT, iR, iB),
      Paint()..color = const Color(0xFF000A18),
    );

    // Sand
    canvas.drawRect(
      Rect.fromLTRB(iL, waterB, iR, iB),
      Paint()..color = const Color(0xFF8B7355),
    );
    // Sand pebbles
    for (int i = 0; i < 14; i++) {
      final px = iL + iW * ((i * 0.618) % 1.0);
      canvas.drawCircle(
        Offset(px, waterB + 5 + (i % 4) * 2.5),
        2.5 + (i % 3),
        Paint()
          ..color = Color.lerp(
            const Color(0xFFA0896A),
            const Color(0xFF6B5B3E),
            (i % 4) / 4,
          )!,
      );
    }

    // Seaweed (left + right corners)
    _drawSeaweed(
      canvas,
      iL + 14,
      waterB,
      iW * 0.1,
      wavePhase,
      const Color(0xFF2D8C4E),
    );
    _drawSeaweed(
      canvas,
      iR - 14,
      waterB,
      iW * 0.08,
      wavePhase + 0.4,
      const Color(0xFF3AA85F),
    );
    _drawSeaweed(
      canvas,
      iL + 28,
      waterB,
      iW * 0.07,
      wavePhase + 0.7,
      const Color(0xFF22703C),
    );

    // Water fill
    if (fillLevel > 0.01) {
      final fPath = Path()..moveTo(iL, waterB);
      fPath.lineTo(iL, fillY);
      for (int i = 0; i <= 22; i++) {
        final x = iL + iW * i / 22;
        final y =
            fillY +
            4.5 * math.sin((i / 22 * 2 * math.pi) + (wavePhase * 2 * math.pi));
        fPath.lineTo(x, y);
      }
      fPath.lineTo(iR, waterB);
      fPath.close();
      canvas.drawPath(
        fPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [primary.withValues(alpha: 0.45), secondary.withValues(alpha: 0.25)],
          ).createShader(Rect.fromLTWH(iL, iT, iW, iH)),
      );

      // Fish (only if below fill line)
      final fishData = [
        [swimPhase, 0.35, 18.0, 0],
        [(1.0 - swimPhase * 0.8) % 1.0, 0.6, 14.0, 1],
        [(swimPhase + 0.5) % 1.0, 0.48, 16.0, 2],
      ];
      for (int i = 0; i < fishData.length; i++) {
        final xFrac = fishData[i][0] as double;
        final yFrac = fishData[i][1] as double;
        final sz = fishData[i][2] as double;
        final colorIdx = fishData[i][3] as int;
        final fx = iL + iW * xFrac;
        final fy = iT + iH * yFrac;
        if (fy > fillY + 8 && fy < waterB - 8) {
          final facingRight = xFrac < 0.5;
          _drawFish(canvas, fx, fy, sz, _fishColors[colorIdx], facingRight);
        }
      }

      // Bubbles from bottom-right
      final bubbleSeeds = [0.0, 0.2, 0.45, 0.65, 0.85];
      for (final seed in bubbleSeeds) {
        final phase = (swimPhase * 1.2 + seed) % 1.0;
        final bX = iR - 20 + (seed * 18) - 9;
        final bY = waterB - waterH * fillLevel * phase;
        if (bY < fillY) continue;
        final opacity = phase < 0.4 ? phase / 0.4 * 0.5 : (1 - phase) * 0.5;
        canvas.drawCircle(
          Offset(bX, bY),
          2 + seed * 1.5,
          Paint()
            ..color = Colors.white.withValues(alpha: opacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }

    canvas.restore();

    // Tank frame border
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, size.width, size.height, const Radius.circular(14)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    // Frame top bar
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, size.width, frame + 4, const Radius.circular(14)),
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );
    // Glass shine
    canvas.drawLine(
      Offset(iL + 6, iT + 10),
      Offset(iL + 6, iT + iH * 0.4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.1)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawSeaweed(
    Canvas canvas,
    double x,
    double baseY,
    double height,
    double phase,
    Color color,
  ) {
    final path = Path()..moveTo(x, baseY);
    for (int i = 1; i <= 8; i++) {
      final y = baseY - height * i / 8;
      final dx = 7 * math.sin((i / 8 * 2 * math.pi) + (phase * 2 * math.pi));
      path.lineTo(x + dx, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.8)
        ..strokeWidth = 3.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawFish(
    Canvas canvas,
    double x,
    double y,
    double size,
    Color color,
    bool right,
  ) {
    // Body
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: size, height: size * 0.52),
      Paint()..color = color,
    );
    // Tail
    final tail = Path();
    final tx = right ? x - size * 0.38 : x + size * 0.38;
    tail.moveTo(tx, y);
    final tDir = right ? -1 : 1;
    tail.lineTo(tx + tDir * size * 0.38, y - size * 0.28);
    tail.lineTo(tx + tDir * size * 0.38, y + size * 0.28);
    tail.close();
    canvas.drawPath(tail, Paint()..color = color.withValues(alpha: 0.85));
    // Fin
    final finPath = Path();
    final fBaseX = right ? x + size * 0.05 : x - size * 0.05;
    finPath.moveTo(fBaseX, y - size * 0.22);
    finPath.quadraticBezierTo(
      fBaseX + (right ? size * 0.08 : -size * 0.08),
      y - size * 0.48,
      fBaseX + (right ? size * 0.18 : -size * 0.18),
      y - size * 0.22,
    );
    finPath.close();
    canvas.drawPath(finPath, Paint()..color = color.withValues(alpha: 0.65));
    // Eye
    final eyeX = right ? x + size * 0.22 : x - size * 0.22;
    canvas.drawCircle(
      Offset(eyeX, y - size * 0.04),
      size * 0.07,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(eyeX, y - size * 0.04),
      size * 0.035,
      Paint()..color = Colors.black,
    );
    // Shine on body
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          x + (right ? size * 0.05 : -size * 0.05),
          y - size * 0.1,
        ),
        width: size * 0.3,
        height: size * 0.15,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
  }

  @override
  bool shouldRepaint(_FishTankPainter o) =>
      o.fillLevel != fillLevel ||
      o.wavePhase != wavePhase ||
      o.glowOpacity != glowOpacity ||
      o.swimPhase != swimPhase;
}

// "?"?"? Bubble Tea "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _BubbleTeaPainter extends CustomPainter {
  final double fillLevel, wavePhase, glowOpacity, bubblePhase;
  final Color primary, secondary;

  const _BubbleTeaPainter({
    required this.fillLevel,
    required this.wavePhase,
    required this.glowOpacity,
    required this.bubblePhase,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Cup: slight taper, rounded bottom
    final topL = size.width * 0.1;
    final topR = size.width * 0.9;
    final topY = size.height * 0.12;
    final botL = size.width * 0.14;
    final botR = size.width * 0.86;
    final botY = size.height * 0.88;
    final cW = topR - topL;
    final cH = botY - topY;
    final fillY = botY - cH * fillLevel.clamp(0.0, 1.0);

    final cupPath = Path()
      ..moveTo(topL, topY)
      ..lineTo(botL, botY - 14)
      ..quadraticBezierTo(botL, botY, botL + 14, botY)
      ..lineTo(botR - 14, botY)
      ..quadraticBezierTo(botR, botY, botR, botY - 14)
      ..lineTo(topR, topY)
      ..close();

    // Glow
    canvas.drawPath(
      cupPath,
      Paint()
        ..color = primary.withValues(alpha: glowOpacity * 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Clip & interior
    canvas.save();
    canvas.clipPath(cupPath);
    canvas.drawRect(
      Rect.fromLTRB(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF1A0018),
    );

    if (fillLevel > 0.01) {
      // Milk tea liquid
      final fPath = Path()..moveTo(topL, botY);
      fPath.lineTo(topL, fillY);
      for (int i = 0; i <= 20; i++) {
        final x = topL + cW * i / 20;
        final y =
            fillY +
            4.5 * math.sin((i / 20 * 2 * math.pi) + (wavePhase * 2 * math.pi));
        fPath.lineTo(x, y);
      }
      fPath.lineTo(topR, botY);
      fPath.close();
      canvas.drawPath(
        fPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [primary.withValues(alpha: 0.85), secondary.withValues(alpha: 0.6)],
          ).createShader(Rect.fromLTWH(topL, topY, cW, cH)),
      );

      // Tapioca pearls at bottom
      final pearlSeeds = [
        [0.25, 0.94],
        [0.45, 0.96],
        [0.65, 0.93],
        [0.35, 0.97],
        [0.55, 0.95],
        [0.72, 0.97],
        [0.18, 0.96],
        [0.82, 0.94],
        [0.5, 0.98],
        [0.28, 0.92],
      ];
      for (final p in pearlSeeds) {
        final px = topL + cW * p[0];
        final py = topY + cH * p[1];
        if (py < fillY + 8) continue;
        canvas.drawCircle(
          Offset(px, py),
          5.5,
          Paint()..color = const Color(0xFF2A1000),
        );
        canvas.drawCircle(
          Offset(px - 1.5, py - 1.5),
          1.8,
          Paint()..color = Colors.white.withValues(alpha: 0.18),
        );
      }
    }

    canvas.restore();

    // Cup border
    canvas.drawPath(
      cupPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Glass shine
    canvas.drawLine(
      Offset(topL + 8, topY + 14),
      Offset(topL + 8, topY + cH * 0.35),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Dome lid
    final lidRect = Rect.fromLTRB(topL - 2, topY - 18, topR + 2, topY + 6);
    canvas.drawArc(
      lidRect,
      math.pi,
      math.pi,
      false,
      Paint()..color = Colors.white.withValues(alpha: 0.13),
    );
    canvas.drawArc(
      lidRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Straw (right side)
    final strawX = topL + cW * 0.72;
    canvas.drawRRect(
      RRect.fromLTRBR(
        strawX - 4,
        topY - size.height * 0.18,
        strawX + 4,
        botY - 10,
        const Radius.circular(3),
      ),
      Paint()..color = primary.withValues(alpha: 0.9),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        strawX - 4,
        topY - size.height * 0.18,
        strawX + 4,
        botY - 10,
        const Radius.circular(3),
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_BubbleTeaPainter o) =>
      o.fillLevel != fillLevel ||
      o.wavePhase != wavePhase ||
      o.glowOpacity != glowOpacity ||
      o.bubblePhase != bubblePhase;
}

// "?"?"? Potion "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _PotionPainter extends CustomPainter {
  final double fillLevel, wavePhase, glowOpacity, bubblePhase;
  final Color primary, secondary;

  const _PotionPainter({
    required this.fillLevel,
    required this.wavePhase,
    required this.glowOpacity,
    required this.bubblePhase,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Flask: narrow neck, round body
    final cx = size.width / 2;
    final neckW = size.width * 0.22;
    final neckT = size.height * 0.06;
    final neckB = size.height * 0.32;
    final bodyR = size.width * 0.42;
    final bodyCy = size.height * 0.65;

    // Build flask path: neck ?' shoulders ?' round body
    final flaskPath = Path();
    flaskPath.moveTo(cx - neckW / 2, neckT);
    flaskPath.lineTo(cx - neckW / 2, neckB);
    // Left shoulder curve
    flaskPath.quadraticBezierTo(
      cx - neckW / 2 - bodyR * 0.35,
      neckB + bodyR * 0.3,
      cx - bodyR,
      bodyCy,
    );
    // Left arc
    flaskPath.arcToPoint(
      Offset(cx + bodyR, bodyCy),
      radius: Radius.circular(bodyR),
      clockwise: false,
    );
    // Right shoulder curve
    flaskPath.quadraticBezierTo(
      cx + neckW / 2 + bodyR * 0.35,
      neckB + bodyR * 0.3,
      cx + neckW / 2,
      neckB,
    );
    flaskPath.lineTo(cx + neckW / 2, neckT);
    flaskPath.close();

    // Glow
    canvas.drawPath(
      flaskPath,
      Paint()
        ..color = primary.withValues(alpha: glowOpacity * 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // Clip & fill
    canvas.save();
    canvas.clipPath(flaskPath);
    canvas.drawRect(
      Rect.fromLTRB(0, 0, size.width, size.height),
      Paint()..color = Colors.black.withValues(alpha: 0.8),
    );

    // Fill level relative to body bottom
    final fillableH = (bodyCy + bodyR) - neckT;
    final fillY = (neckT + fillableH) - fillableH * fillLevel.clamp(0.0, 1.0);

    if (fillLevel > 0.01) {
      final fPath = Path()..moveTo(0, size.height);
      fPath.lineTo(0, fillY);
      for (int i = 0; i <= 24; i++) {
        final x = size.width * i / 24;
        final y =
            fillY +
            5 * math.sin((i / 24 * 2 * math.pi) + (wavePhase * 2 * math.pi));
        fPath.lineTo(x, y);
      }
      fPath.lineTo(size.width, size.height);
      fPath.close();
      canvas.drawPath(
        fPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [primary.withValues(alpha: 0.88), secondary.withValues(alpha: 0.65)],
          ).createShader(Rect.fromLTWH(0, neckT, size.width, fillableH)),
      );

      // Rising magic bubbles
      final bubbleSeeds = [
        [0.3, 0.0],
        [0.5, 0.25],
        [0.7, 0.5],
        [0.4, 0.75],
        [0.6, 0.15],
      ];
      for (final b in bubbleSeeds) {
        final phase = (bubblePhase + b[1]) % 1.0;
        final bX = cx + (b[0] - 0.5) * bodyR * 1.4;
        final bY = (bodyCy + bodyR) - (fillableH * fillLevel * 0.85) * phase;
        if (bY < fillY + 4) continue;
        final opacity = phase < 0.5 ? phase * 2 * 0.45 : (1 - phase) * 2 * 0.45;
        canvas.drawCircle(
          Offset(bX, bY),
          3.5,
          Paint()
            ..color = Colors.white.withValues(alpha: opacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }

      // Glowing surface shimmer
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, fillY),
          width: bodyR * 0.9,
          height: 10,
        ),
        Paint()..color = secondary.withValues(alpha: 0.28),
      );
    }
    canvas.restore();

    // Flask border
    canvas.drawPath(
      flaskPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Shine on body
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(cx - bodyR * 0.3, bodyCy - bodyR * 0.3),
        radius: bodyR * 0.35,
      ),
      -math.pi * 0.9,
      math.pi * 0.5,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Cork / stopper
    canvas.drawRRect(
      RRect.fromLTRBR(
        cx - neckW / 2 - 2,
        neckT - 16,
        cx + neckW / 2 + 2,
        neckT + 2,
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFD4A96A),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        cx - neckW / 2 - 2,
        neckT - 16,
        cx + neckW / 2 + 2,
        neckT + 2,
        const Radius.circular(4),
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    // Stars around the flask (decorative)
    final bodyRect2 = Rect.fromCircle(
      center: Offset(cx, bodyCy),
      radius: bodyR * 1.35,
    );
    final starPositions = [0.15, 0.42, 0.72, 0.88];
    for (final t in starPositions) {
      final angle = t * math.pi * 2;
      final sx = cx + bodyRect2.width / 2 * math.cos(angle);
      final sy = bodyCy + bodyRect2.height / 2 * math.sin(angle);
      canvas.drawCircle(
        Offset(sx, sy),
        2,
        Paint()..color = secondary.withValues(alpha: 0.35 + glowOpacity * 0.2),
      );
    }
  }

  @override
  bool shouldRepaint(_PotionPainter o) =>
      o.fillLevel != fillLevel ||
      o.wavePhase != wavePhase ||
      o.glowOpacity != glowOpacity ||
      o.bubblePhase != bubblePhase;
}
