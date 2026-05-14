import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  bool _vibrate = true;
  bool _keepScreenOn = true;
  bool _chargeSound = true;
  bool _autoLaunch = true;

  bool _notifGranted = false;
  bool _batteryOptGranted = false;
  bool _fsiGranted = false;
  bool _overlayGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final notif = await Permission.notification.status;
    final battery = await Permission.ignoreBatteryOptimizations.status;
    bool fsi = true;
    bool overlay = false;
    const ch = MethodChannel('com.powerglow.power_glow/channel');
    try {
      fsi = await ch.invokeMethod<bool>('canUseFullScreenIntent') ?? true;
    } catch (_) {}
    try {
      overlay = await ch.invokeMethod<bool>('canDrawOverlays') ?? false;
    } catch (_) {}
    if (mounted) {
      setState(() {
        _notifGranted = notif.isGranted;
        _batteryOptGranted = battery.isGranted;
        _fsiGranted = fsi;
        _overlayGranted = overlay;
      });
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _vibrate = prefs.getBool('vibrate') ?? true;
      _keepScreenOn = prefs.getBool('keepScreenOn') ?? true;
      _chargeSound = prefs.getBool('chargeSoundEnabled') ?? true;
      _autoLaunch = prefs.getBool('autoLaunch') ?? true;
    });
    _applyKeepScreenOn(_keepScreenOn);
    _checkPermissions();
  }

  Future<void> _setVibrate(bool v) async {
    setState(() => _vibrate = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibrate', v);
    if (v) {
      final hasVib = await Vibration.hasVibrator();
      if (hasVib) Vibration.vibrate(duration: 60);
    }
  }

  Future<void> _setKeepScreenOn(bool v) async {
    setState(() => _keepScreenOn = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('keepScreenOn', v);
    _applyKeepScreenOn(v);
  }

  void _applyKeepScreenOn(bool v) => WakelockPlus.toggle(enable: v);

  Future<void> _setChargeSound(bool v) async {
    setState(() => _chargeSound = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('chargeSoundEnabled', v);
    if (v) FlutterRingtonePlayer().playNotification();
  }

  Future<void> _setAutoLaunch(bool v) async {
    setState(() => _autoLaunch = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoLaunch', v);
  }

  void _rateApp() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Uygulama yakında Play Store\'da yayınlanacak! 🎉'),
        backgroundColor: Color(0xFF1A1A2E),
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0E0E1A),
        title: const Text('Gizlilik Politikası',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: const SingleChildScrollView(
          child: Text(
            'PowerGlow uygulaması kişisel verilerinizi toplamaz veya üçüncü taraflarla paylaşmaz.\n\n'
            'Uygulama yalnızca cihazınızda yerel olarak şu verileri saklar:\n'
            '• Seçili tema tercihleri\n'
            '• Şarj istatistikleri\n'
            '• Uygulama ayarları\n\n'
            'Bu veriler cihazınızın dışına çıkmaz.',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anladım', style: TextStyle(color: Color(0xFF00F5FF))),
          ),
        ],
      ),
    );
  }

  Future<void> _contactUs() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'destek@powerglow.app',
      query: 'subject=PowerGlow Geri Bildirim',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('E-posta uygulaması bulunamadı'),
            backgroundColor: Color(0xFF1A1A2E),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06060F),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  _sectionLabel('Görünüm 🎨'),
                  _toggleTile(
                    icon: Icons.screen_lock_portrait_outlined,
                    title: 'Ekranı Açık Tut',
                    subtitle: 'Şarj sırasında ekranın kararmasını önler',
                    value: _keepScreenOn,
                    color: const Color(0xFF00FF88),
                    onChanged: _setKeepScreenOn,
                  ),
                  const SizedBox(height: 8),
                  _sectionLabel('Davranış ⚙️'),
                  _toggleTile(
                    icon: Icons.vibration,
                    title: 'Takılınca Titreşim',
                    subtitle: 'Şarj kablosu takıldığında dokunsal geri bildirim',
                    value: _vibrate,
                    color: const Color(0xFF00F5FF),
                    onChanged: _setVibrate,
                  ),
                  const SizedBox(height: 10),
                  _toggleTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Şarj Sesi',
                    subtitle: 'Şarj kablosu takıldığında bildirim sesi çalar',
                    value: _chargeSound,
                    color: const Color(0xFFFFD700),
                    onChanged: _setChargeSound,
                  ),
                  const SizedBox(height: 10),
                  _toggleTile(
                    icon: Icons.bolt_outlined,
                    title: 'Takılınca Otomatik Aç',
                    subtitle: 'Şarj başladığında animasyon ekranı otomatik açılır',
                    value: _autoLaunch,
                    color: const Color(0xFF00F5FF),
                    onChanged: _setAutoLaunch,
                  ),
                  const SizedBox(height: 8),
                  _sectionLabel('İzinler 🔐'),
                  _permissionTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Bildirimler',
                    subtitle: 'Kilit ekranında şarj animasyonunu göstermek için',
                    color: const Color(0xFFFF6B35),
                    granted: _notifGranted,
                    onTap: () async {
                      if (_notifGranted) {
                        openAppSettings();
                      } else {
                        final result = await Permission.notification.request();
                        if (mounted) setState(() => _notifGranted = result.isGranted);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  _permissionTile(
                    icon: Icons.battery_saver_outlined,
                    title: 'Pil Optimizasyonu',
                    subtitle: 'Uygulama kapalıyken arka planda çalışabilmek için',
                    color: const Color(0xFF00FF88),
                    granted: _batteryOptGranted,
                    onTap: () async {
                      await Permission.ignoreBatteryOptimizations.request();
                      final s = await Permission.ignoreBatteryOptimizations.status;
                      if (mounted) setState(() => _batteryOptGranted = s.isGranted);
                    },
                  ),
                  const SizedBox(height: 10),
                  _permissionTile(
                    icon: Icons.fullscreen_rounded,
                    title: 'Tam Ekran Bildirimleri',
                    subtitle: 'Ekran açıkken şarj takılınca animasyon açılır (Android 14)',
                    color: const Color(0xFF00AAFF),
                    granted: _fsiGranted,
                    onTap: () async {
                      try {
                        await const MethodChannel('com.powerglow.power_glow/channel')
                            .invokeMethod('openFullScreenIntentSettings');
                      } catch (_) {}
                    },
                  ),
                  const SizedBox(height: 10),
                  _overlayPermissionTile(),
                  const SizedBox(height: 8),
                  _sectionLabel('Hakkında ℹ️'),
                  _infoTile(
                    Icons.info_outline,
                    'Versiyon',
                    '1.0.0 · PowerGlow',
                    const Color(0xFF00CCFF),
                    null,
                  ),
                  _infoTile(
                    Icons.star_outline_rounded,
                    'Uygulamayı Oyla',
                    'Beğendin mi? ⭐ bırak!',
                    const Color(0xFFFFD700),
                    _rateApp,
                  ),
                  _infoTile(
                    Icons.shield_outlined,
                    'Gizlilik Politikası',
                    'Gizlilik politikamızı görüntüle',
                    const Color(0xFF0066FF),
                    _showPrivacyPolicy,
                  ),
                  _infoTile(
                    Icons.mail_outline_rounded,
                    'Bize Ulaş',
                    'Geri bildirim? Seni duymak isteriz 💌',
                    const Color(0xFFFF00AA),
                    _contactUs,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Text(
                'Ayarlar',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 8),
              Text('⚙️', style: TextStyle(fontSize: 24)),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Deneyimini özelleştir',
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 0, 10),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _toggleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: value
              ? color.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: value ? 0.18 : 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: value ? color : Colors.white38,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: color,
              trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              trackColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.selected)
                    ? color.withValues(alpha: 0.3)
                    : Colors.white12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permissionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool granted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: granted
                ? color.withValues(alpha: 0.2)
                : Colors.red.withValues(alpha: 0.3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: granted
                      ? color.withValues(alpha: 0.18)
                      : Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon,
                    color: granted ? color : Colors.red.shade300, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: granted
                      ? color.withValues(alpha: 0.15)
                      : Colors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  granted ? 'Verildi' : 'Ver',
                  style: TextStyle(
                    color: granted ? color : Colors.red.shade300,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _overlayPermissionTile() {
    return GestureDetector(
      onTap: () => _showOverlayGuide(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _overlayGranted
                ? const Color(0xFFFF6600).withValues(alpha: 0.2)
                : Colors.red.withValues(alpha: 0.3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _overlayGranted
                      ? const Color(0xFFFF6600).withValues(alpha: 0.18)
                      : Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.layers_outlined,
                    color: _overlayGranted ? const Color(0xFFFF6600) : Colors.red.shade300,
                    size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Direk Ekrana Geç',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      _overlayGranted
                          ? 'Şarj takılınca popup olmadan direk açılır'
                          : 'Bu izin olmadan popup bildirimi çıkar — nasıl açılır?',
                      style: const TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _overlayGranted
                      ? const Color(0xFFFF6600).withValues(alpha: 0.15)
                      : Colors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _overlayGranted ? 'Açık' : 'Kapat',
                  style: TextStyle(
                    color: _overlayGranted ? const Color(0xFFFF6600) : Colors.red.shade300,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOverlayGuide() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0E0E1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6600).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.layers_outlined, color: Color(0xFFFF6600), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Popup\'u Kapat — Direk Aç',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('Ekran Üstü İzni kurulumu',
                          style: TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_overlayGranted) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF00FF88).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF00FF88).withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: Color(0xFF00FF88), size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'İzin verildi! Şarj takılınca animasyon direk açılacak — popup yok.',
                        style: TextStyle(color: Color(0xFF00FF88), fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: const Text(
                  'Android kısıtlı ayar olarak işaretledi — ama manuel açmak mümkün. Adımları izle:',
                  style: TextStyle(color: Colors.orange, fontSize: 12, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              _guideStep('1', 'Telefon Ayarları\'nı aç → Uygulamalar\'a git'),
              _guideStep('2', 'PowerGlow\'u bul ve üstüne bas'),
              _guideStep('3', 'Sağ üst köşedeki   ⋮   menüsüne bas'),
              _guideStep('4', '"Kısıtlı ayarlara izin ver" seçeneğine bas ve onayla'),
              _guideStep('5', 'Geri gel → aşağıdaki "İzni Aç" butonuna bas'),
              const SizedBox(height: 16),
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
                  label: const Text('İzni Aç'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6600),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _guideStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24, height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6600).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(number,
                  style: const TextStyle(color: Color(0xFFFF6600), fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white24,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
