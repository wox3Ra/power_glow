import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_widget/home_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/animation_model.dart';
import 'charging_screen.dart';

class PreviewApplyScreen extends StatefulWidget {
  final AnimationModel initialAnimation;
  final int batteryLevel;
  final bool isCharging;

  const PreviewApplyScreen({
    super.key,
    required this.initialAnimation,
    required this.batteryLevel,
    this.isCharging = false,
  });

  @override
  State<PreviewApplyScreen> createState() => _PreviewApplyScreenState();
}

class _PreviewApplyScreenState extends State<PreviewApplyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationModel _current;
  final ScrollController _scrollCtrl = ScrollController();

  // Banner slide-in (one-shot, stays open)
  late AnimationController _bannerCtrl;
  late Animation<Offset> _bannerSlide;
  late Animation<double> _bannerFade;
  bool _bannerDismissed = false;

  // Customization state
  bool _soundEnabled = true;
  bool _autoLaunch = true;
  bool _showClock = false;
  bool _showBatteryPct = true;

  // Live clock
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _current = widget.initialAnimation;

    _bannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _bannerSlide = Tween<Offset>(
      begin: const Offset(0, -1.6),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _bannerCtrl, curve: Curves.easeOutBack));
    _bannerFade = CurvedAnimation(parent: _bannerCtrl, curve: Curves.easeOut);

    _loadPrefs();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrent();
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted) _bannerCtrl.forward();
      });
    });
  }

  @override
  void dispose() {
    _bannerCtrl.dispose();
    _scrollCtrl.dispose();
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _soundEnabled = prefs.getBool('chargeSoundEnabled') ?? true;
      _autoLaunch = prefs.getBool('autoLaunch') ?? true;
      _showClock = prefs.getBool('show_clock') ?? false;
      _showBatteryPct = prefs.getBool('show_battery_pct') ?? true;
    });
    if (_showClock) _startClock();
  }

  void _startClock() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  void _scrollToCurrent() {
    final index = builtinAnimations.indexWhere((a) => a.id == _current.id);
    if (index < 0 || !_scrollCtrl.hasClients) return;
    final offset = (index * 84.0) - 20;
    _scrollCtrl.animateTo(
      offset.clamp(0, _scrollCtrl.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _dismissBanner() {
    if (_bannerDismissed) return;
    setState(() => _bannerDismissed = true);
    _bannerCtrl.reverse();
  }

  void _reopenBanner() {
    setState(() => _bannerDismissed = false);
    _bannerCtrl.forward();
  }

  String get _estimatedTime {
    final remaining = 100 - widget.batteryLevel;
    if (remaining <= 0) return 'Tam dolu';
    if (remaining < 60) return '~$remaining dakika';
    final h = remaining ~/ 60;
    final m = remaining % 60;
    return m == 0 ? '~$h saat' : '~${h}sa ${m}dk';
  }

  String get _clockStr =>
      '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';

  // "?"? Toggles "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Future<void> _toggleSound() async {
    final val = !_soundEnabled;
    setState(() => _soundEnabled = val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('chargeSoundEnabled', val);
  }

  Future<void> _toggleAutoLaunch() async {
    final val = !_autoLaunch;
    setState(() => _autoLaunch = val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoLaunch', val);
  }

  Future<void> _toggleClock() async {
    final val = !_showClock;
    setState(() => _showClock = val);
    if (val) {
      _startClock();
    } else {
      _clockTimer?.cancel();
      _clockTimer = null;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_clock', val);
  }

  Future<void> _toggleBatteryPct() async {
    final val = !_showBatteryPct;
    setState(() => _showBatteryPct = val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_battery_pct', val);
  }

  // "?"? Color picker "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Future<void> _pickColor({required bool isPrimary}) async {
    Color tmp = isPrimary ? _current.primaryColor : _current.secondaryColor;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0E0E1A),
        title: Text(
          isPrimary ? 'Ana Renk' : 'İkincil Renk',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: tmp,
            onColorChanged: (c) => tmp = c,
            enableAlpha: false,
            hexInputBar: true,
            pickerAreaHeightPercent: 0.55,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam', style: TextStyle(color: Color(0xFF00F5FF))),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() {
      _current = isPrimary
          ? _current.copyWith(primaryColor: tmp)
          : _current.copyWith(secondaryColor: tmp);
    });
  }

  // "?"? Apply "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Future<void> _saveAndApply(Duration? autoClose) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_theme_id', _current.id);
    await prefs.setString('selected_category', _current.category.name);
    await prefs.setBool('custom_active', false);
    await prefs.setInt('color_p_${_current.id}', _current.primaryColor.toARGB32());
    await prefs.setInt('color_s_${_current.id}', _current.secondaryColor.toARGB32());
    await HomeWidget.saveWidgetData<String>('theme_name', _current.name);
    await HomeWidget.updateWidget(androidName: 'PowerGlowWidgetProvider');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChargingScreen(
          animation: _current,
          batteryLevel: widget.batteryLevel,
          isApplied: true,
          autoCloseAfter: autoClose,
        ),
      ),
    );
  }

  static const _ch = MethodChannel('com.powerglow.power_glow/channel');
  // ignore: unused_field

  Future<bool> _canUseFullScreenIntent() async {
    try {
      return await _ch.invokeMethod<bool>('canUseFullScreenIntent') ?? true;
    } catch (_) { return true; }
  }

  Future<void> _onApplyTapped() async {
    // Step 1: notification permission
    final notifStatus = await Permission.notification.status;
    if (!notifStatus.isGranted) {
      await Permission.notification.request();
      if (!mounted) return;
    }

    // Step 2: battery optimization + full-screen intent (Android 14+)
    final batteryStatus = await Permission.ignoreBatteryOptimizations.status;
    final canFsi = await _canUseFullScreenIntent();
    final needBattery = !batteryStatus.isGranted;
    final needFsi = !canFsi;

    if (needBattery || needFsi) {
      if (!mounted) return;
      final proceed = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        isDismissible: true,
        builder: (_) => _buildPermSheet(needBattery, needFsi),
      );
      if (!mounted) return;
      if (proceed == true) {
        if (needBattery) {
          // Show a guide dialog before the confusing system dialog
          await _showBatteryGuideDialog();
          if (!mounted) return;
          await Permission.ignoreBatteryOptimizations.request();
          if (!mounted) return;
        }
        if (needFsi) {
          await _ch.invokeMethod('openFullScreenIntentSettings');
          if (!mounted) return;
        }
      }
    }

    if (mounted) _showTimerSheet();
  }

  Future<void> _showBatteryGuideDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0E0E1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF00FF88).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.battery_saver_outlined, color: Color(0xFF00FF88), size: 18),
            ),
            const SizedBox(width: 10),
            const Text('Pil Ayarı', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Açılacak sistemin sorusuna:', style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF00FF88).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF00FF88).withValues(alpha: 0.3)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.check_circle_outline, color: Color(0xFF00FF88), size: 20),
                  SizedBox(width: 10),
                  Text('"İZİN VER" deyin', style: TextStyle(color: Color(0xFF00FF88), fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text('Bu sayede uygulama arka planda çalışabilir.', style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.4)),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF00FF88).withValues(alpha: 0.12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Tamam →', style: TextStyle(color: Color(0xFF00FF88), fontSize: 14, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermSheet(bool needBattery, bool needFsi) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D1A),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: _current.primaryColor.withValues(alpha: 0.4)),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 20, 24, MediaQuery.of(context).padding.bottom + 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _current.primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.shield_outlined,
                    color: _current.primaryColor, size: 24),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Uygulama İzinleri',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 2),
                  Text('Şarjda düzgün çalışmak için gerekli',
                      style:
                          TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (needBattery) ...[
            _permRow(
              icon: Icons.battery_saver_outlined,
              color: const Color(0xFF00FF88),
              title: 'Pil Optimizasyonu',
              desc: 'Uygulama kapalıyken arka planda çalışabilmek için',
            ),
            const SizedBox(height: 14),
          ],
          if (needFsi) ...[
            _permRow(
              icon: Icons.fullscreen_rounded,
              color: const Color(0xFF00AAFF),
              title: 'Tam Ekran Bildirimleri',
              desc: 'Ekran açıkken şarj takılınca animasyonun otomatik açılması için (Android 14)',
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Atla',
                      style: TextStyle(color: Colors.white38, fontSize: 13)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context, true),
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        _current.primaryColor,
                        _current.secondaryColor
                      ]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text('İzinleri Ver',
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _permRow({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(desc,
                  style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                      height: 1.35)),
            ],
          ),
        ),
      ],
    );
  }

  void _showTimerSheet() {
    final options = [
      const _Option('Süresiz', null, Icons.all_inclusive),
      const _Option('30 Dakika', Duration(minutes: 30), Icons.timer),
      const _Option('1 Saat', Duration(hours: 1), Icons.timer),
      const _Option('2 Saat', Duration(hours: 2), Icons.timer),
      const _Option('4 Saat', Duration(hours: 4), Icons.timer),
      const _Option('8 Saat', Duration(hours: 8), Icons.bedtime_outlined),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0D0D18),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: Color(0xFF1E1E30))),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            ShaderMask(
              shaderCallback: (b) => LinearGradient(
                colors: [_current.primaryColor, _current.secondaryColor],
              ).createShader(b),
              child: const Text('Ne Kadar Süre?',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 5),
            const Text('Ekran seçilen süre sonra otomatik kapanır',
              style: TextStyle(color: Colors.white38, fontSize: 12)),
            const SizedBox(height: 16),
            ...options.map((opt) => GestureDetector(
              onTap: () { Navigator.pop(sheetCtx); _saveAndApply(opt.duration); },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34, height: 34,
                      decoration: BoxDecoration(
                        color: _current.primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(opt.icon, color: _current.primaryColor, size: 17),
                    ),
                    const SizedBox(width: 14),
                    Text(opt.label,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 18),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  // "?"? Build "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          _buildBackground(),

          // Top gradient scrim
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              height: 320,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withValues(alpha: 0.72), Colors.transparent],
                ),
              ),
            ),
          ),

          // Top area: back + banner
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back row
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 14),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _current.primaryColor.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            _current.name,
                            style: TextStyle(
                              color: _current.primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Reopen button when banner is dismissed
                      if (_bannerDismissed)
                        GestureDetector(
                          onTap: _reopenBanner,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: _current.primaryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _current.primaryColor.withValues(alpha: 0.35)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.tune_rounded,
                                  size: 13, color: _current.primaryColor),
                                const SizedBox(width: 4),
                                Text('Özelleştir',
                                  style: TextStyle(
                                    color: _current.primaryColor, fontSize: 10,
                                    fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Customization banner (slides in, stays)
                SizeTransition(
                  sizeFactor: _bannerFade,
                  axisAlignment: -1,
                  child: SlideTransition(
                    position: _bannerSlide,
                    child: FadeTransition(
                      opacity: _bannerFade,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                        child: _buildBanner(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Center info
          Align(
            alignment: const Alignment(0, 0.12),
            child: _buildCenterInfo(),
          ),

          // Bottom theme selector + apply
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: _buildBottomPanel(bottomPad),
          ),
        ],
      ),
    );
  }

  // "?"? Banner "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Widget _buildBanner() => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0C0C18).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _current.primaryColor.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.tune_rounded, size: 15, color: _current.primaryColor),
                const SizedBox(width: 6),
                const Text('Özelleştir',
                  style: TextStyle(
                    color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                const Spacer(),
                GestureDetector(
                  onTap: _dismissBanner,
                  child: const Padding(
                    padding: EdgeInsets.all(3),
                    child: Icon(Icons.close_rounded, color: Colors.white38, size: 17),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // "?"? Renkler "?"?
            Text('Renkler',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 9, letterSpacing: 0.8, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            Row(
              children: [
                _ColorSwatch(
                  color: _current.primaryColor,
                  label: 'Ana',
                  onTap: () => _pickColor(isPrimary: true),
                ),
                const SizedBox(width: 8),
                _ColorSwatch(
                  color: _current.secondaryColor,
                  label: 'İkincil',
                  onTap: () => _pickColor(isPrimary: false),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // "?"? Ayarlar "?"?
            Text('Ayarlar',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 9, letterSpacing: 0.8, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                _ToggleChip(
                  icon: _soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  label: 'Ses',
                  active: _soundEnabled,
                  activeColor: _current.primaryColor,
                  onTap: _toggleSound,
                ),
                _ToggleChip(
                  icon: Icons.flash_auto_rounded,
                  label: 'Oto Başlat',
                  active: _autoLaunch,
                  activeColor: _current.primaryColor,
                  onTap: _toggleAutoLaunch,
                ),
                _ToggleChip(
                  icon: Icons.access_time_rounded,
                  label: 'Saat',
                  active: _showClock,
                  activeColor: _current.primaryColor,
                  onTap: _toggleClock,
                ),
                _ToggleChip(
                  icon: Icons.battery_charging_full_rounded,
                  label: 'Pil %',
                  active: _showBatteryPct,
                  activeColor: _current.primaryColor,
                  onTap: _toggleBatteryPct,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  // "?"? Center info "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Widget _buildCenterInfo() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Clock
      if (_showClock) ...[
        Text(
          _clockStr,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 42,
            fontWeight: FontWeight.w200,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 4),
      ],

      // Battery icon + percentage
      if (_showBatteryPct) ...[
        Icon(Icons.bolt, color: _current.primaryColor, size: 46),
        const SizedBox(height: 2),
        Text(
          '${widget.batteryLevel}%',
          style: const TextStyle(
            color: Colors.white, fontSize: 52, fontWeight: FontWeight.bold, height: 1),
        ),
        const SizedBox(height: 6),
        Text(
          widget.isCharging ? 'Şarj Oluyor' : 'Kullanımda',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
        ),
        const SizedBox(height: 10),
        // Estimated time pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: _current.primaryColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _current.primaryColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.access_time_rounded, size: 12, color: _current.primaryColor),
              const SizedBox(width: 5),
              Text(
                'Tam Şarja $_estimatedTime',
                style: TextStyle(
                  color: _current.primaryColor, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ] else ...[
        // Just the icon when battery% hidden
        Icon(Icons.bolt, color: _current.primaryColor, size: 56),
      ],
    ],
  );

  // "?"? Bottom panel "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Widget _buildBottomPanel(double bottomPad) => ClipRRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withValues(alpha: 0.9),
              Colors.black.withValues(alpha: 0.75),
              Colors.transparent,
            ],
            stops: const [0.0, 0.65, 1.0],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text('TEMA SEÇ',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.builder(
                controller: _scrollCtrl,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: builtinAnimations.length,
                itemBuilder: (_, i) {
                  final anim = builtinAnimations[i];
                  final isActive = anim.id == _current.id;
                  return GestureDetector(
                    onTap: () => setState(() => _current = anim),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 76,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isActive ? anim.primaryColor : Colors.white.withValues(alpha: 0.12),
                          width: isActive ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (anim.isGif && anim.gifAssetPath != null)
                              Image.asset(anim.gifAssetPath!, fit: BoxFit.cover)
                            else
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      anim.primaryColor.withValues(alpha: 0.55),
                                      anim.secondaryColor.withValues(alpha: 0.2),
                                      const Color(0xFF050510),
                                    ],
                                  ),
                                ),
                              ),
                            Positioned(
                              bottom: 0, left: 0, right: 0,
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [Colors.black.withValues(alpha: 0.82), Colors.transparent],
                                  ),
                                ),
                                child: Text(anim.name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white, fontSize: 8, fontWeight: FontWeight.w600),
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            ),
                            if (isActive)
                              Positioned(
                                top: 5, right: 5,
                                child: Container(
                                  width: 18, height: 18,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle, color: anim.primaryColor),
                                  child: const Icon(Icons.check, color: Colors.black, size: 11),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad + 12),
              child: GestureDetector(
                onTap: _onApplyTapped,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [_current.primaryColor, _current.secondaryColor]),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline_rounded, color: Colors.black, size: 20),
                      SizedBox(width: 8),
                      Text('Uygula',
                        style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildBackground() {
    if (_current.isGif && _current.gifAssetPath != null) {
      return Image.asset(_current.gifAssetPath!, fit: BoxFit.cover);
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _current.primaryColor.withValues(alpha: 0.45),
            _current.secondaryColor.withValues(alpha: 0.2),
            Colors.black,
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
    );
  }
}

// "?"? Color swatch button "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _ColorSwatch extends StatelessWidget {
  final Color color;
  final String label;
  final VoidCallback onTap;
  const _ColorSwatch({required this.color, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18, height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: Colors.white30, width: 1.5),
              ),
            ),
            const SizedBox(width: 6),
            Text(label,
              style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            const SizedBox(width: 4),
            const Icon(Icons.colorize_outlined, color: Colors.white38, size: 12),
          ],
        ),
      ),
    );
  }
}

// "?"? Toggle chip "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _ToggleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active ? activeColor.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? activeColor.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: active ? activeColor : Colors.white38),
            const SizedBox(width: 5),
            Text(label,
              style: TextStyle(
                color: active ? activeColor : Colors.white38,
                fontSize: 10,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              )),
          ],
        ),
      ),
    );
  }
}

class _Option {
  final String label;
  final Duration? duration;
  final IconData icon;
  const _Option(this.label, this.duration, this.icon);
}
