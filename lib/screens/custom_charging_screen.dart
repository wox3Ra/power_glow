import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../widgets/charging_widgets.dart';

class CustomChargingScreen extends StatefulWidget {
  final bool isApplied;
  final int batteryLevel;

  const CustomChargingScreen({
    super.key,
    this.isApplied = false,
    this.batteryLevel = 0,
  });

  @override
  State<CustomChargingScreen> createState() => _CustomChargingScreenState();
}

class _CustomChargingScreenState extends State<CustomChargingScreen>
    with TickerProviderStateMixin {
  String? _imagePath;
  List<EditorWidgetData> _widgets = [];
  int _batteryLevel = 0;
  bool _loaded = false;

  late AnimationController _pulseCtrl;
  late AnimationController _cycleCtrl;
  late DateTime _now;
  late Timer _clockTimer;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _cycleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });

    if (widget.isApplied) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      WakelockPlus.enable();
    }

    _batteryLevel = widget.batteryLevel;
    _loadFromPrefs();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _cycleCtrl.dispose();
    _clockTimer.cancel();
    if (widget.isApplied) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      WakelockPlus.disable();
    }
    super.dispose();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('custom_image_path');
    final widgetsJson = prefs.getString('custom_widgets');
    List<EditorWidgetData> widgets = [];
    if (widgetsJson != null) {
      try {
        final list = jsonDecode(widgetsJson) as List;
        widgets = list
            .map((j) => EditorWidgetData.fromJson(j as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    if (widgets.isEmpty) {
      widgets = [
        EditorWidgetData(
          id: 'clock_default',
          type: EditorWidgetType.clock,
          x: 0.5,
          y: 0.37,
        ),
        EditorWidgetData(
          id: 'label_default',
          type: EditorWidgetType.chargingLabel,
          x: 0.5,
          y: 0.68,
        ),
      ];
    }
    if (_batteryLevel == 0) {
      try {
        _batteryLevel = await Battery().batteryLevel;
      } catch (_) {}
    }
    if (mounted)
      setState(() {
        _imagePath = path;
        _widgets = widgets;
        _loaded = true;
      });
  }

  String _etaStr() {
    final min = ((100 - _batteryLevel) * 1.2).round();
    if (min < 60) return '$min dakika';
    return '${min ~/ 60} saat ${min % 60} dk';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: !_loaded
          ? const SizedBox.expand()
          : AnimatedBuilder(
              animation: Listenable.merge([_pulseCtrl, _cycleCtrl]),
              builder: (ctx, _) {
                final size = MediaQuery.of(ctx).size;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildBackground(),
                    Container(color: Colors.black.withValues(alpha: 0.28)),
                    ..._widgets.map((w) => _buildWidget(w, size)),
                    if (!widget.isApplied) _buildBackBtn(),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildBackground() {
    if (_imagePath != null && File(_imagePath!).existsSync()) {
      return Image.file(
        File(_imagePath!),
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );
    }
    return Container(color: const Color(0xFF0A0A14));
  }

  Widget _buildWidget(EditorWidgetData w, Size size) {
    final pulse = _pulseCtrl.value;
    final cycle = _cycleCtrl.value;
    final color = w.color;

    Widget built;
    switch (w.type) {
      case EditorWidgetType.clock:
        built = buildClockWidget(
          style: w.styleIndex,
          color: color,
          now: _now,
          pulse: pulse,
          cycle: cycle,
        );
      case EditorWidgetType.date:
        built = buildDateWidget(style: w.styleIndex, color: color, now: _now);
      case EditorWidgetType.battery:
        built = buildBatteryWidget(
          style: w.styleIndex,
          color: color,
          level: _batteryLevel,
          pulse: pulse,
        );
      case EditorWidgetType.chargingLabel:
        built = buildChargingLabelWidget(
          style: w.styleIndex,
          color: color,
          level: _batteryLevel,
          eta: _etaStr(),
          pulse: pulse,
        );
    }

    return Align(
      alignment: Alignment(w.x * 2 - 1, w.y * 2 - 1),
      child: Transform.scale(scale: w.scale, child: built),
    );
  }

  Widget _buildBackBtn() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.only(left: 12, top: 4),
      child: Align(
        alignment: Alignment.topLeft,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white70,
              size: 16,
            ),
          ),
        ),
      ),
    ),
  );
}
