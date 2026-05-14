import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/animation_model.dart';

// Returns the unique full-screen animation widget for each type
Widget buildWallpaper({
  required AnimationModel animation,
  required double cycle,
  required double pulse,
  required double fast,
}) {
  // GIF tabanlı temalar ?" Image.asset ile göster
  if (animation.isGif) {
    return SizedBox.expand(
      child: Image.asset(
        animation.gifAssetPath!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      ),
    );
  }

  switch (animation.type) {
    case AnimationType.neon:
      return CustomPaint(
        painter: _CircuitBoardPainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.pulse:
      return CustomPaint(
        painter: _RadarRingsPainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.spark:
      return CustomPaint(
        painter: _LightningStormPainter(
          cycle: cycle,
          fast: fast,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.matrix:
      return CustomPaint(
        painter: _MatrixRainPainter(
          cycle: cycle,
          primary: animation.primaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.plasma:
      return CustomPaint(
        painter: _PlasmaBallPainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.hologram:
      return CustomPaint(
        painter: _HologramPainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.fire:
      return CustomPaint(
        painter: _FirePainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.wave:
      return CustomPaint(
        painter: _OceanNightPainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.glow:
      return CustomPaint(
        painter: _NebulaPainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.aurora:
      return CustomPaint(
        painter: _AuroraPainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.lavaLamp:
      return CustomPaint(
        painter: _LavaLampPainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    case AnimationType.neonSunset:
      return CustomPaint(
        painter: _RetrowavePainter(
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    // "?"? iPhone "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?
    case AnimationType.iosBattery:
    case AnimationType.magSafe:
    case AnimationType.proMax:
    case AnimationType.dynamicIsland:
    case AnimationType.titanium:
    case AnimationType.appleGlass:
      return CustomPaint(
        painter: _iPhoneScenePainter(
          type: animation.type,
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    // "?"? DoYa "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?
    case AnimationType.rain:
    case AnimationType.forest:
    case AnimationType.cherryBlossom:
    case AnimationType.thunderStorm:
    case AnimationType.snowfall:
    case AnimationType.tropicalSunset:
      return CustomPaint(
        painter: _NatureScenePainter(
          type: animation.type,
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    // "?"? Uzay "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?
    case AnimationType.starField:
    case AnimationType.galaxy:
    case AnimationType.blackHole:
    case AnimationType.nebula2:
    case AnimationType.comet:
    case AnimationType.milkyWay:
      return CustomPaint(
        painter: _CosmicScenePainter(
          type: animation.type,
          cycle: cycle,
          pulse: pulse,
          primary: animation.primaryColor,
          secondary: animation.secondaryColor,
        ),
        child: const SizedBox.expand(),
      );
    // GIF tabanlı kategoriler ?" isGif bloYu halleder
    case AnimationType.kapibaraKahve:
    case AnimationType.kapibaraDans:
    case AnimationType.kapibaraEkip:
    case AnimationType.kapibaraPara:
    case AnimationType.ninjaSavasci:
    case AnimationType.geceNinja:
    case AnimationType.ninjaHareket:
    case AnimationType.dovusNinja:
    case AnimationType.ninjaKosuyor:
    case AnimationType.ninjaGolge:
    case AnimationType.powerGlow1:
    case AnimationType.powerGlow2:
    case AnimationType.powerGlow3:
    case AnimationType.powerGlow4:
    case AnimationType.powerGlow5:
    case AnimationType.powerGlow6:
    // Fun category ?" container widgets handled separately
    default:
      return Container(color: Colors.black);
  }
}

// "?"?"? 1. NEON GLOW ?" Circuit Board "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _CircuitBoardPainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  static final _rng = math.Random(42);
  static late List<_Trace> _traces;
  static bool _tracesBuilt = false;

  _CircuitBoardPainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  static void _buildTraces(Size size) {
    if (_tracesBuilt) return;
    _traces = [];
    const cols = 7;
    const rows = 14;
    final cw = size.width / cols;
    final rh = size.height / rows;
    final seededRng = math.Random(42);

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (seededRng.nextDouble() < 0.55) {
          final horizontal = seededRng.nextBool();
          final x0 = c * cw;
          final y0 = r * rh;
          final len = (1 + seededRng.nextInt(3)) * (horizontal ? cw : rh);
          _traces.add(
            _Trace(
              start: Offset(x0, y0),
              end: horizontal ? Offset(x0 + len, y0) : Offset(x0, y0 + len),
              phase: seededRng.nextDouble(),
            ),
          );
        }
      }
    }
    _tracesBuilt = true;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _buildTraces(size);

    // Dark background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF020B0E),
    );

    // Grid dots
    const step = 44.0;
    final dotPaint = Paint()..color = primary.withValues(alpha: 0.12);
    for (double x = 0; x <= size.width; x += step) {
      for (double y = 0; y <= size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }

    // Traces
    for (final t in _traces) {
      final p = Paint()
        ..color = primary.withValues(alpha: 0.14)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(t.start, t.end, p);

      // Animated pulse on trace
      final pulsePos = (cycle + t.phase) % 1.0;
      final px = t.start.dx + (t.end.dx - t.start.dx) * pulsePos;
      final py = t.start.dy + (t.end.dy - t.start.dy) * pulsePos;
      final opacity = math.sin(pulsePos * math.pi) * (0.6 + pulse * 0.4);
      canvas.drawCircle(
        Offset(px, py),
        4,
        Paint()
          ..color = primary.withValues(alpha: opacity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(
        Offset(px, py),
        2,
        Paint()..color = Colors.white.withValues(alpha: opacity * 0.8),
      );
    }

    // Junction nodes
    for (double x = 0; x <= size.width; x += step) {
      for (double y = 0; y <= size.height; y += step) {
        if (_rng.nextDouble() < 0.3) {
          canvas.drawCircle(
            Offset(x, y),
            3.5,
            Paint()
              ..color = primary.withValues(alpha: 0.25 + pulse * 0.15)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
          );
          canvas.drawCircle(
            Offset(x, y),
            1.8,
            Paint()..color = primary.withValues(alpha: 0.6),
          );
        }
      }
    }

    // Central glow
    final cx = size.width / 2;
    final cy = size.height * 0.45;
    canvas.drawCircle(
      Offset(cx, cy),
      80 + pulse * 20,
      Paint()
        ..color = primary.withValues(alpha: pulse * 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      30 + pulse * 8,
      Paint()
        ..color = primary.withValues(alpha: 0.12 + pulse * 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
  }

  @override
  bool shouldRepaint(_CircuitBoardPainter o) =>
      o.cycle != cycle || o.pulse != pulse || o.primary != primary;
}

class _Trace {
  final Offset start, end;
  final double phase;
  const _Trace({required this.start, required this.end, required this.phase});
}

// "?"?"? 2. PULSE WAVE ?" Radar Rings "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _RadarRingsPainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  _RadarRingsPainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.black,
    );

    final cx = size.width / 2;
    final cy = size.height * 0.44;
    final maxR = size.width * 0.85;

    // Star field
    final rng = math.Random(7);
    for (int i = 0; i < 80; i++) {
      final sx = rng.nextDouble() * size.width;
      final sy = rng.nextDouble() * size.height;
      final sr = rng.nextDouble() < 0.15 ? 1.5 : 0.8;
      canvas.drawCircle(
        Offset(sx, sy),
        sr,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.15 + rng.nextDouble() * 0.2),
      );
    }

    // Expanding rings (8 rings staggered)
    for (int i = 0; i < 8; i++) {
      final phase = (cycle + i / 8.0) % 1.0;
      final r = phase * maxR;
      final opacity = (1 - phase) * 0.6;
      final color = Color.lerp(primary, secondary, phase)!;

      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..color = color.withValues(alpha: opacity * 0.15)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );

      // Dots on ring (4 cardinal)
      for (int d = 0; d < 4; d++) {
        final angle = d * math.pi / 2 + cycle * math.pi * 2;
        final dx = cx + r * math.cos(angle);
        final dy = cy + r * math.sin(angle);
        canvas.drawCircle(
          Offset(dx, dy),
          3 * (1 - phase),
          Paint()..color = color.withValues(alpha: opacity * 0.9),
        );
      }
    }

    // Sweeping radar line
    final sweepAngle = cycle * math.pi * 2;
    for (int i = 0; i < 30; i++) {
      final a = sweepAngle - i * 0.05;
      final fade = (1 - i / 30.0) * 0.35;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + maxR * math.cos(a), cy + maxR * math.sin(a)),
        Paint()
          ..color = primary.withValues(alpha: fade)
          ..strokeWidth = 1.5,
      );
    }

    // Center core
    canvas.drawCircle(
      Offset(cx, cy),
      12 + pulse * 4,
      Paint()
        ..color = primary.withValues(alpha: 0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      6,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      100,
      Paint()
        ..color = primary.withValues(alpha: pulse * 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );

    // Cross-hair lines
    final crossPaint = Paint()
      ..color = primary.withValues(alpha: 0.2)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), crossPaint);
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), crossPaint);
  }

  @override
  bool shouldRepaint(_RadarRingsPainter o) =>
      o.cycle != cycle || o.pulse != pulse;
}

// "?"?"? 3. SPARK STORM ?" Lightning "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _LightningStormPainter extends CustomPainter {
  final double cycle, fast;
  final Color primary, secondary;

  static final List<List<double>> _seeds = [
    [0.5, 0.3, 0.0],
    [0.2, 0.5, 0.2],
    [0.8, 0.4, 0.4],
    [0.35, 0.6, 0.6],
    [0.65, 0.25, 0.8],
    [0.5, 0.7, 0.1],
  ];

  _LightningStormPainter({
    required this.cycle,
    required this.fast,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background: dark purple
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF06000F),
    );

    // Ambient glow
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.1),
          radius: 0.7,
          colors: [primary.withValues(alpha: 0.08), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final rng = math.Random(42);

    for (final s in _seeds) {
      final phase = (fast * 2.5 + s[2]) % 1.0;
      // Bolt is visible in first 35% of its phase
      final visible = phase < 0.35;
      if (!visible) continue;
      final opacity = phase < 0.08 ? phase / 0.08 : (0.35 - phase) / 0.27;
      final sx = size.width * s[0];
      final sy = size.height * s[1];

      // Draw branching bolt from sx,sy upward
      _drawBolt(
        canvas,
        Offset(sx, sy),
        Offset(sx + (rng.nextDouble() - 0.5) * 80, sy - size.height * 0.35),
        primary,
        secondary,
        opacity,
        rng,
        4,
      );
    }

    // Ambient sparks
    final rng2 = math.Random((fast * 100).toInt());
    for (int i = 0; i < 18; i++) {
      final sx = rng2.nextDouble() * size.width;
      final sy = rng2.nextDouble() * size.height;
      final op = rng2.nextDouble() * 0.5;
      canvas.drawCircle(
        Offset(sx, sy),
        1.5 + rng2.nextDouble() * 2,
        Paint()
          ..color = primary.withValues(alpha: op)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    // Main central bolt (always)
    final boltPhase = (cycle * 3) % 1.0;
    if (boltPhase < 0.5) {
      final op = boltPhase < 0.1 ? boltPhase / 0.1 : (0.5 - boltPhase) / 0.4;
      _drawBolt(
        canvas,
        Offset(size.width / 2, size.height * 0.15),
        Offset(size.width / 2 + 20, size.height * 0.7),
        primary,
        secondary,
        op * 0.9,
        math.Random((boltPhase * 10).toInt()),
        5,
      );
    }
  }

  void _drawBolt(
    Canvas canvas,
    Offset from,
    Offset to,
    Color p,
    Color s,
    double opacity,
    math.Random rng,
    int depth,
  ) {
    if (depth == 0 || opacity < 0.05) return;
    final mid = Offset(
      (from.dx + to.dx) / 2 + (rng.nextDouble() - 0.5) * 40,
      (from.dy + to.dy) / 2 + (rng.nextDouble() - 0.5) * 20,
    );
    final paint = Paint()
      ..color = p.withValues(alpha: opacity)
      ..strokeWidth = depth * 0.9
      ..strokeCap = StrokeCap.round;
    final glowPaint = Paint()
      ..color = p.withValues(alpha: opacity * 0.3)
      ..strokeWidth = depth * 3.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawLine(from, mid, glowPaint);
    canvas.drawLine(mid, to, glowPaint);
    canvas.drawLine(from, mid, paint);
    canvas.drawLine(mid, to, paint);

    // Branch
    if (depth > 2 && rng.nextDouble() < 0.55) {
      final branchEnd = Offset(
        mid.dx + (rng.nextDouble() - 0.5) * 60,
        mid.dy + (rng.nextDouble()) * 60,
      );
      _drawBolt(canvas, mid, branchEnd, p, s, opacity * 0.55, rng, depth - 2);
    }
    _drawBolt(canvas, from, mid, p, s, opacity * 0.85, rng, depth - 1);
    _drawBolt(canvas, mid, to, p, s, opacity * 0.85, rng, depth - 1);
  }

  @override
  bool shouldRepaint(_LightningStormPainter o) =>
      o.cycle != cycle || o.fast != fast;
}

// "?"?"? 4. MATRIX RAIN "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _MatrixRainPainter extends CustomPainter {
  final double cycle;
  final Color primary;

  static const _chars = '01アイウエオカキクケコサシスセソタチツテトナニヌネノ!#\$%&@*<>?^~';
  static final _rng = math.Random(13);

  _MatrixRainPainter({required this.cycle, required this.primary});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF000800),
    );

    const colW = 18.0;
    const charH = 18.0;
    final cols = (size.width / colW).ceil();
    final rows = (size.height / charH).ceil() + 4;

    for (int c = 0; c < cols; c++) {
      final colPhase = (c * 0.618034) % 1.0;
      final speed = 0.4 + (c % 5) * 0.15;
      final headY = ((cycle * speed + colPhase) % 1.0) * (rows + 6) - 3;
      final tailLen = 8 + c % 10;

      for (int r = 0; r < rows; r++) {
        final dist = headY - r;
        if (dist < 0 || dist > tailLen) continue;

        double opacity;
        Color color;
        if (dist < 1) {
          // Head ?" bright white
          opacity = 1.0;
          color = Colors.white;
        } else {
          // Tail ?" fading green
          opacity = (1 - dist / tailLen).clamp(0.0, 1.0);
          opacity = math.pow(opacity, 1.5).toDouble();
          color = primary;
        }

        final charIdx =
            (_rng.nextInt(_chars.length) + c * 3 + r) % _chars.length;
        final char = _chars[charIdx];

        final tp = TextPainter(
          text: TextSpan(
            text: char,
            style: TextStyle(
              color: color.withValues(alpha: opacity),
              fontSize: 14,
              fontFamily: 'monospace',
              fontWeight: dist < 1 ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        tp.paint(canvas, Offset(c * colW + (colW - tp.width) / 2, r * charH));
      }
    }

    // Green ambient glow overlay
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..color = primary.withValues(alpha: 0.04)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );
  }

  @override
  bool shouldRepaint(_MatrixRainPainter o) => o.cycle != cycle;
}

// "?"?"? 5. PLASMA BALL "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _PlasmaBallPainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  static const _tendrilSeeds = [0.0, 0.15, 0.27, 0.41, 0.55, 0.68, 0.82, 0.93];

  _PlasmaBallPainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF050010),
    );

    final cx = size.width / 2;
    final cy = size.height * 0.44;
    final sphereR = 90.0 + pulse * 5;

    // Outer ambient
    canvas.drawCircle(
      Offset(cx, cy),
      sphereR * 2.5,
      Paint()
        ..color = primary.withValues(alpha: pulse * 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      sphereR * 1.6,
      Paint()
        ..color = secondary.withValues(alpha: pulse * 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    // Tendrils
    for (final seed in _tendrilSeeds) {
      final angle = (cycle * math.pi * 2 + seed * math.pi * 2) % (math.pi * 2);
      final wander = math.sin(cycle * math.pi * 4 + seed * 7) * 0.4;
      final endAngle = angle + wander;
      final endR =
          sphereR * (1.6 + math.sin(cycle * math.pi * 3 + seed * 5) * 0.5);

      final endX = cx + endR * math.cos(endAngle);
      final endY = cy + endR * math.sin(endAngle);

      final cp1X = cx + sphereR * 0.7 * math.cos(angle + 0.3);
      final cp1Y = cy + sphereR * 0.7 * math.sin(angle + 0.3);
      final cp2X = cx + endR * 0.6 * math.cos(endAngle - 0.2);
      final cp2Y = cy + endR * 0.6 * math.sin(endAngle - 0.2);

      final path = Path()
        ..moveTo(cx, cy)
        ..cubicTo(cp1X, cp1Y, cp2X, cp2Y, endX, endY);

      final color = Color.lerp(primary, secondary, seed)!;

      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.85)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    // Glass sphere
    canvas.drawCircle(
      Offset(cx, cy),
      sphereR,
      Paint()
        ..shader =
            RadialGradient(
              center: const Alignment(-0.3, -0.3),
              radius: 1.0,
              colors: [
                primary.withValues(alpha: 0.35),
                secondary.withValues(alpha: 0.18),
                const Color(0xFF0A0020).withValues(alpha: 0.8),
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(cx, cy), radius: sphereR),
            ),
    );

    canvas.drawCircle(
      Offset(cx, cy),
      sphereR,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );

    // Core glow
    canvas.drawCircle(
      Offset(cx, cy),
      28 + pulse * 8,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(Offset(cx, cy), 14, Paint()..color = Colors.white);

    // Sphere shine
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - sphereR * 0.28, cy - sphereR * 0.3),
        width: sphereR * 0.38,
        height: sphereR * 0.2,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
  }

  @override
  bool shouldRepaint(_PlasmaBallPainter o) =>
      o.cycle != cycle || o.pulse != pulse;
}

// "?"?"? 6. HOLOGRAM "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _HologramPainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  _HologramPainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF000A12),
    );

    final cx = size.width / 2;
    final cy = size.height * 0.42;

    // Grid floor
    _drawPerspectiveGrid(canvas, size, primary);

    // Projector beam from bottom
    final beamPath = Path()
      ..moveTo(cx - 12, size.height)
      ..lineTo(cx + 12, size.height)
      ..lineTo(cx + 60, cy + 80)
      ..lineTo(cx - 60, cy + 80)
      ..close();
    canvas.drawPath(
      beamPath,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [primary.withValues(alpha: 0.25), Colors.transparent],
            ).createShader(
              Rect.fromLTWH(cx - 60, cy + 80, 120, size.height - cy - 80),
            ),
    );

    // Rotating wireframe pyramid
    _drawWireframePyramid(canvas, cx, cy, cycle, pulse, primary, secondary);

    // Scan line sweeping down
    final scanY = ((cycle * 1.5) % 1.0) * size.height;
    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      Paint()
        ..color = primary.withValues(alpha: 0.35)
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      Offset(0, scanY + 2),
      Offset(size.width, scanY + 2),
      Paint()
        ..color = primary.withValues(alpha: 0.1)
        ..strokeWidth = 4,
    );

    // Scan lines (static)
    for (int i = 0; i < size.height ~/ 4; i++) {
      canvas.drawLine(
        Offset(0, i * 4.0),
        Offset(size.width, i * 4.0),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.15)
          ..strokeWidth = 1,
      );
    }

    // Glitch effect
    if (cycle % 0.3 < 0.04) {
      final glitchY = (size.height * 0.3 + cycle * 1000) % size.height;
      canvas.drawRect(
        Rect.fromLTWH(0, glitchY, size.width, 3),
        Paint()..color = secondary.withValues(alpha: 0.4),
      );
    }

    // HUD circles
    canvas.drawCircle(
      Offset(cx, cy),
      130 + pulse * 15,
      Paint()
        ..color = primary.withValues(alpha: 0.06)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      100,
      Paint()
        ..color = primary.withValues(alpha: 0.08)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawPerspectiveGrid(Canvas canvas, Size size, Color color) {
    final hy = size.height * 0.62;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..strokeWidth = 0.8;

    // Horizontal lines
    for (int i = 0; i < 8; i++) {
      final t = i / 7.0;
      final y = hy + (size.height - hy) * math.pow(t, 1.5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // Vertical lines converging to horizon
    final vx = size.width / 2;
    for (int i = -7; i <= 7; i++) {
      final endX = vx + i * (size.width / 7);
      canvas.drawLine(Offset(vx, hy), Offset(endX, size.height), paint);
    }
  }

  void _drawWireframePyramid(
    Canvas canvas,
    double cx,
    double cy,
    double cycle,
    double pulse,
    Color p,
    Color s,
  ) {
    final angle = cycle * math.pi * 2;
    final h = 80.0 + pulse * 10;
    final r = 65.0;

    // 4 base vertices of pyramid rotating
    List<Offset> base = [];
    for (int i = 0; i < 4; i++) {
      final a = angle + i * math.pi / 2;
      final perspective = 1.0 - 0.2 * math.sin(a);
      base.add(
        Offset(
          cx + r * math.cos(a) * perspective,
          cy + 40 + r * 0.45 * math.sin(a),
        ),
      );
    }
    final apex = Offset(cx, cy - h);

    final edgePaint = Paint()
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Base edges
    for (int i = 0; i < 4; i++) {
      final from = base[i];
      final to = base[(i + 1) % 4];
      final glowP = Paint()
        ..color = p.withValues(alpha: 0.3)
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawLine(from, to, glowP);
      canvas.drawLine(from, to, edgePaint..color = p.withValues(alpha: 0.75));
    }

    // Lateral edges to apex
    for (int i = 0; i < 4; i++) {
      final color = Color.lerp(p, s, i / 4.0)!;
      canvas.drawLine(
        base[i],
        apex,
        Paint()
          ..color = color.withValues(alpha: 0.3)
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawLine(base[i], apex, edgePaint..color = color.withValues(alpha: 0.8));
    }

    // Apex glow
    canvas.drawCircle(
      apex,
      6 + pulse * 2,
      Paint()
        ..color = s.withValues(alpha: 0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(apex, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_HologramPainter o) =>
      o.cycle != cycle || o.pulse != pulse;
}

// "?"?"? 7. FIRE CHARGE "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _FirePainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  static final _particles = List.generate(
    60,
    (i) => [
      (i * 0.618034) % 1.0,
      (i * 0.381966) % 1.0,
      0.3 + (i % 7) * 0.1,
      (i % 5) * 0.2 + i * 0.017,
    ],
  );

  _FirePainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background gradient
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF060000),
            const Color(0xFF180400),
            const Color(0xFF2E0800),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Fire base glow
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 1.0),
          radius: 0.8,
          colors: [
            primary.withValues(alpha: 0.35 + pulse * 0.12),
            secondary.withValues(alpha: 0.15 + pulse * 0.06),
            Colors.transparent,
          ],
          stops: const [0.0, 0.4, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Core flame body (large)
    _drawFlameBody(canvas, size, cycle, pulse);

    // Particles
    for (final p in _particles) {
      final speed = p[2];
      final phase = (cycle * speed + p[3]) % 1.0;
      final xFrac = p[0];

      final xOff = math.sin(phase * math.pi * 3 + xFrac * 6) * 0.06;
      final fx = size.width * (xFrac + xOff).clamp(0.05, 0.95);
      final fy = size.height * (1.0 - phase * 0.75);

      final rising = phase;
      final sz = 3.5 + (1 - rising) * 5;
      final opacity = rising < 0.15 ? rising / 0.15 : (1 - rising);
      final color = Color.lerp(secondary, primary, rising)!;

      canvas.drawCircle(
        Offset(fx, fy),
        sz,
        Paint()
          ..color = color.withValues(alpha: opacity * 0.85)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sz),
      );
      canvas.drawCircle(
        Offset(fx, fy),
        sz * 0.45,
        Paint()..color = Colors.white.withValues(alpha: opacity * 0.5),
      );
    }
  }

  void _drawFlameBody(Canvas canvas, Size size, double cycle, double pulse) {
    final cx = size.width / 2;

    for (int layer = 0; layer < 3; layer++) {
      final phaseOff = layer * 0.33;
      final p = (cycle * 0.8 + phaseOff) % 1.0;
      final waveH = 60.0 + layer * 20;
      final baseY = size.height * (0.95 - layer * 0.15);
      final spread = size.width * (0.5 - layer * 0.1);

      final path = Path()..moveTo(cx - spread, baseY);

      const segments = 20;
      for (int i = 0; i <= segments; i++) {
        final t = i / segments;
        final x = (cx - spread) + spread * 2 * t;
        final yOff = waveH * math.sin(t * math.pi * 2.5 + p * math.pi * 2);
        final bellCurve = math.sin(t * math.pi);
        final y =
            baseY - bellCurve * (size.height * 0.35 + pulse * 20) + yOff * 0.3;
        path.lineTo(x, y);
      }
      path.lineTo(cx + spread, baseY);
      path.close();

      final colors = layer == 0
          ? [primary.withValues(alpha: 0.6), secondary.withValues(alpha: 0.3)]
          : layer == 1
          ? [secondary.withValues(alpha: 0.45), Colors.white.withValues(alpha: 0.15)]
          : [Colors.white.withValues(alpha: 0.25), Colors.transparent];

      canvas.drawPath(
        path,
        Paint()
          ..shader =
              LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: colors,
              ).createShader(
                Rect.fromLTWH(
                  cx - spread,
                  baseY - size.height * 0.45,
                  spread * 2,
                  size.height * 0.5,
                ),
              ),
      );
    }
  }

  @override
  bool shouldRepaint(_FirePainter o) => o.cycle != cycle || o.pulse != pulse;
}

// "?"?"? 8. OCEAN NIGHT "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _OceanNightPainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  _OceanNightPainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.42;

    // Sky gradient
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, horizonY + 10),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF020818),
            const Color(0xFF040E28),
            const Color(0xFF061535),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, horizonY + 10)),
    );

    // Stars
    final rng = math.Random(9);
    for (int i = 0; i < 80; i++) {
      final sx = rng.nextDouble() * size.width;
      final sy = rng.nextDouble() * horizonY * 0.85;
      final brightness = 0.3 + rng.nextDouble() * 0.7;
      final twinkle = math.sin(cycle * math.pi * 4 + i * 0.7) * 0.3 + 0.7;
      canvas.drawCircle(
        Offset(sx, sy),
        rng.nextDouble() < 0.12 ? 1.5 : 0.8,
        Paint()..color = Colors.white.withValues(alpha: brightness * twinkle),
      );
    }

    // Moon
    const moonX = 0.75;
    const moonR = 20.0;
    final mx = size.width * moonX;
    final my = size.height * 0.12;
    canvas.drawCircle(
      Offset(mx, my),
      moonR + 8,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      Offset(mx, my),
      moonR,
      Paint()..color = const Color(0xFFF0E8C0),
    );
    canvas.drawCircle(
      Offset(mx + 5, my - 3),
      moonR * 0.9,
      Paint()..color = const Color(0xFF030A1E),
    ); // shadow

    // Moon reflection on water
    final reflH = (size.height - horizonY) * 0.6;
    canvas.drawRect(
      Rect.fromLTWH(size.width * moonX - 12, horizonY, 24, reflH),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.25 + pulse * 0.08),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromLTWH(size.width * moonX - 12, horizonY, 24, reflH),
            )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Water body
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF040E26),
                const Color(0xFF020810),
                Colors.black,
              ],
            ).createShader(
              Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY),
            ),
    );

    // Primary color underwater glow
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY),
      Paint()
        ..shader =
            RadialGradient(
              center: Alignment.center,
              radius: 0.6,
              colors: [
                primary.withValues(alpha: 0.1 + pulse * 0.05),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY),
            ),
    );

    // Wave layers
    for (int i = 3; i >= 0; i--) {
      final yBase = horizonY + (size.height - horizonY) * (0.05 + i * 0.2);
      final phaseOff = i * 0.25;
      final amplitude = 8.0 + i * 4;
      final colorOpacity = 0.18 - i * 0.03;

      final path = Path()..moveTo(-10, size.height);
      path.lineTo(-10, yBase);
      const segments = 24;
      for (int s = 0; s <= segments; s++) {
        final x = size.width * s / segments;
        final y =
            yBase +
            amplitude *
                math.sin(
                  (s / segments * 2 * math.pi) +
                      ((cycle + phaseOff) * 2 * math.pi),
                );
        path.lineTo(x, y);
      }
      path.lineTo(size.width + 10, size.height);
      path.close();

      final waveColor = i == 0 ? secondary : primary;
      canvas.drawPath(
        path,
        Paint()
          ..shader =
              LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  waveColor.withValues(alpha: colorOpacity + pulse * 0.04),
                  waveColor.withValues(alpha: colorOpacity * 0.3),
                ],
              ).createShader(
                Rect.fromLTWH(0, yBase - amplitude, size.width, amplitude * 2),
              ),
      );
    }

    // Foam highlights at wave crests
    final foamPath = Path();
    const segments2 = 30;
    for (int s = 0; s <= segments2; s++) {
      final x = size.width * s / segments2;
      final y =
          horizonY +
          10 +
          6 * math.sin((s / segments2 * 2 * math.pi) + (cycle * 2 * math.pi));
      if (s == 0)
        foamPath.moveTo(x, y);
      else
        foamPath.lineTo(x, y);
    }
    canvas.drawPath(
      foamPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_OceanNightPainter o) =>
      o.cycle != cycle || o.pulse != pulse;
}

// "?"?"? 9. NEBULA / PURPLE GLOW "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _NebulaPainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  _NebulaPainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF05000E),
    );

    // Star field
    final rng = math.Random(17);
    for (int i = 0; i < 120; i++) {
      final sx = rng.nextDouble() * size.width;
      final sy = rng.nextDouble() * size.height;
      final sr = rng.nextDouble() < 0.08
          ? 2.2
          : (rng.nextDouble() < 0.25 ? 1.3 : 0.7);
      final twinkle = math.sin(cycle * math.pi * 2 + i * 1.3) * 0.25 + 0.75;
      canvas.drawCircle(
        Offset(sx, sy),
        sr,
        Paint()
          ..color = Colors.white.withValues(alpha: 
            (0.2 + rng.nextDouble() * 0.6) * twinkle,
          ),
      );
    }

    // Nebula clouds
    final cloudCenters = [
      [0.5, 0.38, 0.0],
      [0.25, 0.55, 0.33],
      [0.75, 0.3, 0.66],
      [0.5, 0.65, 0.5],
    ];
    for (final c in cloudCenters) {
      final ox = math.sin(cycle * math.pi * 2 * 0.4 + c[2] * 5) * 0.04;
      final oy = math.cos(cycle * math.pi * 2 * 0.3 + c[2] * 7) * 0.03;
      final cx = size.width * (c[0] + ox);
      final cy = size.height * (c[1] + oy);
      final color = c[2] < 0.5 ? primary : secondary;

      canvas.drawCircle(
        Offset(cx, cy),
        size.width * 0.38,
        Paint()
          ..color = color.withValues(alpha: 0.07 + pulse * 0.03)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        size.width * 0.2,
        Paint()
          ..color = color.withValues(alpha: 0.06)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
      );
    }

    // Bright sparkle stars
    for (int i = 0; i < 8; i++) {
      final sx = rng.nextDouble() * size.width;
      final sy = rng.nextDouble() * size.height;
      final sparkle = math.sin(cycle * math.pi * 3 + i * 2.1).abs();
      if (sparkle > 0.7) {
        canvas.drawCircle(
          Offset(sx, sy),
          3 * sparkle,
          Paint()
            ..color = Colors.white.withValues(alpha: sparkle * 0.8)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        // Cross glint
        canvas.drawLine(
          Offset(sx - 8 * sparkle, sy),
          Offset(sx + 8 * sparkle, sy),
          Paint()
            ..color = Colors.white.withValues(alpha: sparkle * 0.4)
            ..strokeWidth = 0.8,
        );
        canvas.drawLine(
          Offset(sx, sy - 8 * sparkle),
          Offset(sx, sy + 8 * sparkle),
          Paint()
            ..color = Colors.white.withValues(alpha: sparkle * 0.4)
            ..strokeWidth = 0.8,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_NebulaPainter o) => o.cycle != cycle || o.pulse != pulse;
}

// "?"?"? 10. AURORA "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _AuroraPainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  _AuroraPainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF000A06),
            const Color(0xFF000818),
            Colors.black,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Stars
    final rng = math.Random(21);
    for (int i = 0; i < 70; i++) {
      canvas.drawCircle(
        Offset(
          rng.nextDouble() * size.width,
          rng.nextDouble() * size.height * 0.7,
        ),
        rng.nextDouble() < 0.1 ? 1.4 : 0.7,
        Paint()..color = Colors.white.withValues(alpha: 0.2 + rng.nextDouble() * 0.4),
      );
    }

    // Aurora curtains (multiple sine-wave columns)
    final curtainColors = [
      primary,
      secondary,
      const Color(0xFF00FFCC),
      primary,
    ];
    for (int band = 0; band < 4; band++) {
      final xOff =
          (band * 0.25 + math.sin(cycle * math.pi * 0.6 + band * 1.5) * 0.08);
      final topY =
          size.height *
          (0.05 + band * 0.04 + math.sin(cycle * math.pi + band) * 0.04);
      final botY =
          size.height *
          (0.45 +
              band * 0.06 +
              math.cos(cycle * math.pi * 0.8 + band * 0.7) * 0.06);
      final color = curtainColors[band];
      final opacity = 0.22 + pulse * 0.08 - band * 0.03;

      final path = Path();
      const cols = 28;
      for (int c = 0; c <= cols; c++) {
        final t = c / cols;
        final x = size.width * (xOff + t * 0.95);
        final waveT =
            math.sin(t * math.pi * 3 + cycle * math.pi * 2 + band * 1.2) * 0.04;
        final curtainTopY = topY + size.height * waveT * 0.5;
        if (c == 0) {
          path.moveTo(x.clamp(0, size.width), curtainTopY);
        } else {
          path.lineTo(x.clamp(0, size.width), curtainTopY);
        }
      }
      for (int c = cols; c >= 0; c--) {
        final t = c / cols;
        final x = size.width * (xOff + t * 0.95);
        final waveT =
            math.sin(t * math.pi * 3 + cycle * math.pi * 2 + band * 1.2) * 0.04;
        final curtainBotY = botY + size.height * waveT;
        path.lineTo(x.clamp(0, size.width), curtainBotY);
      }
      path.close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: opacity * 1.5),
              color.withValues(alpha: opacity),
              color.withValues(alpha: opacity * 0.2),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(Rect.fromLTWH(0, topY, size.width, botY - topY)),
      );
    }

    // Glow at top
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.5),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.8),
          radius: 0.7,
          colors: [primary.withValues(alpha: pulse * 0.12), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.5)),
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter o) => o.cycle != cycle || o.pulse != pulse;
}

// "?"?"? 11. LAVA LAMP "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _LavaLampPainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  static const _blobs = [
    [0.5, 0.0, 0.7, 0.0],
    [0.3, 0.33, 0.6, 0.5],
    [0.7, 0.66, 0.5, 0.2],
    [0.45, 0.15, 0.8, 0.8],
    [0.6, 0.5, 0.65, 0.4],
  ];

  _LavaLampPainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background warm dark
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF080200),
            const Color(0xFF110400),
            const Color(0xFF050000),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Lamp body highlight
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0),
          radius: 0.5,
          colors: [
            primary.withValues(alpha: 0.06 + pulse * 0.03),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Blobs
    for (int i = 0; i < _blobs.length; i++) {
      final b = _blobs[i];
      final phase = (cycle + b[2] * 0.5) % 1.0;
      // Ping-pong y movement
      final yPing = (math.sin(phase * math.pi * 2) + 1) / 2;
      final yCenter = size.height * (0.15 + yPing * 0.7);
      final xCenter =
          size.width *
          (b[0] + math.sin(cycle * math.pi * 1.5 + i * 1.1) * 0.06);

      final r =
          size.width *
          (0.18 +
              math.sin(cycle * math.pi * 2 + i * 0.8) * 0.04 +
              pulse * 0.02);

      final color = i % 2 == 0 ? primary : secondary;

      // Blob glow
      canvas.drawCircle(
        Offset(xCenter, yCenter),
        r * 1.4,
        Paint()
          ..color = color.withValues(alpha: 0.12 + pulse * 0.04)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
      );

      // Blob body
      canvas.drawCircle(
        Offset(xCenter, yCenter),
        r,
        Paint()
          ..shader =
              RadialGradient(
                center: const Alignment(-0.3, -0.3),
                radius: 1.0,
                colors: [
                  Color.lerp(color, Colors.white, 0.3)!.withValues(alpha: 0.9),
                  color.withValues(alpha: 0.8),
                  color.withValues(alpha: 0.5),
                ],
                stops: const [0.0, 0.5, 1.0],
              ).createShader(
                Rect.fromCircle(center: Offset(xCenter, yCenter), radius: r),
              ),
      );

      // Highlight
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(xCenter - r * 0.28, yCenter - r * 0.3),
          width: r * 0.4,
          height: r * 0.22,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
    }

    // Top and bottom base glow
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 60),
      Paint()
        ..color = secondary.withValues(alpha: 0.15 + pulse * 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 60, size.width, 60),
      Paint()
        ..color = primary.withValues(alpha: 0.2 + pulse * 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
  }

  @override
  bool shouldRepaint(_LavaLampPainter o) =>
      o.cycle != cycle || o.pulse != pulse;
}

// "?"?"? 12. NEON SUNSET ?" Retrowave "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _RetrowavePainter extends CustomPainter {
  final double cycle, pulse;
  final Color primary, secondary;

  _RetrowavePainter({
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.5;

    // Sky gradient
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, horizonY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0A0018),
            const Color(0xFF1A0030),
            secondary.withValues(alpha: 0.5),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, horizonY)),
    );

    // Ground gradient
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0xFF0A0008), Colors.black],
            ).createShader(
              Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY),
            ),
    );

    // Stars
    final rng = math.Random(31);
    for (int i = 0; i < 55; i++) {
      canvas.drawCircle(
        Offset(
          rng.nextDouble() * size.width,
          rng.nextDouble() * horizonY * 0.7,
        ),
        rng.nextDouble() < 0.12 ? 1.5 : 0.7,
        Paint()..color = Colors.white.withValues(alpha: 0.2 + rng.nextDouble() * 0.5),
      );
    }

    // Sun
    final sunCx = size.width * 0.5;
    final sunCy = horizonY - 5;
    final sunR = 65.0 + pulse * 4;

    // Sun glow
    canvas.drawCircle(
      Offset(sunCx, sunCy),
      sunR * 1.8,
      Paint()
        ..color = primary.withValues(alpha: 0.18 + pulse * 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    // Sun body with horizontal stripe cutouts
    final sunRect = Rect.fromCircle(center: Offset(sunCx, sunCy), radius: sunR);
    canvas.save();
    canvas.clipRect(sunRect.inflate(1));
    final sunGrad = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [secondary, primary],
      ).createShader(sunRect);
    canvas.drawCircle(Offset(sunCx, sunCy), sunR, sunGrad);

    // Stripe cutouts (lower half of sun only)
    const stripeCount = 7;
    for (int s = 0; s < stripeCount; s++) {
      final t = s / stripeCount;
      final sy = sunCy + t * sunR;
      if (sy < sunCy) continue;
      canvas.drawRect(
        Rect.fromLTWH(sunCx - sunR - 2, sy, sunR * 2 + 4, sunR * 0.06),
        Paint()..color = Colors.black,
      );
    }
    canvas.restore();

    // Sun outline
    canvas.drawCircle(
      Offset(sunCx, sunCy),
      sunR,
      Paint()
        ..color = secondary.withValues(alpha: 0.5)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );

    // Perspective grid (ground)
    final vx = size.width / 2;
    final gridPaint = Paint()..strokeWidth = 1;

    // Horizontal grid lines (perspective)
    const hLines = 12;
    for (int i = 0; i < hLines; i++) {
      final t = math.pow((i + 1) / hLines, 2.0).toDouble();
      // Scroll the lines upward with cycle
      final scrolledT = (t + cycle * 0.3) % 1.0;
      final scrollY =
          horizonY + (size.height - horizonY) * math.pow(scrolledT, 2.0);
      final opacity = (1 - scrolledT) * 0.45;
      gridPaint.color = primary.withValues(alpha: opacity);
      canvas.drawLine(
        Offset(0, scrollY),
        Offset(size.width, scrollY),
        gridPaint,
      );
    }

    // Vertical lines converging to horizon center
    const vLines = 10;
    for (int i = -vLines ~/ 2; i <= vLines ~/ 2; i++) {
      if (i == 0) continue;
      final endX = vx + i * (size.width / vLines) * 1.2;
      final opacity = (1 - (i.abs() / (vLines / 2))) * 0.4;
      canvas.drawLine(
        Offset(vx, horizonY),
        Offset(endX, size.height),
        Paint()
          ..color = secondary.withValues(alpha: opacity)
          ..strokeWidth = 1,
      );
    }

    // Horizon line glow
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      Paint()
        ..color = secondary.withValues(alpha: 0.6 + pulse * 0.2)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      Paint()
        ..color = secondary.withValues(alpha: 0.3)
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // CRT scan line overlay
    for (int i = 0; i < size.height ~/ 3; i++) {
      canvas.drawLine(
        Offset(0, i * 3.0),
        Offset(size.width, i * 3.0),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.15)
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_RetrowavePainter o) =>
      o.cycle != cycle || o.pulse != pulse;
}

// ...............................................................................
// 13. iPHONE SCENE PAINTER
// ...............................................................................

class _iPhoneScenePainter extends CustomPainter {
  final AnimationType type;
  final double cycle, pulse;
  final Color primary, secondary;

  const _iPhoneScenePainter({
    required this.type,
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case AnimationType.iosBattery:
        _paintIOSBattery(canvas, size);
        break;
      case AnimationType.magSafe:
        _paintMagSafe(canvas, size);
        break;
      case AnimationType.proMax:
        _paintProMax(canvas, size);
        break;
      case AnimationType.dynamicIsland:
        _paintDynamicIsland(canvas, size);
        break;
      case AnimationType.titanium:
        _paintTitanium(canvas, size);
        break;
      case AnimationType.appleGlass:
        _paintAppleGlass(canvas, size);
        break;
      default:
        break;
    }
  }

  void _bg(Canvas canvas, Size size, List<Color> colors) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(Offset.zero & size),
    );
  }

  void _paintIOSBattery(Canvas canvas, Size size) {
    _bg(canvas, size, [const Color(0xFF050505), const Color(0xFF0D1117)]);
    final c = size.center(Offset.zero);
    final r = size.width * 0.32;
    // track ring
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = Colors.white.withValues(alpha: 0.08),
    );
    // glow ring
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..color = primary.withValues(alpha: 0.15 + pulse * 0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    // progress arc
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      math.pi * 2 * (0.65 + pulse * 0.08),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..color = primary,
    );
    // center glow blob
    canvas.drawCircle(
      c,
      r * 0.25 * (0.8 + pulse * 0.4),
      Paint()
        ..color = primary.withValues(alpha: 0.12 + pulse * 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );
    // outer pulse ring
    canvas.drawCircle(
      c,
      r + 30 + pulse * 18,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = primary.withValues(alpha: (0.25 - pulse * 0.22).clamp(0.0, 1.0)),
    );
  }

  void _paintMagSafe(Canvas canvas, Size size) {
    _bg(canvas, size, [const Color(0xFF001A00), const Color(0xFF000800)]);
    final c = size.center(Offset.zero);
    final rnd = math.Random(42);
    for (int i = 8; i >= 1; i--) {
      final r = size.width * 0.06 * i;
      final phase = ((cycle + i * 0.12) % 1.0);
      final op = (math.sin(phase * math.pi * 2) * 0.35 + 0.15).clamp(0.0, 1.0);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = primary.withValues(alpha: op),
      );
    }
    // orbiting dot
    final angle = cycle * math.pi * 2;
    final dotR = size.width * 0.31;
    canvas.drawCircle(
      Offset(c.dx + dotR * math.cos(angle), c.dy + dotR * math.sin(angle)),
      6 + pulse * 3,
      Paint()
        ..color = primary
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    // center glow
    canvas.drawCircle(
      c,
      28 + pulse * 14,
      Paint()
        ..color = primary.withValues(alpha: 0.25 + pulse * 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
    rnd.nextDouble(); // suppress unused
  }

  void _paintProMax(Canvas canvas, Size size) {
    _bg(canvas, size, [const Color(0xFF111113), const Color(0xFF1C1C1E)]);
    final p = Paint()
      ..color = primary.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    // horizontal lines
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    // subtle diagonal shimmer
    final shimmerX = (cycle * size.width * 1.4) - size.width * 0.2;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            primary.withValues(alpha: 0.04 + pulse * 0.03),
            Colors.transparent,
          ],
          stops: [
            (shimmerX / size.width - 0.05).clamp(0, 1),
            (shimmerX / size.width).clamp(0, 1),
            (shimmerX / size.width + 0.05).clamp(0, 1),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  void _paintDynamicIsland(Canvas canvas, Size size) {
    _bg(canvas, size, [const Color(0xFF000000), const Color(0xFF0A0A10)]);
    final c = size.center(Offset.zero);
    // expanding pill shapes
    for (int i = 0; i < 4; i++) {
      final t = ((cycle + i * 0.25) % 1.0);
      final w = 100 + t * size.width;
      final h = 28 + t * 60.0;
      final op = (1.0 - t).clamp(0.0, 1.0) * 0.4;
      final rr = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: w, height: h),
        const Radius.circular(50),
      );
      canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = primary.withValues(alpha: op),
      );
    }
    // static pill
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx, c.dy - 60), width: 120, height: 36),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      pill,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      pill,
      Paint()
        ..color = primary.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _paintTitanium(Canvas canvas, Size size) {
    _bg(canvas, size, [const Color(0xFF1A1A1C), const Color(0xFF2C2C2E)]);
    // flowing metallic waves
    for (int i = 0; i < 6; i++) {
      final path = Path();
      final yBase = size.height * (0.2 + i * 0.12);
      path.moveTo(0, yBase);
      for (double x = 0; x <= size.width; x += 4) {
        final y =
            yBase +
            math.sin(
                  (x / size.width * 2 * math.pi) +
                      cycle * math.pi * 2 +
                      i * 0.5,
                ) *
                (12 + pulse * 8);
        path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = primary.withValues(alpha: 0.08 + (5 - i) * 0.02)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
    }
  }

  void _paintAppleGlass(Canvas canvas, Size size) {
    _bg(canvas, size, [const Color(0xFF020810), const Color(0xFF071520)]);
    // frosted glass blobs
    final blobs = [
      [0.2, 0.3, 0.25],
      [0.7, 0.5, 0.3],
      [0.5, 0.8, 0.2],
      [0.1, 0.7, 0.15],
    ];
    for (int i = 0; i < blobs.length; i++) {
      final bx =
          blobs[i][0] * size.width + math.sin(cycle * math.pi * 2 + i) * 30;
      final by =
          blobs[i][1] * size.height +
          math.cos(cycle * math.pi * 2 + i * 0.7) * 30;
      final br = blobs[i][2] * size.width;
      canvas.drawCircle(
        Offset(bx, by),
        br,
        Paint()
          ..color = primary.withValues(alpha: 0.06 + pulse * 0.04)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, br * 0.6),
      );
    }
    // glass grid lines
    for (int i = 0; i < 8; i++) {
      canvas.drawLine(
        Offset(size.width * i / 8, 0),
        Offset(size.width * i / 8, size.height),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.03)
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_iPhoneScenePainter o) => true;
}

// ...............................................................................
// 14. NATURE SCENE PAINTER
// ...............................................................................

class _NatureScenePainter extends CustomPainter {
  final AnimationType type;
  final double cycle, pulse;
  final Color primary, secondary;

  static final _rainDrops = List.generate(
    120,
    (i) => [(i * 0.618034) % 1.0, (i * 0.381966) % 1.0, 0.4 + (i % 5) * 0.12],
  );
  static final _particles = List.generate(
    80,
    (i) => [(i * 0.618034) % 1.0, (i * 0.382) % 1.0, 0.3 + (i % 6) * 0.1],
  );
  static final _petals = List.generate(
    60,
    (i) => [
      (i * 0.618034) % 1.0,
      (i * 0.314) % 1.0,
      0.4 + (i % 4) * 0.15,
      i * 0.3,
    ],
  );
  static final _snowflakes = List.generate(
    100,
    (i) => [(i * 0.618034) % 1.0, (i * 0.271) % 1.0, 2.0 + (i % 5) * 1.5],
  );

  const _NatureScenePainter({
    required this.type,
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case AnimationType.rain:
        _paintRain(canvas, size);
        break;
      case AnimationType.forest:
        _paintForest(canvas, size);
        break;
      case AnimationType.cherryBlossom:
        _paintCherry(canvas, size);
        break;
      case AnimationType.thunderStorm:
        _paintThunder(canvas, size);
        break;
      case AnimationType.snowfall:
        _paintSnow(canvas, size);
        break;
      case AnimationType.tropicalSunset:
        _paintSunset(canvas, size);
        break;
      default:
        break;
    }
  }

  void _paintRain(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF0A1628), const Color(0xFF0D2137)],
        ).createShader(Offset.zero & size),
    );
    final rp = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (final d in _rainDrops) {
      final x = d[0] * size.width;
      final y = ((d[1] + cycle * d[2] * 0.8) % 1.0) * size.height;
      final len = 12 + d[2] * 10;
      rp.color = primary.withValues(alpha: 0.3 + d[2] * 0.3);
      canvas.drawLine(Offset(x, y), Offset(x - 2, y + len), rp);
    }
    // puddle ripples at bottom
    for (int i = 0; i < 3; i++) {
      final rx = size.width * (0.25 + i * 0.25);
      final phase = (cycle * 2 + i * 0.33) % 1.0;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(rx, size.height * 0.92),
          width: 40 + phase * 60,
          height: 8 + phase * 12,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = primary.withValues(alpha: (1 - phase) * 0.4),
      );
    }
  }

  void _paintForest(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF010E01), const Color(0xFF0A1E08)],
        ).createShader(Offset.zero & size),
    );
    final pp = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    for (final p in _particles) {
      final x =
          p[0] * size.width + math.sin(cycle * math.pi * 2 + p[1] * 10) * 15;
      final y = ((1.0 - ((p[1] + cycle * p[2] * 0.4) % 1.0))) * size.height;
      final r = 2.0 + p[2] * 3;
      pp.color = primary.withValues(alpha: 0.4 + p[2] * 0.4);
      canvas.drawCircle(Offset(x, y), r, pp);
    }
    // dark tree silhouette gradient at bottom
    canvas.drawRect(
      Rect.fromLTRB(0, size.height * 0.7, size.width, size.height),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, const Color(0xFF020E02)],
            ).createShader(
              Rect.fromLTRB(0, size.height * 0.7, size.width, size.height),
            ),
    );
  }

  void _paintCherry(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF180820), const Color(0xFF0D0510)],
        ).createShader(Offset.zero & size),
    );
    for (final p in _petals) {
      final x = p[0] * size.width + math.sin(cycle * math.pi * 2 + p[3]) * 25;
      final y = ((p[1] + cycle * 0.3) % 1.0) * size.height;
      final r = 5.0 + p[2] * 6;
      final angle = p[3] + cycle * math.pi * 2;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      final path = Path()
        ..addOval(
          Rect.fromCenter(center: Offset.zero, width: r * 1.4, height: r * 0.7),
        );
      canvas.drawPath(
        path,
        Paint()..color = primary.withValues(alpha: 0.5 + p[2] * 0.3),
      );
      canvas.restore();
    }
    // subtle bloom
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.2),
      size.width * 0.3,
      Paint()
        ..color = primary.withValues(alpha: 0.04)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50),
    );
  }

  void _paintThunder(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF0A0C10), const Color(0xFF141920)],
        ).createShader(Offset.zero & size),
    );
    // cloud blobs
    for (int i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(size.width * (0.15 + i * 0.25), size.height * 0.15),
        size.width * 0.18,
        Paint()
          ..color = const Color(0xFF1E2530)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
      );
    }
    // lightning flash effect
    final flashPhase = (cycle * 3) % 1.0;
    if (flashPhase < 0.12) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = secondary.withValues(alpha: 0.06 + pulse * 0.04),
      );
      // lightning bolt path
      final lx = size.width * 0.55;
      final path = Path()
        ..moveTo(lx, size.height * 0.08)
        ..lineTo(lx - 20, size.height * 0.4)
        ..lineTo(lx + 10, size.height * 0.4)
        ..lineTo(lx - 25, size.height * 0.75);
      canvas.drawPath(
        path,
        Paint()
          ..color = secondary.withValues(alpha: 0.9)
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke,
      );
    }
    // falling rain lines (fewer than pure rain)
    final rp = Paint()..strokeWidth = 1;
    for (int i = 0; i < _rainDrops.length ~/ 2; i++) {
      final d = _rainDrops[i];
      final x = d[0] * size.width;
      final y = ((d[1] + cycle * d[2] * 0.6) % 1.0) * size.height;
      rp.color = primary.withValues(alpha: 0.15);
      canvas.drawLine(Offset(x, y), Offset(x - 1, y + 10), rp);
    }
  }

  void _paintSnow(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF050815), const Color(0xFF0A1228)],
        ).createShader(Offset.zero & size),
    );
    for (final s in _snowflakes) {
      final x =
          s[0] * size.width + math.sin(cycle * math.pi * 2 + s[1] * 6) * 20;
      final y = ((s[1] + cycle * (0.08 + s[2] * 0.02)) % 1.0) * size.height;
      final r = s[2] * 0.5;
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = primary.withValues(alpha: 0.7),
      );
    }
    // snow drift at bottom
    canvas.drawRect(
      Rect.fromLTRB(0, size.height * 0.85, size.width, size.height),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, primary.withValues(alpha: 0.08)],
            ).createShader(
              Rect.fromLTRB(0, size.height * 0.85, size.width, size.height),
            ),
    );
  }

  void _paintSunset(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF1A0520),
            const Color(0xFF3D0B1A),
            const Color(0xFF7B1E1E),
            primary,
            secondary,
          ],
          stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        ).createShader(Offset.zero & size),
    );
    // wave bands
    for (int i = 0; i < 5; i++) {
      final path = Path();
      final yBase = size.height * (0.55 + i * 0.09);
      path.moveTo(0, yBase);
      for (double x = 0; x <= size.width; x += 3) {
        final y =
            yBase +
            math.sin(
                  x / size.width * math.pi * 3 + cycle * math.pi * 2 - i * 0.8,
                ) *
                (8 + pulse * 5);
        path.lineTo(x, y);
      }
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      canvas.drawPath(
        path,
        Paint()..color = Colors.black.withValues(alpha: 0.12 + i * 0.06),
      );
    }
    // sun orb
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.42),
      45 + pulse * 8,
      Paint()
        ..color = secondary.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.42),
      22,
      Paint()..color = secondary.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(_NatureScenePainter o) => true;
}

// ...............................................................................
// 15. COSMIC SCENE PAINTER
// ...............................................................................

class _CosmicScenePainter extends CustomPainter {
  final AnimationType type;
  final double cycle, pulse;
  final Color primary, secondary;

  static final _stars = List.generate(
    200,
    (i) => [(i * 0.618034) % 1.0, (i * 0.381966) % 1.0, (i % 5) * 0.2 + 0.1],
  );
  static final _comets = List.generate(
    6,
    (i) => [(i * 0.618034) % 1.0, (i * 0.25) % 1.0, 0.4 + i * 0.1, i * 0.17],
  );

  const _CosmicScenePainter({
    required this.type,
    required this.cycle,
    required this.pulse,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case AnimationType.starField:
        _paintStarField(canvas, size);
        break;
      case AnimationType.galaxy:
        _paintGalaxy(canvas, size);
        break;
      case AnimationType.blackHole:
        _paintBlackHole(canvas, size);
        break;
      case AnimationType.nebula2:
        _paintNebula(canvas, size);
        break;
      case AnimationType.comet:
        _paintComet(canvas, size);
        break;
      case AnimationType.milkyWay:
        _paintMilkyWay(canvas, size);
        break;
      default:
        break;
    }
  }

  void _bg(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF020005),
    );
  }

  void _drawStars(Canvas canvas, Size size, {double opacity = 1.0}) {
    for (final s in _stars) {
      final twinkle =
          math.sin(cycle * math.pi * 2 * (0.5 + s[2]) + s[0] * 10) * 0.5 + 0.5;
      final r = s[2] * 2 + 0.5;
      canvas.drawCircle(
        Offset(s[0] * size.width, s[1] * size.height),
        r,
        Paint()
          ..color = Colors.white.withValues(alpha: (0.4 + twinkle * 0.6) * opacity),
      );
    }
  }

  void _paintStarField(Canvas canvas, Size size) {
    _bg(canvas, size);
    _drawStars(canvas, size);
    // colored nebula patches
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.3),
      size.width * 0.4,
      Paint()
        ..color = primary.withValues(alpha: 0.04)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
    );
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.7),
      size.width * 0.35,
      Paint()
        ..color = secondary.withValues(alpha: 0.04)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
    );
    // shooting star
    final st = (cycle * 0.7) % 1.0;
    if (st < 0.3) {
      final sx = st / 0.3 * size.width;
      final sy = size.height * 0.2 + sx * 0.15;
      final path = Path()
        ..moveTo(sx, sy)
        ..lineTo(sx - 80, sy - 12);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: (1 - st / 0.3) * 0.7)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintGalaxy(Canvas canvas, Size size) {
    _bg(canvas, size);
    _drawStars(canvas, size, opacity: 0.5);
    final center = size.center(Offset.zero);
    // spiral arms
    for (int arm = 0; arm < 3; arm++) {
      final path = Path();
      bool first = true;
      for (double t = 0; t < 4 * math.pi; t += 0.05) {
        final r = t / (4 * math.pi) * size.width * 0.42;
        final angle = t + arm * (2 * math.pi / 3) + cycle * math.pi * 2 * 0.15;
        final x = center.dx + r * math.cos(angle);
        final y = center.dy + r * math.sin(angle) * 0.45;
        if (first) {
          path.moveTo(x, y);
          first = false;
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = primary.withValues(alpha: 0.18)
          ..strokeWidth = 6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    // core glow
    canvas.drawCircle(
      center,
      30 + pulse * 15,
      Paint()
        ..color = secondary.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
  }

  void _paintBlackHole(Canvas canvas, Size size) {
    _bg(canvas, size);
    _drawStars(canvas, size);
    final c = size.center(Offset.zero);
    // accretion disk rings
    for (int i = 6; i >= 1; i--) {
      final r = i * size.width * 0.065;
      final op = (0.05 + (6 - i) * 0.06 + pulse * 0.04).clamp(0.0, 0.8);
      final col = Color.lerp(primary, secondary, i / 6.0)!;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i * 1.2
          ..color = col.withValues(alpha: op)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, i * 1.5),
      );
    }
    // event horizon
    canvas.drawCircle(c, size.width * 0.13, Paint()..color = Colors.black);
    // gravitational lensing glow
    canvas.drawCircle(
      c,
      size.width * 0.13 + 4 + pulse * 3,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = primary.withValues(alpha: 0.6 + pulse * 0.2),
    );
  }

  void _paintNebula(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF040008),
    );
    _drawStars(canvas, size, opacity: 0.6);
    // large swirling blobs
    final blobs = [
      [0.3, 0.35, 0.45],
      [0.65, 0.55, 0.38],
      [0.5, 0.2, 0.3],
      [0.2, 0.7, 0.28],
    ];
    for (int i = 0; i < blobs.length; i++) {
      final bx = blobs[i][0] * size.width + math.sin(cycle * math.pi + i) * 20;
      final by =
          blobs[i][1] * size.height + math.cos(cycle * math.pi + i * 0.8) * 20;
      final br = blobs[i][2] * size.width;
      final col = i.isEven ? primary : secondary;
      canvas.drawCircle(
        Offset(bx, by),
        br,
        Paint()
          ..color = col.withValues(alpha: 0.07 + pulse * 0.03)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, br * 0.55),
      );
    }
  }

  void _paintComet(Canvas canvas, Size size) {
    _bg(canvas, size);
    _drawStars(canvas, size);
    for (int i = 0; i < _comets.length; i++) {
      final c = _comets[i];
      final t = ((cycle + c[3]) % 1.0);
      final x = t * size.width * 1.3 - size.width * 0.15;
      final y = c[1] * size.height * 0.7 + x * 0.2;
      final tailLen = 100 + c[2] * 80;
      final path = Path()
        ..moveTo(x, y)
        ..lineTo(x - tailLen, y - tailLen * 0.15);
      canvas.drawPath(
        path,
        Paint()
          ..color = primary.withValues(alpha: (1 - t).clamp(0, 1) * 0.5)
          ..strokeWidth = 2 + c[2] * 1.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        Offset(x, y),
        4 + c[2] * 2,
        Paint()
          ..color = Colors.white.withValues(alpha: (1 - t).clamp(0, 1) * 0.9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
  }

  void _paintMilkyWay(Canvas canvas, Size size) {
    _bg(canvas, size);
    // dense star band (diagonal)
    final paint = Paint();
    for (final s in _stars) {
      final bx = s[0] * size.width;
      final by = s[1] * size.height;
      // check if near the diagonal band
      final distFromBand = (by - bx * 0.6 - size.height * 0.1).abs();
      final inBand = distFromBand < size.height * 0.28;
      final twinkle =
          math.sin(cycle * math.pi * 2 * (0.5 + s[2]) + s[0] * 10) * 0.5 + 0.5;
      final r = inBand ? s[2] * 2.2 + 0.5 : s[2] * 1.2 + 0.2;
      final op = inBand ? (0.5 + twinkle * 0.5) : (0.15 + twinkle * 0.2);
      final col = inBand
          ? Color.lerp(Colors.white, primary, s[2])
          : Colors.white;
      paint.color = col!.withValues(alpha: op);
      canvas.drawCircle(Offset(bx, by), r, paint);
    }
    // band glow
    final bandPaint = Paint()
      ..color = primary.withValues(alpha: 0.05)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.save();
    canvas.rotate(-math.atan(0.6));
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.4),
        width: size.width * 2,
        height: size.height * 0.55,
      ),
      bandPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CosmicScenePainter o) => true;
}
