import 'dart:math' as math;
import 'package:flutter/material.dart';

// "?"?"? Data Model "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

enum EditorWidgetType { clock, date, battery, chargingLabel }

class EditorWidgetData {
  final String id;
  final EditorWidgetType type;
  int styleIndex;
  double x; // 0.0-1.0 fractional of canvas
  double y;
  double scale;
  int colorValue;

  EditorWidgetData({
    required this.id,
    required this.type,
    this.styleIndex = 0,
    this.x = 0.5,
    this.y = 0.4,
    this.scale = 1.0,
    this.colorValue = 0xFFFFFFFF,
  });

  Color get color => Color(colorValue);

  static int maxStyles(EditorWidgetType t) {
    switch (t) {
      case EditorWidgetType.clock:
        return 10;
      case EditorWidgetType.date:
        return 6;
      case EditorWidgetType.battery:
        return 6;
      case EditorWidgetType.chargingLabel:
        return 4;
    }
  }

  static String typeName(EditorWidgetType t) {
    switch (t) {
      case EditorWidgetType.clock:
        return 'Saat';
      case EditorWidgetType.date:
        return 'Tarih';
      case EditorWidgetType.battery:
        return 'Batarya';
      case EditorWidgetType.chargingLabel:
        return 'Şarj Yazısı';
    }
  }

  static IconData typeIcon(EditorWidgetType t) {
    switch (t) {
      case EditorWidgetType.clock:
        return Icons.access_time_rounded;
      case EditorWidgetType.date:
        return Icons.calendar_today_rounded;
      case EditorWidgetType.battery:
        return Icons.battery_charging_full_rounded;
      case EditorWidgetType.chargingLabel:
        return Icons.bolt_rounded;
    }
  }

  static List<String> styleNames(EditorWidgetType t) {
    switch (t) {
      case EditorWidgetType.clock:
        return [
          'iOS',
          'Neon',
          'Terminal',
          'Retro',
          'Minimal',
          'Floating',
          'Bubble',
          'Cosmos',
          'Bold',
          'Analog',
        ];
      case EditorWidgetType.date:
    return ['Hap', 'Minimal', 'Rozet', 'Bölü', 'Tam', 'Yığın'];
      case EditorWidgetType.battery:
    return ['Yay', 'Çubuk', 'Kapsül', 'Orb', 'Metin', 'Şarj'];
      case EditorWidgetType.chargingLabel:
        return ['Durum', 'Süre', 'İkisi', 'Parlak'];
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'style': styleIndex,
    'x': x,
    'y': y,
    'scale': scale,
    'color': colorValue,
  };

  factory EditorWidgetData.fromJson(Map<String, dynamic> j) => EditorWidgetData(
    id: j['id'],
    type: EditorWidgetType.values.firstWhere(
      (t) => t.name == j['type'],
      orElse: () => EditorWidgetType.clock,
    ),
    styleIndex: j['style'] ?? 0,
    x: (j['x'] as num).toDouble(),
    y: (j['y'] as num).toDouble(),
    scale: (j['scale'] as num).toDouble(),
    colorValue: j['color'],
  );

  EditorWidgetData copyWith({
    int? styleIndex,
    double? x,
    double? y,
    double? scale,
    int? colorValue,
  }) => EditorWidgetData(
    id: id,
    type: type,
    styleIndex: styleIndex ?? this.styleIndex,
    x: x ?? this.x,
    y: y ?? this.y,
    scale: scale ?? this.scale,
    colorValue: colorValue ?? this.colorValue,
  );
}

// "?"?"? Preset Colors "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

const presetColors = [
  Color(0xFFFFFFFF), // White
  Color(0xFFBBBBBB), // Silver
  Color(0xFF80D8FF), // Light blue
  Color(0xFF00F5FF), // Cyan
  Color(0xFF00BCD4), // Teal
  Color(0xFF4FC3F7), // Sky blue
  Color(0xFF2979FF), // Blue
  Color(0xFF7C4DFF), // Purple
  Color(0xFF651FFF), // Deep purple
  Color(0xFFE040FB), // Fuchsia
  Color(0xFFFF00AA), // Hot pink
  Color(0xFFFF6B8A), // Pink
  Color(0xFFFF4444), // Red
  Color(0xFFFF6B35), // Orange
  Color(0xFFFF9800), // Amber
  Color(0xFFFFD700), // Gold
  Color(0xFFCCFF00), // Lime
  Color(0xFF00FF88), // Mint
  Color(0xFF32D74B), // Green
  Color(0xFFFFAA00), // Yellow-orange
];

// "?"?"? Clock Widget "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

Widget buildClockWidget({
  required int style,
  required Color color,
  required DateTime now,
  required double pulse,
  required double cycle,
}) {
  final h = now.hour.toString().padLeft(2, '0');
  final m = now.minute.toString().padLeft(2, '0');
  final s = now.second.toString().padLeft(2, '0');
  final timeStr = '$h:$m';

  switch (style % 10) {
    case 0: // iOS
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            timeStr,
            style: TextStyle(
              color: Colors.white,
              fontSize: 72,
              fontWeight: FontWeight.w200,
              letterSpacing: -4,
              height: 1.0,
              shadows: [Shadow(color: color.withValues(alpha: 0.3), blurRadius: 10)],
            ),
          ),
          Text(
            s,
            style: TextStyle(
              color: color.withValues(alpha: 0.5),
              fontSize: 15,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      );

    case 1: // Neon
      return Text(
        timeStr,
        style: TextStyle(
          color: Colors.white,
          fontSize: 70,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          shadows: [
            Shadow(color: color, blurRadius: 20 + pulse * 20),
            Shadow(color: color.withValues(alpha: 0.4), blurRadius: 50),
          ],
        ),
      );

    case 2: // Terminal
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '> SİSTEM.ZAMAN',
              style: TextStyle(
                color: color.withValues(alpha: 0.5),
                fontSize: 8,
                fontFamily: 'monospace',
                letterSpacing: 1,
              ),
            ),
            Text(
              timeStr,
              style: TextStyle(
                color: color,
                fontSize: 52,
                fontWeight: FontWeight.w900,
                fontFamily: 'monospace',
                shadows: [Shadow(color: color, blurRadius: 12)],
              ),
            ),
          ],
        ),
      );

    case 3: // Retro
      return Stack(
        alignment: Alignment.center,
        children: [
          Text(
            timeStr,
            style: TextStyle(
              fontSize: 68,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..color = color.withValues(alpha: 0.4 + pulse * 0.3)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
            ),
          ),
          Text(
            timeStr,
            style: TextStyle(
              color: Colors.white,
              fontSize: 68,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              shadows: [Shadow(color: color, blurRadius: 14)],
            ),
          ),
        ],
      );

    case 4: // Minimal
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            timeStr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 76,
              fontWeight: FontWeight.w100,
              letterSpacing: -4,
              height: 1.0,
            ),
          ),
          Container(
            width: 50,
            height: 1.5,
            color: color.withValues(alpha: 0.6),
            margin: const EdgeInsets.only(top: 6),
          ),
        ],
      );

    case 5: // Floating
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _floatBlock(h, color),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              ':',
              style: TextStyle(
                color: color,
                fontSize: 50,
                fontWeight: FontWeight.w200,
              ),
            ),
          ),
          _floatBlock(m, color),
        ],
      );

    case 6: // Bubble
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: Colors.black.withValues(alpha: 0.45),
          border: Border.all(
            color: color.withValues(alpha: 0.4 + pulse * 0.2),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2 + pulse * 0.15),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Text(
          timeStr,
          style: TextStyle(
            color: Colors.white,
            fontSize: 58,
            fontWeight: FontWeight.w700,
            letterSpacing: -2,
            shadows: [Shadow(color: color, blurRadius: 12)],
          ),
        ),
      );

    case 7: // Cosmos
      return ShaderMask(
        shaderCallback: (b) => LinearGradient(
          colors: [Colors.white, color, Colors.white],
          stops: [0.0, 0.5 + cycle * 0.1, 1.0],
        ).createShader(b),
        child: Text(
          timeStr,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 72,
            fontWeight: FontWeight.w200,
            letterSpacing: -3,
            height: 1.0,
          ),
        ),
      );

    case 8: // Bold
      return Text(
        timeStr,
        style: TextStyle(
          color: Colors.white,
          fontSize: 76,
          fontWeight: FontWeight.w900,
          letterSpacing: -2,
          height: 1.0,
          shadows: [
            Shadow(color: color, blurRadius: 20),
            Shadow(color: color.withValues(alpha: 0.4), blurRadius: 50),
          ],
        ),
      );

    case 9: // Analog
      return SizedBox(
        width: 160,
        height: 160,
        child: CustomPaint(
          painter: _AnalogClockPainter(now: now, color: color, pulse: pulse),
        ),
      );

    default:
      return Text(timeStr, style: TextStyle(color: color, fontSize: 60));
  }
}

Widget _floatBlock(String t, Color c) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  decoration: BoxDecoration(
    color: Colors.black.withValues(alpha: 0.4),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: c.withValues(alpha: 0.3)),
  ),
  child: Text(
    t,
    style: TextStyle(
      color: Colors.white,
      fontSize: 52,
      fontWeight: FontWeight.w300,
      shadows: [Shadow(color: c, blurRadius: 10)],
    ),
  ),
);

// "?"?"? Date Widget "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

Widget buildDateWidget({
  required int style,
  required Color color,
  required DateTime now,
}) {
  const days = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];
  const daysS = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  const months = [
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
  const monsS = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];
  final day = days[now.weekday - 1];
  final dayS = daysS[now.weekday - 1];
  final mon = months[now.month - 1];
  final monS = monsS[now.month - 1];
  final d = now.day;

  switch (style % 6) {
    case 0: // Hap
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(
          '$day, $d $mon',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

    case 1: // Minimal
      return Text(
        '$dayS  $d  $monS'.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 13,
          letterSpacing: 4,
          fontWeight: FontWeight.w600,
        ),
      );

    case 2: // Rozet
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$monS'.toUpperCase(),
              style: TextStyle(
                color: color,
                fontSize: 9,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '$d',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ],
        ),
      );

    case 3: // Bölü
      return Text(
        '${d.toString().padLeft(2, "0")} / ${now.month.toString().padLeft(2, "0")} / ${now.year}',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 14,
          letterSpacing: 2,
          fontWeight: FontWeight.w300,
          fontFamily: 'monospace',
        ),
      );

    case 4: // Tam
      return Text(
        '$d $mon ${now.year}, $day',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 13,
          letterSpacing: 0.5,
          fontWeight: FontWeight.w300,
        ),
      );

        case 5: // Yığın
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            dayS.toUpperCase(),
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 10,
              letterSpacing: 3,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '$d',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w200,
              height: 1.1,
            ),
          ),
          Text(
            mon.toUpperCase(),
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 10,
              letterSpacing: 3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );

    default:
      return Text(
        '$day, $d $mon',
        style: TextStyle(color: color, fontSize: 13),
      );
  }
}

// "?"?"? Battery Widget "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

Widget buildBatteryWidget({
  required int style,
  required Color color,
  required int level,
  required double pulse,
}) {
  switch (style % 6) {
    case 0: // Yay (arc)
      return SizedBox(
        width: 80,
        height: 80,
        child: CustomPaint(
          painter: _ArcPainter(
            progress: level / 100,
            color: color,
            pulse: pulse,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$level',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: color, blurRadius: 6)],
                  ),
                ),
                Text(
                  '%',
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      case 1: // Çubuk
      return Container(
        width: 160,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.bolt, color: color, size: 12),
                const SizedBox(width: 4),
                Text(
                  '$level%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: level / 100,
                minHeight: 5,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      );

    case 2: // Kapsül
      return CustomPaint(
        size: const Size(60, 30),
        painter: _CapsulePainter(level: level, color: color, pulse: pulse),
        child: Center(
          child: Text(
            '$level%',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );

    case 3: // Orb
      return Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.35),
          border: Border.all(
            color: color.withValues(alpha: 0.4 + pulse * 0.2),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2 + pulse * 0.15),
              blurRadius: 20,
            ),
          ],
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.15 + pulse * 0.08),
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
                fontSize: 18,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(color: color, blurRadius: 8)],
              ),
            ),
            Text('%', style: TextStyle(color: color, fontSize: 9)),
          ],
        ),
      );

    case 4: // Metin
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.battery_charging_full, color: color, size: 20),
          const SizedBox(width: 6),
          Text(
            '$level%',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              shadows: [Shadow(color: color, blurRadius: 8)],
            ),
          ),
        ],
      );

    case 5: // Şarj
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color.withValues(alpha: 0.5 + pulse * 0.2)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2 + pulse * 0.15),
              blurRadius: 16,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt, color: color, size: 16),
            Text(
              ' $level%',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                shadows: [Shadow(color: color, blurRadius: 6)],
              ),
            ),
          ],
        ),
      );

    default:
      return Text(
        '$level%',
        style: TextStyle(
          color: color,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      );
  }
}

// "?"?"? Charging Label Widget "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

Widget buildChargingLabelWidget({
  required int style,
  required Color color,
  required int level,
  required String eta,
  required double pulse,
}) {
  switch (style % 4) {
    case 0: // Durum
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            'Şarj Oluyor',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              shadows: [Shadow(color: color.withValues(alpha: 0.5), blurRadius: 6)],
            ),
          ),
        ],
      );

    case 1: // Süre
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          '~$eta kaldı',
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      );

    case 2: // İkisi
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3 + pulse * 0.15)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt, color: color, size: 13),
                const SizedBox(width: 4),
                Text(
                  'Şarj Oluyor  ·  $level%',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '~$eta kaldı',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 10,
              ),
            ),
          ],
        ),
      );

    case 3: // Parlak
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.1)],
          ),
          border: Border.all(color: color.withValues(alpha: 0.5 + pulse * 0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25 + pulse * 0.2),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt, color: color, size: 16),
            Text(
              '  Şarj Oluyor',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                shadows: [Shadow(color: color, blurRadius: 8)],
              ),
            ),
          ],
        ),
      );

    default:
      return Text('Şarj Oluyor', style: TextStyle(color: color, fontSize: 14));
  }
}

// "?"?"? Painters "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _AnalogClockPainter extends CustomPainter {
  final DateTime now;
  final Color color;
  final double pulse;
  const _AnalogClockPainter({
    required this.now,
    required this.color,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    canvas.drawCircle(c, r, Paint()..color = Colors.black.withValues(alpha: 0.45));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withValues(alpha: 0.5 + pulse * 0.3),
    );
    final tickP = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6 - math.pi / 2;
      final major = i % 3 == 0;
      tickP.color = color.withValues(alpha: major ? 0.8 : 0.3);
      tickP.strokeWidth = major ? 2.5 : 1.5;
      canvas.drawLine(
        Offset(
          c.dx + (r - (major ? 16 : 10)) * math.cos(a),
          c.dy + (r - (major ? 16 : 10)) * math.sin(a),
        ),
        Offset(c.dx + (r - 4) * math.cos(a), c.dy + (r - 4) * math.sin(a)),
        tickP,
      );
    }
    void hand(double angle, double len, Color col, double w) {
      canvas.drawLine(
        c,
        Offset(c.dx + len * math.cos(angle), c.dy + len * math.sin(angle)),
        Paint()
          ..color = col
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round,
      );
    }

    final hA =
        (now.hour % 12 + now.minute / 60) / 12 * 2 * math.pi - math.pi / 2;
    final mA = now.minute / 60 * 2 * math.pi - math.pi / 2;
    final sA = now.second / 60 * 2 * math.pi - math.pi / 2;
    hand(hA, r * 0.5, Colors.white, 5);
    hand(mA, r * 0.72, Colors.white, 3);
    hand(sA, r * 0.78, color, 1.5);
    canvas.drawCircle(
      c,
      5,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 + pulse * 4),
    );
    canvas.drawCircle(c, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_AnalogClockPainter o) => o.now != now || o.pulse != pulse;
}

class _ArcPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double pulse;
  const _ArcPainter({
    required this.progress,
    required this.color,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 6;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = Colors.white12,
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = color.withValues(alpha: 0.15 + pulse * 0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter o) =>
      o.progress != progress || o.pulse != pulse;
}

class _CapsulePainter extends CustomPainter {
  final int level;
  final Color color;
  final double pulse;
  const _CapsulePainter({
    required this.level,
    required this.color,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 4, size.width - 8, size.height - 8),
      const Radius.circular(4),
    );
    final tip = Rect.fromLTWH(size.width - 7, size.height / 2 - 5, 6, 10);
    canvas.drawRRect(body, Paint()..color = Colors.white12);
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color.withValues(alpha: 0.6),
    );
    canvas.drawRect(tip, Paint()..color = color.withValues(alpha: 0.5));
    final filled = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 6, (size.width - 12) * (level / 100), size.height - 12),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      filled,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + pulse * 3),
    );
  }

  @override
  bool shouldRepaint(_CapsulePainter o) => o.level != level || o.pulse != pulse;
}
