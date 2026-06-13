// lib/screens/stats/stats_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';
import '../../services/services.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _db = FirestoreService();
  final _notif = NotificationService();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid ?? '';
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik & Reminder'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: const Color(0xFF00C896),
          labelColor: const Color(0xFF00C896),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Statistik'),
            Tab(text: 'Reminder'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _StatsTab(uid: uid, db: _db),
          _ReminderTab(notif: _notif, app: app),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// STATS TAB
// ══════════════════════════════════════════════════════════════
class _StatsTab extends StatelessWidget {
  final String uid;
  final FirestoreService db;
  const _StatsTab({required this.uid, required this.db});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // ── Workout Mingguan ──────────────────────────────────
        Text('Workout per Hari (7 Hari Terakhir)',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: db.getWeeklyChartData(uid),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const SizedBox(
                      height: 180,
                      child: Center(child: CircularProgressIndicator()));
                }
                final data = snap.data!;
                return SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (v) => FlLine(
                          color: Colors.grey.shade200,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, _) {
                              final idx = v.toInt();
                              if (idx < 0 || idx >= data.length)
                                return const SizedBox();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(data[idx]['day'],
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey)),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (v, _) => Text(
                              '${v.toInt()}',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.grey),
                            ),
                            interval: 1,
                          ),
                        ),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      barGroups: data.asMap().entries.map((e) {
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: (e.value['count'] as int).toDouble(),
                              color: const Color(0xFF00C896),
                              width: 20,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6)),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 24),

        // ── Konsistensi Habit ─────────────────────────────────
        Text('Konsistensi Habit (7 Hari Terakhir)',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: db.getHabitConsistency(uid),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const SizedBox(
                      height: 180,
                      child: Center(child: CircularProgressIndicator()));
                }
                final data = snap.data!;
                return SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: 1,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (v) => FlLine(
                          color: Colors.grey.shade200,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, _) {
                              final idx = v.toInt();
                              if (idx < 0 || idx >= data.length)
                                return const SizedBox();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(data[idx]['day'],
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey)),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 36,
                            getTitlesWidget: (v, _) => Text(
                              '${(v * 100).toInt()}%',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.grey),
                            ),
                            interval: 0.5,
                          ),
                        ),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: data.asMap().entries.map((e) {
                            return FlSpot(e.key.toDouble(),
                                (e.value['rate'] as num).toDouble());
                          }).toList(),
                          isCurved: true,
                          color: const Color(0xFF6C63FF),
                          barWidth: 3,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, _, __, ___) =>
                                FlDotCirclePainter(
                              radius: 5,
                              color: const Color(0xFF6C63FF),
                              strokeWidth: 2,
                              strokeColor: Colors.white,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            color: const Color(0xFF6C63FF).withOpacity(0.08),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 24),

        // ── Kalori Mingguan ───────────────────────────────────
        Text('Kalori Terbakar (7 Hari Terakhir)',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: db.getWeeklyChartData(uid),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator()));
                }
                final data = snap.data!;
                final total = data.fold<int>(
                    0, (s, d) => s + (d['calories'] as int));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total: $total kkal',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
                            color: Color(0xFF00C896))),
                    const SizedBox(height: 12),
                    ...data.map((d) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                  width: 36,
                                  child: Text(d['day'],
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey))),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Stack(
                                  children: [
                                    Container(
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: total > 0
                                          ? (d['calories'] as int) /
                                              (total / 7 * 2)
                                              .clamp(1, double.infinity)
                                          : 0,
                                      child: Container(
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: Colors.orange
                                              .withOpacity(0.8),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 52,
                                child: Text(
                                  '${d['calories']} kkal',
                                  style: const TextStyle(fontSize: 11),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════
// REMINDER TAB
// ══════════════════════════════════════════════════════════════
class _ReminderTab extends StatefulWidget {
  final NotificationService notif;
  final AppProvider app;
  const _ReminderTab({required this.notif, required this.app});

  @override
  State<_ReminderTab> createState() => _ReminderTabState();
}

class _ReminderTabState extends State<_ReminderTab> {
  bool _workoutReminder = true;
  bool _airReminder = true;
  bool _malamReminder = true;
  TimeOfDay _workoutTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _airTime = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _malamTime = const TimeOfDay(hour: 21, minute: 0);
  bool _saving = false;

  Future<void> _pickTime(
      TimeOfDay current, Function(TimeOfDay) onPicked) async {
    final picked =
        await showTimePicker(context: context, initialTime: current);
    if (picked != null) onPicked(picked);
  }

  Future<void> _saveReminders() async {
    setState(() => _saving = true);
    await widget.notif.cancelAll();
    if (_workoutReminder) {
      await widget.notif.scheduleDaily(
        id: 1,
        title: '💪 Workout Reminder',
        body: 'Jangan lupa latihan hari ini! Tetap semangat!',
        hour: _workoutTime.hour,
        minute: _workoutTime.minute,
      );
    }
    if (_airReminder) {
      await widget.notif.scheduleDaily(
        id: 2,
        title: '💧 Minum Air',
        body: 'Sudah minum air hari ini? Jaga hidrasi tubuhmu!',
        hour: _airTime.hour,
        minute: _airTime.minute,
      );
    }
    if (_malamReminder) {
      await widget.notif.scheduleDaily(
        id: 3,
        title: '🌙 Recap Harian',
        body: 'Catat progress harianmu sebelum tidur!',
        hour: _malamTime.hour,
        minute: _malamTime.minute,
      );
    }
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reminder berhasil disimpan ✓'),
          backgroundColor: Color(0xFF00C896),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Card(
          child: Column(
            children: [
              _ReminderTile(
                icon: Icons.fitness_center,
                color: const Color(0xFF6C63FF),
                title: 'Workout Harian',
                subtitle: 'Pengingat untuk latihan',
                time: _workoutTime,
                enabled: _workoutReminder,
                onToggle: (v) => setState(() => _workoutReminder = v),
                onPickTime: () => _pickTime(_workoutTime,
                    (t) => setState(() => _workoutTime = t)),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _ReminderTile(
                icon: Icons.water_drop,
                color: Colors.blue,
                title: 'Minum Air',
                subtitle: 'Pengingat hidrasi',
                time: _airTime,
                enabled: _airReminder,
                onToggle: (v) => setState(() => _airReminder = v),
                onPickTime: () => _pickTime(
                    _airTime, (t) => setState(() => _airTime = t)),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _ReminderTile(
                icon: Icons.nightlight_round,
                color: Colors.indigo,
                title: 'Recap Malam',
                subtitle: 'Catat progress sebelum tidur',
                time: _malamTime,
                enabled: _malamReminder,
                onToggle: (v) => setState(() => _malamReminder = v),
                onPickTime: () => _pickTime(_malamTime,
                    (t) => setState(() => _malamTime = t)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Dark mode
        Card(
          child: SwitchListTile(
            value: widget.app.darkMode,
            onChanged: (v) => widget.app.setDarkMode(v),
            title: const Text('Dark Mode',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Ganti tampilan gelap/terang'),
            secondary: Icon(
              widget.app.darkMode
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              color: const Color(0xFF00C896),
            ),
            activeColor: const Color(0xFF00C896),
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _saving ? null : _saveReminders,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.save_outlined, color: Colors.white),
            label:
                Text(_saving ? 'Menyimpan...' : 'Simpan Reminder'),
          ),
        ),
      ],
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final TimeOfDay time;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  const _ReminderTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.enabled,
    required this.onToggle,
    required this.onPickTime,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          // Jam picker
          if (enabled)
            GestureDetector(
              onTap: onPickTime,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: color),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Switch(
            value: enabled,
            onChanged: onToggle,
            activeColor: const Color(0xFF00C896),
          ),
        ],
      ),
    );
  }
}
