import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:home_widget/home_widget.dart';
import '../models/animation_model.dart';
import 'charging_screen.dart';
import 'custom_charging_screen.dart';
import 'preview_apply_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final Battery _battery = Battery();
  int _batteryLevel = 0;
  BatteryState _batteryState = BatteryState.unknown;
  String _selectedId = '37';
  AnimationCategory _selectedCategory = AnimationCategory.capybara;

  Map<String, int> _primaryOverrides = {};
  Map<String, int> _secondaryOverrides = {};

  bool _autoLaunchEnabled = true;
  bool _chargingScreenOpen = false;
  bool _overlayGranted = true;
  BatteryState _stateBeforePause = BatteryState.unknown;

  late Timer _refreshTimer;
  late StreamSubscription<BatteryState> _batterySub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSavedTheme();
    _loadBattery();
    _loadColorOverrides();
    _checkPendingAutoLaunch();
    _checkOverlay();
    _batterySub = _battery.onBatteryStateChanged.listen((s) {
      if (!mounted) return;
      final wasCharging = _batteryState == BatteryState.charging;
      setState(() => _batteryState = s);
      if (s == BatteryState.charging &&
          !wasCharging &&
          _autoLaunchEnabled &&
          !_chargingScreenOpen) {
        _autoLaunchChargingScreen();
      }
    });
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) => _loadBattery());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer.cancel();
    _batterySub.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.paused) {
      _stateBeforePause = _batteryState;
    } else if (lifecycle == AppLifecycleState.resumed) {
      _checkChargingOnResume();
      _checkOverlay();
    }
  }

  Future<void> _checkOverlay() async {
    try {
      final granted = await const MethodChannel('com.powerglow.power_glow/channel')
          .invokeMethod<bool>('canDrawOverlays') ?? false;
      if (mounted) setState(() => _overlayGranted = granted);
    } catch (_) {}
  }

  Future<void> _checkChargingOnResume() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      if (!mounted) return;
      setState(() {
        _batteryLevel = level;
        _batteryState = state;
      });
      if (state == BatteryState.charging &&
          _stateBeforePause != BatteryState.charging &&
          _autoLaunchEnabled &&
          !_chargingScreenOpen) {
        _autoLaunchChargingScreen();
      }
    } catch (_) {}
  }

  void _autoLaunchChargingScreen({bool screenWasOn = false}) async {
    if (!mounted || _chargingScreenOpen) return;
    _chargingScreenOpen = true;
    final prefs = await SharedPreferences.getInstance();
    final useCustom = prefs.getBool('custom_active') ?? false;
    final customPath = prefs.getString('custom_image_path');
    final hasCustom = useCustom && customPath != null;
    if (!mounted) { _chargingScreenOpen = false; return; }
    final future = Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => hasCustom
            ? CustomChargingScreen(isApplied: true, batteryLevel: _batteryLevel)
            : ChargingScreen(animation: _selected, batteryLevel: _batteryLevel, isApplied: true),
      ),
    );
    if (screenWasOn) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _chargingScreenOpen) Navigator.of(context).maybePop();
      });
    }
    future.then((_) { if (mounted) setState(() => _chargingScreenOpen = false); });
  }

  AnimationModel _applyOverrides(AnimationModel anim) {
    final p = _primaryOverrides[anim.id];
    final s = _secondaryOverrides[anim.id];
    if (p == null && s == null) return anim;
    return anim.copyWith(
      primaryColor: p != null ? Color(p) : null,
      secondaryColor: s != null ? Color(s) : null,
    );
  }

  Future<void> _loadColorOverrides() async {
    final prefs = await SharedPreferences.getInstance();
    final pMap = <String, int>{};
    final sMap = <String, int>{};
    for (final a in builtinAnimations) {
      final pv = prefs.getInt('color_p_${a.id}');
      final sv = prefs.getInt('color_s_${a.id}');
      if (pv != null) pMap[a.id] = pv;
      if (sv != null) sMap[a.id] = sv;
    }
    final autoLaunch = prefs.getBool('autoLaunch') ?? true;
    if (mounted)
      setState(() {
        _primaryOverrides = pMap;
        _secondaryOverrides = sMap;
        _autoLaunchEnabled = autoLaunch;
      });
  }

  Future<void> _saveColorOverride(String id, {int? primary, int? secondary}) async {
    final prefs = await SharedPreferences.getInstance();
    if (primary != null) {
      await prefs.setInt('color_p_$id', primary);
      setState(() => _primaryOverrides[id] = primary);
    }
    if (secondary != null) {
      await prefs.setInt('color_s_$id', secondary);
      setState(() => _secondaryOverrides[id] = secondary);
    }
  }

  Future<void> _resetColorOverride(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('color_p_$id');
    await prefs.remove('color_s_$id');
    setState(() {
      _primaryOverrides.remove(id);
      _secondaryOverrides.remove(id);
    });
  }

  void _showColorPicker(AnimationModel anim) {
    final current = _applyOverrides(anim);
    Color pickedPrimary = current.primaryColor;
    Color pickedSecondary = current.secondaryColor;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0E0E1A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: Color(0xFF1E1E30))),
          ),
          padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 20),
              Text('${anim.name} Renkleri',
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 18),
              _ColorPickerRow(
                label: 'Ana Renk',
                color: pickedPrimary,
                onPick: () async {
                  Color tmp = pickedPrimary;
                  await showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: const Color(0xFF0E0E1A),
                      title: const Text('Ana Renk Seç', style: TextStyle(color: Colors.white)),
                      content: SingleChildScrollView(
                        child: ColorPicker(
                          pickerColor: tmp,
                          onColorChanged: (c) => tmp = c,
                          enableAlpha: false,
                          hexInputBar: true,
                          pickerAreaHeightPercent: 0.6,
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
                  setLocal(() => pickedPrimary = tmp);
                },
              ),
              const SizedBox(height: 12),
              _ColorPickerRow(
                label: 'İkincil Renk',
                color: pickedSecondary,
                onPick: () async {
                  Color tmp = pickedSecondary;
                  await showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: const Color(0xFF0E0E1A),
                      title: const Text('İkincil Renk Seç', style: TextStyle(color: Colors.white)),
                      content: SingleChildScrollView(
                        child: ColorPicker(
                          pickerColor: tmp,
                          onColorChanged: (c) => tmp = c,
                          enableAlpha: false,
                          hexInputBar: true,
                          pickerAreaHeightPercent: 0.6,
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
                  setLocal(() => pickedSecondary = tmp);
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () { _resetColorOverride(anim.id); Navigator.pop(ctx); },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white38,
                        side: const BorderSide(color: Colors.white12),
                      ),
                      child: const Text('Sıfırla'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        _saveColorOverride(anim.id,
                          primary: pickedPrimary.toARGB32(), secondary: pickedSecondary.toARGB32());
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pickedPrimary, foregroundColor: Colors.black),
                      child: const Text('Uygula', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString('selected_theme_id') ?? '37';
    final savedCat = prefs.getString('selected_category') ?? 'capybara';
    final cat = AnimationCategory.values.firstWhere(
      (c) => c.name == savedCat,
      orElse: () => AnimationCategory.capybara,
    );
    if (mounted) setState(() { _selectedId = savedId; _selectedCategory = cat; });
  }

  Future<void> _saveTheme(String id, AnimationCategory cat) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_theme_id', id);
    await prefs.setString('selected_category', cat.name);
    await prefs.setBool('custom_active', false);
    final anim = builtinAnimations.firstWhere((a) => a.id == id, orElse: () => builtinAnimations.first);
    await HomeWidget.saveWidgetData<String>('theme_name', anim.name);
    await HomeWidget.updateWidget(androidName: 'PowerGlowWidgetProvider');
  }

  Future<void> _loadBattery() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      if (!mounted) return;
      final wasCharging = _batteryState == BatteryState.charging;
      setState(() { _batteryLevel = level; _batteryState = state; });
      if (state == BatteryState.charging &&
          !wasCharging &&
          _batteryState != BatteryState.unknown &&
          _autoLaunchEnabled &&
          !_chargingScreenOpen) {
        _autoLaunchChargingScreen();
      }
    } catch (_) {}
  }

  Future<void> _checkPendingAutoLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getBool('pendingChargingAutoLaunch') ?? false;
    if (!pending) return;
    await prefs.remove('pendingChargingAutoLaunch');
    final screenWasOn = prefs.getBool('chargingScreenWasOn') ?? false;
    await prefs.remove('chargingScreenWasOn');
    final autoLaunch = prefs.getBool('autoLaunch') ?? true;
    if (!autoLaunch) return;
    var level = _batteryLevel;
    var state = _batteryState;
    try {
      level = await _battery.batteryLevel;
      state = await _battery.batteryState;
    } catch (_) {}
    if (!mounted) return;
    setState(() { _autoLaunchEnabled = autoLaunch; _batteryLevel = level; _batteryState = state; });
    if (state != BatteryState.charging) return;
    await Future.delayed(const Duration(milliseconds: 150));
    if (mounted && !_chargingScreenOpen) _autoLaunchChargingScreen(screenWasOn: screenWasOn);
  }

  List<AnimationModel> get _categoryAnimations =>
      builtinAnimations.where((a) => a.category == _selectedCategory).toList();

  AnimationModel get _selected {
    final base = builtinAnimations.firstWhere(
      (a) => a.id == _selectedId, orElse: () => builtinAnimations.first);
    return _applyOverrides(base);
  }

  bool get _isCharging =>
      _batteryState == BatteryState.charging || _batteryState == BatteryState.full;

  String get _estimatedChargeTime {
    final remaining = 100 - _batteryLevel;
    if (remaining <= 0) return 'Tam dolu';
    if (remaining < 60) return '~$remaining dk';
    final h = remaining ~/ 60;
    final m = remaining % 60;
    return m == 0 ? '~${h}sa' : '~${h}sa ${m}dk';
  }

  String get _statusLabel {
    switch (_batteryState) {
      case BatteryState.charging: return 'Şarj Oluyor';
      case BatteryState.full:     return 'Tam Dolu';
      case BatteryState.discharging: return 'Kullanımda';
      default: return 'Bilinmiyor';
    }
  }

  void _selectTheme(String id) {
    final anim = builtinAnimations.firstWhere(
      (a) => a.id == id, orElse: () => builtinAnimations.first);
    setState(() => _selectedId = anim.id);
    _saveTheme(anim.id, anim.category);
  }

  void _switchCategory(AnimationCategory cat) {
    setState(() => _selectedCategory = cat);
    // Only change selected theme if current theme is not in this category
    final currentInCat = builtinAnimations.any(
      (a) => a.id == _selectedId && a.category == cat);
    if (!currentInCat) {
      final first = builtinAnimations.firstWhere((a) => a.category == cat);
      setState(() => _selectedId = first.id);
      _saveTheme(first.id, cat);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (!_overlayGranted) _buildOverlayBanner(),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategorySidebar(),
                  Expanded(child: _buildThemeGrid()),
                ],
              ),
            ),
            _buildApplyBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlayBanner() {
    return GestureDetector(
      onTap: () => _showOverlaySetupSheet(),
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFF6600).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFF6600).withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF6600), size: 20),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Şarj takılınca direk açılmıyor — 1 izin eksik',
                style: TextStyle(color: Color(0xFFFF9944), fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6600),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Düzelt', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showOverlaySetupSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0E0E1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Icon(Icons.bolt, color: Color(0xFFFF6600), size: 48),
            const SizedBox(height: 12),
            const Text('Şarj Takılınca Direk Aç',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Bu izni bir kez verince şarj takınca popup çıkmadan direk animasyon açılır.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 13, height: 1.5)),
            const SizedBox(height: 24),
            _setupStep('1', 'Telefon Ayarları → Uygulamalar → PowerGlow'),
            _setupStep('2', 'Sağ üst ⋮ menüsüne bas'),
            _setupStep('3', '"Kısıtlı ayarlara izin ver" → onayla'),
            _setupStep('4', 'Geri dön → aşağıdaki butona bas → izni aç'),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    await const MethodChannel('com.powerglow.power_glow/channel')
                        .invokeMethod('openOverlaySettings');
                  } catch (_) {}
                },
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('İzin Sayfasını Aç', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6600),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _setupStep(String n, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24, height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFFF6600).withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Center(child: Text(n, style: const TextStyle(color: Color(0xFFFF6600), fontSize: 12, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4))),
      ],
    ),
  );

  Widget _buildHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
    child: Row(
      children: [
        // Arc battery indicator
        SizedBox(
          width: 52,
          height: 52,
          child: CustomPaint(
            painter: _ArcPainter(
              progress: _batteryLevel / 100.0,
              primaryColor: _selected.primaryColor,
              secondaryColor: _selected.secondaryColor,
            ),
            child: Center(
              child: Text(
                '$_batteryLevel%',
                style: TextStyle(
                  color: _selected.primaryColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (b) => LinearGradient(
                  colors: [_selected.primaryColor, _selected.secondaryColor],
                ).createShader(b),
                child: const Text(
                  'PowerGlow',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(
                    _isCharging ? Icons.bolt : Icons.battery_std_outlined,
                    size: 10,
                    color: _isCharging ? _selected.primaryColor : Colors.white38,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _statusLabel,
                    style: TextStyle(
                      color: _isCharging ? _selected.primaryColor : Colors.white38,
                      fontSize: 10,
                    ),
                  ),
                  if (_isCharging && _batteryLevel < 100) ...[
                    const SizedBox(width: 6),
                    Text('·', style: TextStyle(color: Colors.white24, fontSize: 10)),
                    const SizedBox(width: 6),
                    Icon(Icons.access_time_rounded, size: 9, color: Colors.white38),
                    const SizedBox(width: 2),
                    Text(
                      _estimatedChargeTime,
                      style: const TextStyle(color: Colors.white38, fontSize: 9),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        // Active theme name chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _selected.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _selected.primaryColor.withValues(alpha: 0.25)),
          ),
          child: Text(
            _selected.name,
            style: TextStyle(
              color: _selected.primaryColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: _loadBattery,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Colors.white10),
            ),
            child: const Icon(Icons.refresh_rounded, color: Colors.white38, size: 16),
          ),
        ),
      ],
    ),
  );

  // "?"? Category sidebar "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Widget _buildCategorySidebar() => Container(
    width: 72,
    decoration: const BoxDecoration(
      border: Border(right: BorderSide(color: Color(0xFF16161F), width: 1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: Text(
            'KATEGORİ',
            style: TextStyle(
              color: Colors.white24,
              fontSize: 7,
              letterSpacing: 0.8,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: animationCategories.length,
            itemBuilder: (context, i) {
              final info = animationCategories[i];
              final isSelected = _selectedCategory == info.category;
              return GestureDetector(
                onTap: () => _switchCategory(info.category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _selected.primaryColor.withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected
                        ? Border.all(color: _selected.primaryColor.withValues(alpha: 0.4))
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(info.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(height: 4),
                      Text(
                        info.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? _selected.primaryColor : Colors.white30,
                          fontSize: 8,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );

  // "?"? Theme grid with inline preview "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Widget _buildThemeGrid() {
    final anims = _categoryAnimations;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.72,
      ),
      itemCount: anims.length,
      itemBuilder: (context, index) {
        final anim = _applyOverrides(anims[index]);
        return _ThemeCard(
          animation: anim,
          isSelected: anim.id == _selectedId,
          onTap: () => _selectTheme(anim.id),
          onLongPress: () => _showColorPicker(anim),
        );
      },
    );
  }

  // "?"? Bottom apply bar "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

  Widget _buildApplyBar() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
    child: GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PreviewApplyScreen(
            initialAnimation: _selected,
            batteryLevel: _batteryLevel,
            isCharging: _isCharging,
          ),
        ),
      ).then((_) { if (mounted) _loadSavedTheme(); }),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [_selected.primaryColor, _selected.secondaryColor],
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wallpaper_rounded, color: Colors.black, size: 20),
            SizedBox(width: 8),
            Text(
              'Uygula',
              style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ),
  );
}

// "?"?"? Theme Card with inline preview "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _ThemeCard extends StatelessWidget {
  final AnimationModel animation;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _ThemeCard({
    required this.animation,
    required this.isSelected,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? animation.primaryColor.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.07),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background: GIF or gradient
              if (animation.isGif && animation.gifAssetPath != null)
                Image.asset(
                  animation.gifAssetPath!,
                  fit: BoxFit.cover,
                )
              else
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        animation.primaryColor.withValues(alpha: 0.35),
                        animation.secondaryColor.withValues(alpha: 0.15),
                        const Color(0xFF080812),
                      ],
                    ),
                  ),
                ),

              // Bottom info overlay
              Positioned(
                left: 0, right: 0, bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.75),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        animation.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isSelected)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: animation.primaryColor.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Aktif',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Selected check icon top-right
              if (isSelected)
                Positioned(
                  top: 7, right: 7,
                  child: Container(
                    width: 22, height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: animation.primaryColor,
                    ),
                    child: const Icon(Icons.check, color: Colors.black, size: 14),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// "?"?"? Color Picker Row "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _ColorPickerRow extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPick;
  const _ColorPickerRow({required this.label, required this.color, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPick,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8)],
              ),
            ),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
            const Spacer(),
            const Icon(Icons.colorize_outlined, color: Colors.white38, size: 18),
          ],
        ),
      ),
    );
  }
}

// "?"?"? Arc Painter "?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?"?

class _ArcPainter extends CustomPainter {
  final double progress;
  final Color primaryColor, secondaryColor;

  const _ArcPainter({
    required this.progress,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 5;
    const startAngle = -math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;
    final filled = sweepAngle * progress.clamp(0.0, 1.0);
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(rect, startAngle, sweepAngle, false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    if (progress > 0) {
      canvas.drawArc(rect, startAngle, filled, false,
        Paint()
          ..shader = SweepGradient(
            startAngle: startAngle,
            endAngle: startAngle + sweepAngle,
            colors: [primaryColor, secondaryColor],
          ).createShader(rect)
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.primaryColor != primaryColor;
}
