import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with WidgetsBindingObserver {
  bool _notifGranted = false;
  bool _batteryGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAll();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkAll();
  }

  Future<void> _checkAll() async {
    final n = await Permission.notification.status;
    final b = await Permission.ignoreBatteryOptimizations.status;
    if (mounted) {
      setState(() {
        _notifGranted = n.isGranted;
        _batteryGranted = b.isGranted;
      });
    }
  }

  Future<void> _requestNotif() async {
    final status = await Permission.notification.request();
    if (mounted) setState(() => _notifGranted = status.isGranted);
  }

  Future<void> _requestBattery() async {
    final status = await Permission.ignoreBatteryOptimizations.request();
    if (mounted) setState(() => _batteryGranted = status.isGranted);
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AppShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allGranted = _notifGranted && _batteryGranted;

    return Scaffold(
      backgroundColor: const Color(0xFF06060F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              _buildHeader(),
              const SizedBox(height: 40),
              _buildCard(
                icon: '🔔',
                color: const Color(0xFF00F5FF),
                title: 'Bildirimler',
                subtitle: 'Şarj bağlandığında bildirim göndermek için gerekli',
                granted: _notifGranted,
                onTap: _requestNotif,
              ),
              const SizedBox(height: 12),
              _buildCard(
                icon: '🔋',
                color: const Color(0xFF00FF88),
                title: 'Pil Optimizasyonu',
                subtitle:
                    'Arka planda düzgün çalışması için pil kısıtlamalarından muaf tut',
                granted: _batteryGranted,
                onTap: _requestBattery,
              ),
              const Spacer(),
              _buildFooter(allGranted),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [Color(0xFF00F5FF), Color(0xFF7C4DFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Text('⚡', style: TextStyle(fontSize: 32)),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'PowerGlow\'a\nHoş Geldin!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Şarj animasyonunun her koşulda çalışması\niçin aşağıdaki izinleri ver.',
          style: TextStyle(color: Colors.white38, fontSize: 14, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildCard({
    required String icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool granted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: granted ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: granted
              ? color.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: granted
                ? color.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.08),
            width: granted ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: granted ? 0.18 : 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: granted ? color : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            granted
                ? Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                    ),
                    child: const Icon(Icons.check, color: Colors.black, size: 16),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      'Ver',
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(bool allGranted) {
    return Column(
      children: [
        if (!allGranted)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              'İzinleri atlamak bazı özelliklerin çalışmamasına neden olabilir.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white24,
                fontSize: 11,
              ),
            ),
          ),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _finish,
            style: ElevatedButton.styleFrom(
              backgroundColor: allGranted
                  ? const Color(0xFF00F5FF)
                  : Colors.white.withValues(alpha: 0.1),
              foregroundColor: allGranted ? Colors.black : Colors.white54,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              allGranted ? '⚡ Başla' : 'Atla ve Başla',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
