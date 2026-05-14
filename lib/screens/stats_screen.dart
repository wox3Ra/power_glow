import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChargeSession {
  final DateTime startTime;
  final int startLevel;
  final DateTime endTime;
  final int endLevel;

  const ChargeSession({
    required this.startTime,
    required this.startLevel,
    required this.endTime,
    required this.endLevel,
  });

  int get durationMinutes => endTime.difference(startTime).inMinutes;
  int get levelGained => (endLevel - startLevel).clamp(0, 100);

  Map<String, dynamic> toJson() => {
    'startTime': startTime.toIso8601String(),
    'startLevel': startLevel,
    'endTime': endTime.toIso8601String(),
    'endLevel': endLevel,
  };

  factory ChargeSession.fromJson(Map<String, dynamic> j) => ChargeSession(
    startTime: DateTime.parse(j['startTime'] as String),
    startLevel: j['startLevel'] as int,
    endTime: DateTime.parse(j['endTime'] as String),
    endLevel: j['endLevel'] as int,
  );
}

const _kSessionsKey = 'charge_sessions';

Future<List<ChargeSession>> loadSessions() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getStringList(_kSessionsKey) ?? [];
  return raw
      .map((s) => ChargeSession.fromJson(jsonDecode(s) as Map<String, dynamic>))
      .toList();
}

Future<void> saveSession(ChargeSession session) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getStringList(_kSessionsKey) ?? [];
  raw.add(jsonEncode(session.toJson()));
  if (raw.length > 90) raw.removeRange(0, raw.length - 90);
  await prefs.setStringList(_kSessionsKey, raw);
}

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  List<ChargeSession> _sessions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sessions = await loadSessions();
    if (mounted)
      setState(() {
        _sessions = sessions;
        _loading = false;
      });
  }

  List<_DayStat> get _last7Days {
    final today = DateTime.now();
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      final mins = _sessions
          .where(
            (s) =>
                s.startTime.year == day.year &&
                s.startTime.month == day.month &&
                s.startTime.day == day.day,
          )
          .fold<int>(0, (sum, s) => sum + s.durationMinutes);
      return _DayStat(day: day, minutes: mins);
    });
  }

  int get _totalSessions => _sessions.length;
  int get _avgGain => _sessions.isEmpty
      ? 0
      : _sessions.fold(0, (s, e) => s + e.levelGained) ~/ _sessions.length;
  int get _todaySessions => _sessions.where((s) {
    final now = DateTime.now();
    return s.startTime.year == now.year &&
        s.startTime.month == now.month &&
        s.startTime.day == now.day;
  }).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06060F),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00F5FF)),
              )
            : RefreshIndicator(
                onRefresh: _load,
                color: const Color(0xFF00F5FF),
                backgroundColor: const Color(0xFF0E0E1A),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 16),
                    _buildStatCards(),
                    const SizedBox(height: 20),
                    _buildChart(),
                    const SizedBox(height: 20),
                    _buildRecentList(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Text(
              'Şarj Geçmişi',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
            Text('📊', style: TextStyle(fontSize: 24)),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Son 7 günün şarj istatistikleri',
          style: TextStyle(color: Colors.white38, fontSize: 13),
        ),
      ],
    ),
  );

  Widget _buildStatCards() => Row(
    children: [
      Expanded(
        child: _StatCard(
          'Bugün',
          '$_todaySessions kez',
          Icons.today_outlined,
          const Color(0xFF00F5FF),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _StatCard(
          'Toplam',
          '$_totalSessions şarj',
          Icons.history,
          const Color(0xFF00FF88),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _StatCard(
          'Ort. Kazanım',
          '%$_avgGain',
          Icons.trending_up,
          const Color(0xFFFFD700),
        ),
      ),
    ],
  );

  Widget _buildChart() {
    final days = _last7Days;
    final maxY = days
        .map((d) => d.minutes)
        .fold(0, (a, b) => a > b ? a : b)
        .toDouble();
    final safeMax = maxY < 10 ? 60.0 : maxY * 1.2;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Haftalık Şarj Süresi',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Dakika cinsinden',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: _sessions.isEmpty
                ? _emptyChart()
                : BarChart(
                    BarChartData(
                      maxY: safeMax,
                      minY: 0,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (_) =>
                            FlLine(color: Colors.white10, strokeWidth: 1),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (v, _) {
                              final d = days[v.toInt()];
                              const labels = [
                                'Pzt',
                                'Sal',
                                'Çar',
                                'Per',
                                'Cum',
                                'Cmt',
                                'Paz',
                              ];
                              return Text(
                                labels[d.day.weekday - 1],
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 10,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(7, (i) {
                        final mins = days[i].minutes.toDouble();
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: mins,
                              width: 18,
                              borderRadius: BorderRadius.circular(6),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: mins > 0
                                    ? [
                                        const Color(
                                          0xFF00F5FF,
                                        ).withValues(alpha: 0.6),
                                        const Color(0xFF00FF88),
                                      ]
                                    : [Colors.white10, Colors.white10],
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _emptyChart() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.bar_chart_outlined, color: Colors.white12, size: 48),
        const SizedBox(height: 8),
        const Text(
          'Henüz şarj verisi yok',
          style: TextStyle(color: Colors.white24, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _buildRecentList() {
    if (_sessions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: const Center(
          child: Text(
            'Şarj geçmişi burada görünecek',
            style: TextStyle(color: Colors.white24, fontSize: 13),
          ),
        ),
      );
    }

    final recent = _sessions.reversed.take(10).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Son Şarjlar',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        ...recent.map((s) => _SessionTile(session: s)),
      ],
    );
  }
}

class _DayStat {
  final DateTime day;
  final int minutes;
  const _DayStat({required this.day, required this.minutes});
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white38, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  final ChargeSession session;
  const _SessionTile({required this.session});

  @override
  Widget build(BuildContext context) {
    final h = session.startTime.hour.toString().padLeft(2, '0');
    final m = session.startTime.minute.toString().padLeft(2, '0');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF00F5FF).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.bolt, color: Color(0xFF00F5FF), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$h:$m · ${session.durationMinutes} dakika',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '%${session.startLevel} → %${session.endLevel}',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF00FF88).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '+%${session.levelGained}',
              style: const TextStyle(
                color: Color(0xFF00FF88),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
