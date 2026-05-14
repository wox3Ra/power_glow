import 'dart:async';
import 'package:flutter/material.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:home_widget/home_widget.dart';
import 'home_screen.dart';
import 'custom_screen.dart';
import 'tips_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  final _battery = Battery();
  BatteryState _prevState = BatteryState.unknown;
  DateTime? _chargeStartTime;
  int _chargeStartLevel = 0;
  late StreamSubscription<BatteryState> _batterySub;
  bool _soundEnabled = true;

  static const _pages = [
    HomeScreen(),
    CustomScreen(),
    TipsScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadSoundPref();
    _batterySub = _battery.onBatteryStateChanged.listen(_onBatteryStateChanged);
  }

  @override
  void dispose() {
    _batterySub.cancel();
    super.dispose();
  }

  Future<void> _loadSoundPref() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool('chargeSoundEnabled') ?? true;
  }

  Future<void> _onBatteryStateChanged(BatteryState state) async {
    final level = await _battery.batteryLevel;

    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool('chargeSoundEnabled') ?? true;

    if (state == BatteryState.charging && _prevState != BatteryState.charging) {
      if (_soundEnabled) {
        FlutterRingtonePlayer().playNotification();
      }
      _chargeStartTime = DateTime.now();
      _chargeStartLevel = level;
    }

    if (_prevState == BatteryState.charging &&
        state != BatteryState.charging &&
        _chargeStartTime != null) {
      final session = ChargeSession(
        startTime: _chargeStartTime!,
        startLevel: _chargeStartLevel,
        endTime: DateTime.now(),
        endLevel: level,
      );
      if (session.durationMinutes >= 1) {
        await saveSession(session);
      }
      _chargeStartTime = null;
    }

    _prevState = state;

    await HomeWidget.saveWidgetData<String>('battery_level', '$level%');
    await HomeWidget.saveWidgetData<bool>(
      'is_charging',
      state == BatteryState.charging,
    );
    await HomeWidget.updateWidget(androidName: 'PowerGlowWidgetProvider');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: IndexedStack(
        index: _tab,
        children: List.generate(
          _pages.length,
          (i) => TickerMode(enabled: _tab == i, child: _pages[i]),
        ),
      ),
      bottomNavigationBar: _buildNav(),
    );
  }

  Widget _buildNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF080810),
        border: Border(top: BorderSide(color: Color(0xFF16162A), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              _navItem(
                0,
                Icons.auto_awesome_outlined,
                Icons.auto_awesome,
                'Temalar',
                const Color(0xFF00F5FF),
              ),
              _navItem(
                1,
                Icons.edit_outlined,
                Icons.edit,
                'Oluştur',
                const Color(0xFFFF6B35),
              ),
              _navItem(
                2,
                Icons.lightbulb_outline,
                Icons.lightbulb,
                'İpuçları',
                const Color(0xFFFFD700),
              ),
              _navItem(
                3,
                Icons.bar_chart_outlined,
                Icons.bar_chart,
                'İstatistik',
                const Color(0xFF00FF88),
              ),
              _navItem(
                4,
                Icons.settings_outlined,
                Icons.settings,
                'Ayarlar',
                const Color(0xFFBB00FF),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label,
    Color accent,
  ) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 44,
              height: 36,
              decoration: BoxDecoration(
                color: selected ? accent.withValues(alpha: 0.13) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                selected ? activeIcon : icon,
                color: selected ? accent : Colors.white30,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                color: selected ? accent : Colors.white30,
                fontSize: 9,
                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
