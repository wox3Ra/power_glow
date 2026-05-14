import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/animation_model.dart';
import '../widgets/container_animation.dart';
import '../widgets/wallpaper_painters.dart';

class ChargingScreen extends StatefulWidget {
  final AnimationModel animation;
  final int batteryLevel;
  final bool isPreview;
  final bool isApplied;
  final Duration? autoCloseAfter;

  const ChargingScreen({
    super.key,
    required this.animation,
    required this.batteryLevel,
    this.isPreview = false,
    this.isApplied = false,
    this.autoCloseAfter,
  });

  @override
  State<ChargingScreen> createState() => _ChargingScreenState();
}

class _ChargingScreenState extends State<ChargingScreen>
    with TickerProviderStateMixin {
  late AnimationController _cycleCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _fastCtrl;

  late DateTime _now;
  late Timer _clockTimer;
  Timer? _autoCloseTimer;
  Duration? _timeLeft;

  @override
  void initState() {
    super.initState();
    _cycleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _fastCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    if (widget.isApplied) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      WakelockPlus.enable();
    }
    if (widget.autoCloseAfter != null) {
      _timeLeft = widget.autoCloseAfter;
      _autoCloseTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        final remaining = _timeLeft! - const Duration(seconds: 1);
        if (remaining <= Duration.zero) {
          _autoCloseTimer?.cancel();
          Navigator.pop(context);
        } else {
          setState(() => _timeLeft = remaining);
        }
      });
    }
  }

  @override
  void dispose() {
    _cycleCtrl.dispose();
    _pulseCtrl.dispose();
    _fastCtrl.dispose();
    _clockTimer.cancel();
    _autoCloseTimer?.cancel();
    if (widget.isApplied) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      WakelockPlus.disable();
    }
    super.dispose();
  }

  String get _timeStr {
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get _secondsStr => _now.second.toString().padLeft(2, '0');

  String get _dateStr {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return '${days[_now.weekday - 1]}  ${_now.day.toString().padLeft(2, '0')}  ${months[_now.month - 1]}';
  }

  String get _dateLong {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${days[_now.weekday - 1]}, ${months[_now.month - 1]} ${_now.day}';
  }

  String _estimatedTime() {
    final remaining = 100 - widget.batteryLevel;
    final minutes = (remaining * 1.2).round();
    if (minutes < 60) return '${minutes}min';
    return '${minutes ~/ 60}h ${minutes % 60}m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBuilder(
        animation: Listenable.merge([_cycleCtrl, _pulseCtrl, _fastCtrl]),
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              buildWallpaper(
                animation: widget.animation,
                cycle: _cycleCtrl.value,
                pulse: _pulseCtrl.value,
                fast: _fastCtrl.value,
              ),
              // Per-theme overlay
              _buildThemeOverlay(context),
              // Timer countdown badge
              if (_timeLeft != null)
                _TimerBadge(
                  timeLeft: _timeLeft!,
                  color: widget.animation.primaryColor,
                ),
            ],
          );
        },
      ),
    );
  }

  // "?"?"? dispatcher "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Widget _buildThemeOverlay(BuildContext context) {
    switch (widget.animation.type) {
      case AnimationType.neon:
        return _NeonOverlay(s: this);
      case AnimationType.pulse:
        return _PulseOverlay(s: this);
      case AnimationType.spark:
        return _SparkOverlay(s: this);
      case AnimationType.matrix:
        return _MatrixOverlay(s: this);
      case AnimationType.plasma:
        return _PlasmaOverlay(s: this);
      case AnimationType.hologram:
        return _HologramOverlay(s: this);
      case AnimationType.fire:
        return _FireOverlay(s: this);
      case AnimationType.wave:
        return _OceanOverlay(s: this);
      case AnimationType.glow:
        return _NebulaOverlay(s: this);
      case AnimationType.aurora:
        return _AuroraOverlay(s: this);
      case AnimationType.lavaLamp:
        return _LavaOverlay(s: this);
      case AnimationType.neonSunset:
        return _RetrowaveOverlay(s: this);
      // Fun containers ?" each unique
      case AnimationType.candyJar:
        return _CandyOverlay(s: this);
      case AnimationType.coffeeCup:
        return _CoffeeOverlay(s: this);
      case AnimationType.beerGlass:
        return _BeerOverlay(s: this);
      case AnimationType.fishTank:
        return _FishOverlay(s: this);
      case AnimationType.bubbleTea:
        return _BubbleTeaOverlay(s: this);
      case AnimationType.potion:
        return _PotionOverlay(s: this);
      // iPhone
      case AnimationType.iosBattery:
      case AnimationType.magSafe:
      case AnimationType.proMax:
      case AnimationType.dynamicIsland:
      case AnimationType.titanium:
      case AnimationType.appleGlass:
        return _iPhoneStyleOverlay(s: this);
      // DoYa
      case AnimationType.rain:
      case AnimationType.forest:
      case AnimationType.cherryBlossom:
      case AnimationType.thunderStorm:
      case AnimationType.snowfall:
      case AnimationType.tropicalSunset:
        return _NatureStyleOverlay(s: this);
      // Uzay
      case AnimationType.starField:
      case AnimationType.galaxy:
      case AnimationType.blackHole:
      case AnimationType.nebula2:
      case AnimationType.comet:
      case AnimationType.milkyWay:
        return _CosmicStyleOverlay(s: this);
      // Kapibara
      case AnimationType.kapibaraKahve:
      case AnimationType.kapibaraDans:
      case AnimationType.kapibaraEkip:
      case AnimationType.kapibaraPara:
        return _CapybaraOverlay(s: this);
      // Ninja
      case AnimationType.ninjaSavasci:
      case AnimationType.geceNinja:
      case AnimationType.ninjaHareket:
      case AnimationType.dovusNinja:
      case AnimationType.ninjaKosuyor:
      case AnimationType.ninjaGolge:
        return _CapybaraOverlay(s: this);
      // PowerGLOW
      case AnimationType.powerGlow1:
      case AnimationType.powerGlow2:
      case AnimationType.powerGlow3:
      case AnimationType.powerGlow4:
      case AnimationType.powerGlow5:
      case AnimationType.powerGlow6:
        return _CapybaraOverlay(s: this);
    }
  }
}

// "?"?"? shared back button "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

Widget _backBtn(BuildContext context, Color color, {bool isApplied = false}) {
  return SafeArea(
    child: Padding(
      padding: const EdgeInsets.only(left: 12, top: 4),
      child: Opacity(
        opacity: isApplied ? 0.18 : 1.0,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: color,
              size: 16,
            ),
          ),
        ),
      ),
    ),
  );
}

// "?"?"? timer countdown badge "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _TimerBadge extends StatelessWidget {
  final Duration timeLeft;
  final Color color;
  const _TimerBadge({required this.timeLeft, required this.color});

  String get _label {
    final h = timeLeft.inHours;
    final m = timeLeft.inMinutes % 60;
    final s = timeLeft.inSeconds % 60;
    if (h > 0) return '${h}s ${m.toString().padLeft(2, '0')}d';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 90,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer_outlined, color: color, size: 14),
              const SizedBox(width: 6),
              Text(
                _label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ...............................................................................
// 1. NEON GLOW ?" HUD corners, monospace, top-right clock
// ...............................................................................

class _NeonOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _NeonOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        // Back
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Corner brackets (top-left)
        Positioned(
          top: 52,
          left: 20,
          child: _CornerBracket(color: p, size: 22, pulse: pulse),
        ),

        // Corner brackets (top-right)
        Positioned(
          top: 52,
          right: 20,
          child: _CornerBracket(color: p, size: 22, pulse: pulse, flipH: true),
        ),

        // Clock ?" top right area, monospace
        Positioned(
          top: 80,
          right: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    s._timeStr,
                    style: TextStyle(
                      color: p,
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                      fontFamily: 'monospace',
                      shadows: [
                        Shadow(color: p, blurRadius: 20),
                        Shadow(color: p.withValues(alpha: 0.4), blurRadius: 40),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      s._secondsStr,
                      style: TextStyle(
                        color: p.withValues(alpha: 0.6),
                        fontSize: 18,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                s._dateStr,
                style: TextStyle(
                  color: p.withValues(alpha: 0.55),
                  fontSize: 11,
                  letterSpacing: 3,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),

        // Battery HUD ?" bottom left
        Positioned(
          bottom: 60,
          left: 24,
          child: _HudBattery(
            level: s.widget.batteryLevel,
            primary: p,
            pulse: pulse,
          ),
        ),

        // Corner brackets (bottom-right)
        Positioned(
          bottom: 52,
          right: 20,
          child: _CornerBracket(
            color: p,
            size: 22,
            pulse: pulse,
            flipH: true,
            flipV: true,
          ),
        ),
      ],
    );
  }
}

class _CornerBracket extends StatelessWidget {
  final Color color;
  final double size;
  final double pulse;
  final bool flipH, flipV;
  const _CornerBracket({
    required this.color,
    required this.size,
    required this.pulse,
    this.flipH = false,
    this.flipV = false,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flipH ? -1 : 1,
      scaleY: flipV ? -1 : 1,
      child: CustomPaint(
        size: Size(size, size),
        painter: _BracketPainter(color: color, pulse: pulse),
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;
  final double pulse;
  const _BracketPainter({required this.color, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color.withValues(alpha: 0.7 + pulse * 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    final len = size.width * 0.6;
    canvas.drawLine(Offset(0, 0), Offset(len, 0), p);
    canvas.drawLine(Offset(0, 0), Offset(0, len), p);
  }

  @override
  bool shouldRepaint(_BracketPainter o) => o.pulse != pulse;
}

class _HudBattery extends StatelessWidget {
  final int level;
  final Color primary;
  final double pulse;
  const _HudBattery({
    required this.level,
    required this.primary,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        border: Border.all(color: primary.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: primary.withValues(alpha: pulse * 0.3), blurRadius: 12),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BATTERY',
            style: TextStyle(
              color: primary.withValues(alpha: 0.5),
              fontSize: 8,
              letterSpacing: 2,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              // Bar
              Container(
                width: 80,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FractionallySizedBox(
                  widthFactor: level / 100,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [BoxShadow(color: primary, blurRadius: 4)],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$level%',
                style: TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ...............................................................................
// 2. PULSE WAVE ?" minimal center, huge thin time
// ...............................................................................

class _PulseOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _PulseOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Giant time ?" centered, very thin
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s._timeStr,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 96,
                  fontWeight: FontWeight.w100,
                  letterSpacing: -4,
                  height: 1.0,
                  shadows: [
                    Shadow(
                      color: p.withValues(alpha: 0.5 + pulse * 0.3),
                      blurRadius: 30,
                    ),
                    Shadow(color: p.withValues(alpha: 0.2), blurRadius: 80),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s._dateLong,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 32),
              // Thin line battery
              _ThinLineBattery(
                level: s.widget.batteryLevel,
                primary: p,
                pulse: pulse,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThinLineBattery extends StatelessWidget {
  final int level;
  final Color primary;
  final double pulse;
  const _ThinLineBattery({
    required this.level,
    required this.primary,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 160,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: level / 100,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                Color.lerp(primary, Colors.white, pulse * 0.3)!,
              ),
              minHeight: 2,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$level%  ·  charging',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 11,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 3. SPARK STORM ?" bold electric, top-center, glowing text
// ...............................................................................

class _SparkOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _SparkOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Time ?" top center, massive bold yellow
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => LinearGradient(
                      colors: [p, sec, p],
                      stops: [0.0, 0.5 + pulse * 0.1, 1.0],
                    ).createShader(b),
                    child: Text(
                      s._timeStr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 80,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  Text(
                    s._dateStr,
                    style: TextStyle(
                      color: p.withValues(alpha: 0.7),
                      fontSize: 12,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Battery ?" bottom center, electric border
        Positioned(
          bottom: 52,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: p.withValues(alpha: 0.6 + pulse * 0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(color: p.withValues(alpha: pulse * 0.5), blurRadius: 20),
                  BoxShadow(
                    color: sec.withValues(alpha: pulse * 0.2),
                    blurRadius: 40,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt, color: p, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    '${s.widget.batteryLevel}%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: p, blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '·  ${s._estimatedTime()}',
                    style: TextStyle(color: p.withValues(alpha: 0.6), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 4. MATRIX RAIN ?" terminal style, left-aligned, scanline text
// ...............................................................................

class _MatrixOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _MatrixOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Terminal block ?" left side, vertically centered
        Positioned(
          left: 28,
          top: 0,
          bottom: 0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '> SYS.TIME',
                style: TextStyle(
                  color: p.withValues(alpha: 0.4),
                  fontSize: 9,
                  fontFamily: 'monospace',
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                s._timeStr,
                style: TextStyle(
                  color: p,
                  fontSize: 68,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'monospace',
                  letterSpacing: 2,
                  shadows: [
                    Shadow(color: p, blurRadius: 16),
                    Shadow(color: p.withValues(alpha: 0.3), blurRadius: 40),
                  ],
                ),
              ),
              Text(
                s._dateStr,
                style: TextStyle(
                  color: p.withValues(alpha: 0.55),
                  fontSize: 10,
                  fontFamily: 'monospace',
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 20),
              // ASCII battery bar
              _AsciiBattery(
                level: s.widget.batteryLevel,
                primary: p,
                pulse: pulse,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AsciiBattery extends StatelessWidget {
  final int level;
  final Color primary;
  final double pulse;
  const _AsciiBattery({
    required this.level,
    required this.primary,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final filled = (level / 10).round().clamp(0, 10);
    final bar = '[${'█' * filled}${'░' * (10 - filled)}]';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '> BATTERY',
          style: TextStyle(
            color: primary.withValues(alpha: 0.4),
            fontSize: 9,
            fontFamily: 'monospace',
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          bar,
          style: TextStyle(
            color: primary,
            fontSize: 16,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            shadows: [Shadow(color: primary.withValues(alpha: pulse), blurRadius: 8)],
          ),
        ),
        Text(
          '$level% · ${_eta(level)}',
          style: TextStyle(
            color: primary.withValues(alpha: 0.55),
            fontSize: 10,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  String _eta(int lvl) {
    final min = ((100 - lvl) * 1.2).round();
    if (min < 60) return '${min}min';
    return '${min ~/ 60}h${min % 60}m';
  }
}

// ...............................................................................
// 5. PLASMA BALL ?" floating minimal, bottom-right corner
// ...............................................................................

class _PlasmaOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _PlasmaOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Time ?" top center, glowing gradient
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Center(
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => RadialGradient(
                        colors: [Colors.white, p, sec],
                        stops: [0.0, 0.5, 1.0],
                        radius: 0.8,
                      ).createShader(b),
                      child: Text(
                        s._timeStr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 72,
                          fontWeight: FontWeight.w200,
                          letterSpacing: -2,
                        ),
                      ),
                    ),
                    Text(
                      s._dateLong,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 12,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Battery orb ?" bottom right
        Positioned(
          bottom: 60,
          right: 28,
          child: _OrbBattery(
            level: s.widget.batteryLevel,
            primary: p,
            secondary: sec,
            pulse: pulse,
          ),
        ),
      ],
    );
  }
}

class _OrbBattery extends StatelessWidget {
  final int level;
  final Color primary, secondary;
  final double pulse;
  const _OrbBattery({
    required this.level,
    required this.primary,
    required this.secondary,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.3),
        border: Border.all(
          color: primary.withValues(alpha: 0.4 + pulse * 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: pulse * 0.5),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
        gradient: RadialGradient(
          colors: [
            primary.withValues(alpha: 0.15 + pulse * 0.1),
            Colors.black.withValues(alpha: 0.4),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$level',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: primary, blurRadius: 10)],
            ),
          ),
          Text(
            '%',
            style: TextStyle(
              color: primary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ...............................................................................
// 6. HOLOGRAM ?" sci-fi HUD, corner data panels
// ...............................................................................

class _HologramOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _HologramOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final pulse = s._pulseCtrl.value;
    final cycle = s._cycleCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Time ?" centered top, holographic
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Center(
                child: Column(
                  children: [
                    // Glitch duplicate effect
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: math.sin(cycle * math.pi * 2) * 2,
                          child: Text(
                            s._timeStr,
                            style: TextStyle(
                              color: Colors.cyan.withValues(alpha: 0.25),
                              fontSize: 70,
                              fontWeight: FontWeight.w300,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        Text(
                          s._timeStr,
                          style: TextStyle(
                            color: p.withValues(alpha: 0.95),
                            fontSize: 70,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 1,
                            shadows: [
                              Shadow(color: p, blurRadius: 20),
                              Shadow(
                                color: Colors.cyan.withValues(alpha: 0.4),
                                blurRadius: 40,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: p.withValues(alpha: 0.4)),
                          top: BorderSide(color: p.withValues(alpha: 0.4)),
                        ),
                      ),
                      child: Text(
                        s._dateStr,
                        style: TextStyle(
                          color: p.withValues(alpha: 0.6),
                          fontSize: 10,
                          letterSpacing: 5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Bottom data panels
        Positioned(
          bottom: 40,
          left: 20,
          right: 20,
          child: Row(
            children: [
              _HudDataCell(label: 'PWR', value: '18W', color: p, pulse: pulse),
              const SizedBox(width: 8),
              _HudDataCell(
                label: 'LVL',
                value: '${s.widget.batteryLevel}%',
                color: p,
                pulse: pulse,
                highlight: true,
              ),
              const SizedBox(width: 8),
              _HudDataCell(
                label: 'ETA',
                value: s._estimatedTime(),
                color: p,
                pulse: pulse,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HudDataCell extends StatelessWidget {
  final String label, value;
  final Color color;
  final double pulse;
  final bool highlight;
  const _HudDataCell({
    required this.label,
    required this.value,
    required this.color,
    required this.pulse,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: highlight
              ? color.withValues(alpha: 0.12 + pulse * 0.05)
              : Colors.black.withValues(alpha: 0.4),
          border: Border.all(
            color: color.withValues(alpha: highlight ? 0.5 + pulse * 0.2 : 0.25),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: color.withValues(alpha: 0.5),
                fontSize: 8,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                color: highlight ? Colors.white : color.withValues(alpha: 0.9),
                fontSize: 15,
                fontWeight: FontWeight.bold,
                shadows: highlight
                    ? [Shadow(color: color, blurRadius: 8)]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ...............................................................................
// 7. FIRE ?" bold warm, time at bottom above flames, orange glow
// ...............................................................................

class _FireOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _FireOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Clock ?" positioned in upper-center area
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Center(
                child: Column(
                  children: [
                    // Time with fire glow
                    Text(
                      s._timeStr,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 84,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        shadows: [
                          Shadow(color: p, blurRadius: 15),
                          Shadow(color: sec.withValues(alpha: 0.6), blurRadius: 35),
                          Shadow(color: p.withValues(alpha: 0.3), blurRadius: 60),
                        ],
                      ),
                    ),
                    Text(
                      s._dateLong,
                      style: TextStyle(
                        color: sec.withValues(alpha: 0.7),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                        shadows: [Shadow(color: sec, blurRadius: 8)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Battery ?" floating pill above bottom
        Positioned(
          bottom: 55,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: Colors.black.withValues(alpha: 0.45),
                border: Border.all(
                  color: p.withValues(alpha: 0.5 + pulse * 0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(color: p.withValues(alpha: pulse * 0.5), blurRadius: 24),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_fire_department, color: p, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${s.widget.batteryLevel}%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(color: p, blurRadius: 8)],
                    ),
                  ),
                  Container(
                    height: 14,
                    width: 1,
                    color: p.withValues(alpha: 0.4),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  Text(
                    s._estimatedTime(),
                    style: TextStyle(
                      color: p.withValues(alpha: 0.75),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 8. OCEAN WAVE ?" glassmorphism card, center-top
// ...............................................................................

class _OceanOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _OceanOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, Colors.white70, isApplied: s.widget.isApplied),

        // Glass card ?" top center
        Positioned(
          top: 0,
          left: 24,
          right: 24,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                  boxShadow: [
                    BoxShadow(color: p.withValues(alpha: 0.1), blurRadius: 20),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      s._timeStr,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 64,
                        fontWeight: FontWeight.w100,
                        letterSpacing: -2,
                        shadows: [
                          Shadow(
                            color: p.withValues(alpha: 0.4 + pulse * 0.2),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      s._dateLong,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45),
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Wave battery indicator ?" bottom
        Positioned(
          bottom: 48,
          left: 32,
          right: 32,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.widget.batteryLevel}% charged',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: s.widget.batteryLevel / 100,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation(
                          p.withValues(alpha: 0.8 + pulse * 0.2),
                        ),
                        minHeight: 4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Full in ${s._estimatedTime()}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.35),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.water_drop_outlined,
                color: p.withValues(alpha: 0.6),
                size: 28,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 9. NEBULA ?" space minimal, time dead center, stars around
// ...............................................................................

class _NebulaOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _NebulaOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Center time
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (b) => LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, p, sec],
                ).createShader(b),
                child: Text(
                  s._timeStr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 80,
                    fontWeight: FontWeight.w200,
                    letterSpacing: -3,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                s._dateLong,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 12,
                  letterSpacing: 5,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
        ),

        // Battery ?" bottom center, minimal
        Positioned(
          bottom: 52,
          left: 0,
          right: 0,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt, color: p.withValues(alpha: 0.7), size: 14),
                const SizedBox(width: 4),
                Text(
                  '${s.widget.batteryLevel}%',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 2,
                  ),
                ),
                Container(
                  width: 1,
                  height: 12,
                  color: Colors.white.withValues(alpha: 0.2),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                ),
                Text(
                  s._estimatedTime(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 10. AURORA ?" nordic top banner, green shimmer time
// ...............................................................................

class _AuroraOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _AuroraOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Time ?" large, top-center with aurora glow
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Column(
                children: [
                  Text(
                    s._timeStr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 78,
                      fontWeight: FontWeight.w200,
                      letterSpacing: -2,
                      shadows: [
                        Shadow(
                          color: p.withValues(alpha: 0.6 + pulse * 0.3),
                          blurRadius: 25,
                        ),
                        Shadow(color: sec.withValues(alpha: 0.25), blurRadius: 50),
                      ],
                    ),
                  ),
                  Text(
                    s._dateLong,
                    style: TextStyle(
                      color: p.withValues(alpha: 0.55 + pulse * 0.15),
                      fontSize: 12,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Battery ?" bottom, horizontal with aurora bar
        Positioned(
          bottom: 44,
          left: 28,
          right: 28,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.black.withValues(alpha: 0.3),
              border: Border.all(color: p.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: s.widget.batteryLevel / 100,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: AlwaysStoppedAnimation(
                            Color.lerp(p, sec, s.widget.batteryLevel / 100)!,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s._dateLong,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.25),
                          fontSize: 9,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '${s.widget.batteryLevel}%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(color: p, blurRadius: 12)],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 11. LAVA LAMP ?" soft rounded, vertically spread, warm
// ...............................................................................

class _LavaOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _LavaOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Time pill ?" top, centered
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: Colors.black.withValues(alpha: 0.35),
                    border: Border.all(
                      color: p.withValues(alpha: 0.25 + pulse * 0.15),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: p.withValues(alpha: pulse * 0.2),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        s._timeStr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -1,
                          shadows: [
                            Shadow(
                              color: p.withValues(alpha: 0.4 + pulse * 0.2),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        s._dateLong,
                        style: TextStyle(
                          color: p.withValues(alpha: 0.5),
                          fontSize: 10,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Battery bubble ?" bottom, rounded
        Positioned(
          bottom: 44,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: Colors.black.withValues(alpha: 0.35),
                border: Border.all(color: sec.withValues(alpha: 0.3 + pulse * 0.2)),
                boxShadow: [
                  BoxShadow(
                    color: sec.withValues(alpha: pulse * 0.3),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p,
                      boxShadow: [BoxShadow(color: p, blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${s.widget.batteryLevel}%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      shadows: [Shadow(color: p, blurRadius: 6)],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '·  ${s._estimatedTime()}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 12. RETROWAVE ?" 80s style, neon stroke text, center
// ...............................................................................

class _RetrowaveOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _RetrowaveOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, sec, isApplied: s.widget.isApplied),

        // Retro clock ?" upper center with neon outline
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Center(
                child: Column(
                  children: [
                    // Neon outline text effect (stack two texts)
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          s._timeStr,
                          style: TextStyle(
                            fontSize: 76,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                            foreground: Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 3
                              ..color = sec.withValues(alpha: 0.5 + pulse * 0.3)
                              ..maskFilter = MaskFilter.blur(
                                BlurStyle.normal,
                                6,
                              ),
                          ),
                        ),
                        Text(
                          s._timeStr,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 76,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                            shadows: [
                              Shadow(color: sec, blurRadius: 15),
                              Shadow(color: p.withValues(alpha: 0.4), blurRadius: 35),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    // Date with retro separators
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 30,
                          height: 1,
                          color: sec.withValues(alpha: 0.4),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          s._dateStr,
                          style: TextStyle(
                            color: sec.withValues(alpha: 0.7),
                            fontSize: 11,
                            letterSpacing: 4,
                            fontWeight: FontWeight.w700,
                            shadows: [Shadow(color: sec, blurRadius: 6)],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 30,
                          height: 1,
                          color: sec.withValues(alpha: 0.4),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Battery ?" bottom, neon pill
        Positioned(
          bottom: 44,
          left: 24,
          right: 24,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.black.withValues(alpha: 0.5),
              border: Border.all(
                color: sec.withValues(alpha: 0.5 + pulse * 0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(color: sec.withValues(alpha: pulse * 0.4), blurRadius: 16),
                BoxShadow(color: p.withValues(alpha: pulse * 0.15), blurRadius: 32),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bolt,
                  color: sec,
                  size: 16,
                  shadows: [Shadow(color: sec, blurRadius: 8)],
                ),
                const SizedBox(width: 6),
                Text(
                  '${s.widget.batteryLevel}%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    shadows: [Shadow(color: sec, blurRadius: 8)],
                  ),
                ),
                Container(
                  width: 1,
                  height: 16,
                  color: sec.withValues(alpha: 0.35),
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                Text(
                  'FULL IN ${s._estimatedTime().toUpperCase()}',
                  style: TextStyle(
                    color: sec.withValues(alpha: 0.65),
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 13. CANDY JAR ?" pink/pastel playful, big bubbly time top
// ...............................................................................

class _CandyOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _CandyOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),
        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 14),
              // Bubbly candy-colored time
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      colors: [p.withValues(alpha: 0.25), sec.withValues(alpha: 0.15)],
                    ),
                    border: Border.all(color: p.withValues(alpha: 0.5), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: p.withValues(alpha: pulse * 0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        s._timeStr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 50,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(color: p, blurRadius: 12),
                            Shadow(color: sec.withValues(alpha: 0.5), blurRadius: 24),
                          ],
                        ),
                      ),
                      Text(
                        s._dateLong,
                        style: TextStyle(
                          color: sec.withValues(alpha: 0.9),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ContainerAnimation(
                animation: s.widget.animation,
                batteryLevel: s.widget.batteryLevel,
              ),
              const Spacer(),
              // Sweet battery row
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 36),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🔋', style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Text(
                      '${s.widget.batteryLevel}%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(color: p, blurRadius: 8)],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '·  ${s._estimatedTime()}',
                      style: TextStyle(color: p.withValues(alpha: 0.7), fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    Text('🔋', style: const TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 14. COFFEE CUP ?" warm brown notecard style, cozy
// ...............................................................................

class _CoffeeOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _CoffeeOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;

    return Stack(
      children: [
        _backBtn(context, sec, isApplied: s.widget.isApplied),
        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 14),
              // Notecard/receipt style top
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A0B00).withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                    border: Border(
                      top: BorderSide(color: sec.withValues(alpha: 0.5), width: 2),
                      bottom: BorderSide(color: sec.withValues(alpha: 0.5), width: 2),
                      left: BorderSide(color: p.withValues(alpha: 0.2)),
                      right: BorderSide(color: p.withValues(alpha: 0.2)),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        s._timeStr,
                        style: TextStyle(
                          color: sec,
                          fontSize: 58,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -1,
                          shadows: [Shadow(color: p, blurRadius: 10)],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 20,
                            height: 1,
                            color: sec.withValues(alpha: 0.4),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            s._dateLong,
                            style: TextStyle(
                              color: sec.withValues(alpha: 0.6),
                              fontSize: 10,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 20,
                            height: 1,
                            color: sec.withValues(alpha: 0.4),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ContainerAnimation(
                animation: s.widget.animation,
                batteryLevel: s.widget.batteryLevel,
              ),
              const Spacer(),
              // Cozy bottom row
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 36),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A0B00).withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sec.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('☕', style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Text(
                        '${s.widget.batteryLevel}%',
                        style: TextStyle(
                          color: sec,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'u{23F1} ${s._estimatedTime()} kaldı',
                        style: TextStyle(
                          color: sec.withValues(alpha: 0.5),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 15. BEER GLASS ?" golden pub board style, top-left chalk text
// ...............................................................................

class _BeerOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _BeerOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 14),
              // Pub chalkboard top-left
              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s._timeStr,
                      style: TextStyle(
                        color: p,
                        fontSize: 72,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        shadows: [
                          Shadow(color: p, blurRadius: 18),
                          Shadow(color: sec.withValues(alpha: 0.3), blurRadius: 40),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s._dateLong,
                          style: TextStyle(
                            color: p.withValues(alpha: 0.6),
                            fontSize: 12,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Center(
                child: ContainerAnimation(
                  animation: s.widget.animation,
                  batteryLevel: s.widget.batteryLevel,
                ),
              ),
              const Spacer(),
              // Foam bar at bottom
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: p.withValues(alpha: 0.12 + pulse * 0.06),
                    border: Border.all(color: p.withValues(alpha: 0.4), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: p.withValues(alpha: pulse * 0.35),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('🔋', style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                      Text(
                        '${s.widget.batteryLevel}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          shadows: [Shadow(color: p, blurRadius: 8)],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 18,
                        color: p.withValues(alpha: 0.4),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      Text(
                        s._estimatedTime(),
                        style: TextStyle(
                          color: p.withValues(alpha: 0.75),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 16. FISH TANK ?" aqua bubble, time bottom-right like a label
// ...............................................................................

class _FishOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _FishOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, Colors.white70, isApplied: s.widget.isApplied),

        // Fish tank is wide ?" center the animation
        SafeArea(
          child: Column(
            children: [
              // Time ?" top center, aqua floating
              const SizedBox(height: 18),
              Center(
                child: Column(
                  children: [
                    Text(
                      s._timeStr,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 64,
                        fontWeight: FontWeight.w100,
                        letterSpacing: -2,
                        shadows: [
                          Shadow(
                            color: p.withValues(alpha: 0.5 + pulse * 0.2),
                            blurRadius: 20,
                          ),
                          Shadow(color: sec.withValues(alpha: 0.3), blurRadius: 40),
                        ],
                      ),
                    ),
                    Text(
                      s._dateLong,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.35),
                        fontSize: 12,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ContainerAnimation(
                animation: s.widget.animation,
                batteryLevel: s.widget.batteryLevel,
              ),
              const Spacer(),
              // Bubble battery badges
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _BubbleBadge(
                    text: '${s.widget.batteryLevel}%',
                    color: p,
                    pulse: pulse,
                  ),
                  const SizedBox(width: 10),
                  _BubbleBadge(
                    text: '⚡ ${s._estimatedTime()}',
                    color: sec,
                    pulse: pulse * 0.7,
                  ),
                ],
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ],
    );
  }
}

class _BubbleBadge extends StatelessWidget {
  final String text;
  final Color color;
  final double pulse;
  const _BubbleBadge({
    required this.text,
    required this.color,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(50),
        color: Colors.black.withValues(alpha: 0.35),
        border: Border.all(
          color: color.withValues(alpha: 0.45 + pulse * 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: pulse * 0.3),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(color: color, blurRadius: 6)],
        ),
      ),
    );
  }
}

// ...............................................................................
// 17. BUBBLE TEA ?" kawaii, pink centered, pearl dots deco
// ...............................................................................

class _BubbleTeaOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _BubbleTeaOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),
        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Cute pill header
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: Colors.black.withValues(alpha: 0.3),
                    border: Border.all(
                      color: p.withValues(alpha: 0.45 + pulse * 0.15),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: p.withValues(alpha: pulse * 0.35),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (b) =>
                            LinearGradient(colors: [p, sec]).createShader(b),
                        child: Text(
                          s._timeStr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 52,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                      Text(
                        s._dateLong,
                        style: TextStyle(
                          color: p.withValues(alpha: 0.65),
                          fontSize: 10,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ContainerAnimation(
                animation: s.widget.animation,
                batteryLevel: s.widget.batteryLevel,
              ),
              const Spacer(),
              // Pearl dot decoration + battery
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < 5; i++) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (i % 2 == 0 ? p : sec).withValues(alpha: 
                              0.5 + pulse * 0.3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (i % 2 == 0 ? p : sec).withValues(alpha: 0.3),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        if (i < 4) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '🔋  ${s.widget.batteryLevel}%  ·  ${s._estimatedTime()}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      shadows: [Shadow(color: p, blurRadius: 6)],
                    ),
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 18. POTION ?" mystical arcane, rune-border time, bottom-right
// ...............................................................................

class _PotionOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _PotionOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;
    final cycle = s._cycleCtrl.value;

    return Stack(
      children: [
        _backBtn(context, sec, isApplied: s.widget.isApplied),

        // Arcane time ?" top center, mystical
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Center(
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Rotating outer ring
                        Transform.rotate(
                          angle: cycle * math.pi * 2,
                          child: Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: p.withValues(alpha: 0.2 + pulse * 0.1),
                                width: 1,
                              ),
                            ),
                            child: CustomPaint(
                              painter: _RuneRingPainter(
                                color: p,
                                opacity: 0.3 + pulse * 0.15,
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s._timeStr,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 44,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 1,
                                shadows: [
                                  Shadow(color: p, blurRadius: 16),
                                  Shadow(
                                    color: sec.withValues(alpha: 0.4),
                                    blurRadius: 32,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              s._dateStr,
                              style: TextStyle(
                                color: sec.withValues(alpha: 0.65),
                                fontSize: 9,
                                letterSpacing: 3,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Bottom battery ?" mystical vial style
        Positioned(
          bottom: 36,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: Colors.black.withValues(alpha: 0.4),
                border: Border.all(color: p.withValues(alpha: 0.4 + pulse * 0.2)),
                boxShadow: [
                  BoxShadow(color: p.withValues(alpha: pulse * 0.4), blurRadius: 20),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('🔋', style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  ShaderMask(
                    shaderCallback: (b) =>
                        LinearGradient(colors: [p, sec]).createShader(b),
                    child: Text(
                      '${s.widget.batteryLevel}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 14,
                    color: p.withValues(alpha: 0.35),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  Text(
                    s._estimatedTime(),
                    style: TextStyle(color: sec.withValues(alpha: 0.7), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ContainerAnimation placed between
        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 160),
              const Spacer(),
              ContainerAnimation(
                animation: s.widget.animation,
                batteryLevel: s.widget.batteryLevel,
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ],
    );
  }
}

class _RuneRingPainter extends CustomPainter {
  final Color color;
  final double opacity;
  const _RuneRingPainter({required this.color, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 4;
    const marks = 8;
    final p = Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < marks; i++) {
      final angle = i * math.pi * 2 / marks;
      final inner = r - 8;
      canvas.drawLine(
        Offset(cx + inner * math.cos(angle), cy + inner * math.sin(angle)),
        Offset(cx + r * math.cos(angle), cy + r * math.sin(angle)),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_RuneRingPainter o) => o.opacity != opacity;
}

// ...............................................................................
// 19. iPHONE STYLE OVERLAY ?" iOS lock-screen aesthetic
// ...............................................................................

class _iPhoneStyleOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _iPhoneStyleOverlay({required this.s});

  String get _typeEmoji {
    switch (s.widget.animation.type) {
      case AnimationType.magSafe:
        return '🧲';
      case AnimationType.proMax:
        return '📱';
      case AnimationType.dynamicIsland:
        return '🔹';
      case AnimationType.titanium:
        return '⚙️';
      case AnimationType.appleGlass:
        return '👓';
      default:
        return '🍎';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final pulse = s._pulseCtrl.value;
    final level = s.widget.batteryLevel;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // iOS-style date + time ?" centered, ultra-clean
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Date label (thin, small, iOS style)
              Text(
                s._dateLong,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              // Time ?" large, light weight (iOS font weight look)
              Text(
                s._timeStr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 88,
                  fontWeight: FontWeight.w200,
                  letterSpacing: -3,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 32),
              // Battery circle indicator
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // track
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: 1,
                        strokeWidth: 5,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    // progress
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: level / 100,
                        strokeWidth: 5,
                        strokeCap: StrokeCap.round,
                        valueColor: AlwaysStoppedAnimation(p),
                      ),
                    ),
                    // center text
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$level',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            shadows: [Shadow(color: p, blurRadius: 8)],
                          ),
                        ),
                        Text('%', style: TextStyle(color: p, fontSize: 9)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Charging label
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt, color: p, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Şarj Oluyor  ·  ${s._estimatedTime()}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Type badge ?" top right
        Positioned(
          top: 0,
          right: 16,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.withValues(alpha: 0.3 + pulse * 0.2)),
                ),
                child: Text(
                  '$_typeEmoji  ${s.widget.animation.name}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 20. NATURE STYLE OVERLAY ?" organic, themed per sub-type
// ...............................................................................

class _NatureStyleOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _NatureStyleOverlay({required this.s});

  String get _emoji {
    switch (s.widget.animation.type) {
      case AnimationType.rain:
        return '🌧️';
      case AnimationType.forest:
        return '🌲';
      case AnimationType.cherryBlossom:
        return '🌸';
      case AnimationType.thunderStorm:
        return '⛈️';
      case AnimationType.snowfall:
        return '❄️';
      case AnimationType.tropicalSunset:
        return '🌅';
      default:
        return '💫';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Top: time + emoji
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Center(
                child: Column(
                  children: [
                    Text(_emoji, style: const TextStyle(fontSize: 36)),
                    const SizedBox(height: 8),
                    Text(
                      s._timeStr,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 78,
                        fontWeight: FontWeight.w200,
                        letterSpacing: -2,
                        shadows: [
                          Shadow(
                            color: p.withValues(alpha: 0.6 + pulse * 0.3),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      s._dateLong,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 12,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Bottom: battery pill
        Positioned(
          bottom: 44,
          left: 28,
          right: 28,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: Colors.black.withValues(alpha: 0.35),
              border: Border.all(
                color: p.withValues(alpha: 0.4 + pulse * 0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(color: p.withValues(alpha: pulse * 0.35), blurRadius: 20),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Text(
                  '${s.widget.batteryLevel}%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    shadows: [Shadow(color: p, blurRadius: 8)],
                  ),
                ),
                Container(
                  width: 1,
                  height: 16,
                  color: p.withValues(alpha: 0.35),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                ),
                Text(
                  s._estimatedTime(),
                  style: TextStyle(
                    color: sec.withValues(alpha: 0.75),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 21. COSMIC STYLE OVERLAY ?" space / sci-fi aesthetic
// ...............................................................................

class _CosmicStyleOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _CosmicStyleOverlay({required this.s});

  String get _emoji {
    switch (s.widget.animation.type) {
      case AnimationType.starField:
        return 'u{2728}';
      case AnimationType.galaxy:
        return 'u{1F30C}';
      case AnimationType.blackHole:
        return 'u{1F311}';
      case AnimationType.nebula2:
        return 'u{1F320}';
      case AnimationType.comet:
        return 'u{2604}u{FE0F}';
      case AnimationType.milkyWay:
        return 'u{1F30C}';
      default:
        return 'u{1F4AB}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final sec = s.widget.animation.secondaryColor;
    final pulse = s._pulseCtrl.value;
    final cycle = s._cycleCtrl.value;

    return Stack(
      children: [
        _backBtn(context, p, isApplied: s.widget.isApplied),

        // Top right: coordinate-style data panel
        Positioned(
          top: 0,
          right: 12,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'RA ${(cycle * 24).toStringAsFixed(1)}h',
                    style: TextStyle(
                      color: p.withValues(alpha: 0.5),
                      fontSize: 9,
                      fontFamily: 'monospace',
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    'DEC ${(pulse * 90).toStringAsFixed(1)}°',
                    style: TextStyle(
                      color: p.withValues(alpha: 0.5),
                      fontSize: 9,
                      fontFamily: 'monospace',
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Center: time + space style
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 8),
              ShaderMask(
                shaderCallback: (b) => LinearGradient(
                  colors: [Colors.white, p, sec],
                ).createShader(b),
                child: Text(
                  s._timeStr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 82,
                    fontWeight: FontWeight.w200,
                    letterSpacing: -3,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s._dateLong,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 12,
                  letterSpacing: 5,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 30),
              // Sci-fi battery row
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  border: Border.all(color: p.withValues(alpha: 0.3 + pulse * 0.2)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'PWR',
                      style: TextStyle(
                        color: p.withValues(alpha: 0.5),
                        fontSize: 8,
                        letterSpacing: 2,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 60,
                      height: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: s.widget.batteryLevel / 100,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: AlwaysStoppedAnimation(p),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${s.widget.batteryLevel}%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                        shadows: [Shadow(color: p, blurRadius: 6)],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Bottom: ETA
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              'u{23F1} ${s._estimatedTime()} kaldı',
              style: TextStyle(
                color: p.withValues(alpha: 0.45),
                fontSize: 11,
                letterSpacing: 2,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ...............................................................................
// 22. KAPİBARA OVERLAY ?" Türkçe saat / tarih / Yarj bilgisi, GIF üzeri
// ...............................................................................

class _CapybaraOverlay extends StatelessWidget {
  final _ChargingScreenState s;
  const _CapybaraOverlay({required this.s});

  @override
  Widget build(BuildContext context) {
    final p = s.widget.animation.primaryColor;
    final pulse = s._pulseCtrl.value;
    final level = s.widget.batteryLevel;

    return Stack(
      children: [
        _backBtn(context, Colors.white, isApplied: s.widget.isApplied),

        // ost bilgi Yeridi ?" saat + tarih
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  // Sol: saat
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s._timeStr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        _turkishDate(),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // SaY: batarya bilgisi
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bolt, color: p, size: 16),
                          Text(
                            '$level%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              shadows: [Shadow(color: p, blurRadius: 8)],
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '~${s._estimatedTime()} sonra tam',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // Alt bilgi ?" ince Yarj çubuYu + isim
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.withValues(alpha: 0.3 + pulse * 0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Şarj çubuYu
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: level / 100,
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation(p),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '✨  ${s.widget.animation.name}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Şarj Oluyor',
                        style: TextStyle(
                          color: p,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _turkishDate() {
    final now = DateTime.now();
    const gunler = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];
    const aylar = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return '${gunler[now.weekday - 1]}, ${now.day} ${aylar[now.month - 1]}';
  }
}
