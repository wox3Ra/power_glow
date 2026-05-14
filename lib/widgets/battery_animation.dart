import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/animation_model.dart';

class BatteryAnimation extends StatefulWidget {
  final AnimationModel animation;
  final int batteryLevel;

  const BatteryAnimation({
    super.key,
    required this.animation,
    required this.batteryLevel,
  });

  @override
  State<BatteryAnimation> createState() => _BatteryAnimationState();
}

class _BatteryAnimationState extends State<BatteryAnimation>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _glowController;
  late AnimationController _pulseController;
  late Animation<double> _waveAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_waveController);
    _glowAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    _pulseAnimation = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    _glowController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _waveAnimation,
        _glowAnimation,
        _pulseAnimation,
      ]),
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: SizedBox(
            width: 160,
            height: 280,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Outer glow layers
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: widget.animation.primaryColor.withValues(alpha: 
                            _glowAnimation.value * 0.6,
                          ),
                          blurRadius: 35,
                          spreadRadius: 12,
                        ),
                        BoxShadow(
                          color: widget.animation.secondaryColor.withValues(alpha: 
                            _glowAnimation.value * 0.25,
                          ),
                          blurRadius: 55,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ),
                // Battery body
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.animation.primaryColor.withValues(alpha: 0.9),
                      width: 3,
                    ),
                    color: Colors.black.withValues(alpha: 0.7),
                  ),
                ),
                // Battery tip
                Positioned(
                  top: -12,
                  left: 55,
                  right: 55,
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: widget.animation.primaryColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
                // Wave fill
                Positioned(
                  bottom: 3,
                  left: 3,
                  right: 3,
                  top: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: CustomPaint(
                      painter: _WavePainter(
                        wavePhase: _waveAnimation.value,
                        fillLevel: widget.batteryLevel / 100.0,
                        primaryColor: widget.animation.primaryColor,
                        secondaryColor: widget.animation.secondaryColor,
                      ),
                    ),
                  ),
                ),
                // Lightning bolt
                Center(
                  child: Icon(
                    Icons.bolt,
                    size: 64,
                    color: Colors.white.withValues(alpha: 
                      0.85 + _glowAnimation.value * 0.15,
                    ),
                    shadows: [
                      Shadow(
                        color: widget.animation.primaryColor,
                        blurRadius: 16 + _glowAnimation.value * 10,
                      ),
                      Shadow(
                        color: widget.animation.secondaryColor.withValues(alpha: 0.6),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                ),
                // Percentage
                Positioned(
                  bottom: 20,
                  left: 0,
                  right: 0,
                  child: Text(
                    '${widget.batteryLevel}%',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: widget.animation.primaryColor,
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WavePainter extends CustomPainter {
  final double wavePhase;
  final double fillLevel;
  final Color primaryColor;
  final Color secondaryColor;

  const _WavePainter({
    required this.wavePhase,
    required this.fillLevel,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final level = fillLevel.clamp(0.0, 1.0);
    final fillY = size.height * (1 - level);
    const waveHeight = 7.0;
    const segments = 24;

    final path = Path()..moveTo(0, size.height);

    for (int i = 0; i <= segments; i++) {
      final x = size.width * i / segments;
      final y =
          fillY +
          waveHeight *
              math.sin(
                (i / segments * 2 * math.pi) + (wavePhase * 2 * math.pi),
              );
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.wavePhase != wavePhase || old.fillLevel != fillLevel;
}
