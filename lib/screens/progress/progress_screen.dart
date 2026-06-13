// lib/screens/progress/progress_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../models/progress_model.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/services.dart';
import '../../models/user_models.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _db = FirestoreService();
  bool _showWeight = true; // toggle antara weight dan BMI chart

  void _showAddProgress(String uid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AddProgressSheet(uid: uid, db: _db),
    );
  }

  Color _bmiColor(String kategori) {
    switch (kategori) {
      case 'Kurus':
        return Colors.blue;
      case 'Normal':
        return const Color(0xFF00C896);
      case 'Gemuk':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Tubuh'),
        actions: [
          IconButton(
            onPressed: () => _showAddProgress(uid),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: StreamBuilder<List<ProgressModel>>(
        stream: _db.streamProgress(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final records = snap.data ?? [];
          if (records.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.monitor_weight_outlined,
                      size: 72, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text('Belum ada data progress',
                      style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => _showAddProgress(uid),
                    icon: const Icon(Icons.add),
                    label: const Text('Catat Sekarang'),
                  ),
                ],
              ),
            );
          }

          final latest = records.first;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              // ── Stat terbaru ─────────────────────────────────
              Row(
                children: [
                  _StatBox(
                      label: 'Berat',
                      value: '${latest.weight}',
                      unit: 'kg',
                      icon: Icons.monitor_weight_outlined,
                      color: const Color(0xFF6C63FF)),
                  const SizedBox(width: 12),
                  _StatBox(
                      label: 'Tinggi',
                      value: '${latest.height}',
                      unit: 'cm',
                      icon: Icons.height,
                      color: Colors.blue),
                  const SizedBox(width: 12),
                  _StatBox(
                      label: 'BMI',
                      value: '${latest.bmi}',
                      unit: latest.kategoriBMI,
                      icon: Icons.analytics_outlined,
                      color: _bmiColor(latest.kategoriBMI)),
                ],
              ),
              const SizedBox(height: 20),

              // ── Chart ─────────────────────────────────────────
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Grafik Perkembangan',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15)),
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                  value: true,
                                  label: Text('Berat',
                                      style: TextStyle(fontSize: 12))),
                              ButtonSegment(
                                  value: false,
                                  label: Text('BMI',
                                      style: TextStyle(fontSize: 12))),
                            ],
                            selected: {_showWeight},
                            onSelectionChanged: (v) =>
                                setState(() => _showWeight = v.first),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 200,
                        child: _buildChart(records),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Riwayat ───────────────────────────────────────
              Text('Riwayat',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 10),
              ...records.map((r) => _ProgressTile(
                    record: r,
                    bmiColor: _bmiColor(r.kategoriBMI),
                    onDelete: () => _db.deleteProgress(r.id!),
                  )),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_progress',
        onPressed: () => _showAddProgress(uid),
        backgroundColor: const Color(0xFF00C896),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Catat', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildChart(List<ProgressModel> records) {
    // Data urut dari lama ke baru
    final sorted = [...records]..sort((a, b) => a.date.compareTo(b.date));
    final spots = sorted.asMap().entries.map((e) {
      final val = _showWeight ? e.value.weight : e.value.bmi;
      return FlSpot(e.key.toDouble(), val);
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (v) => FlLine(
            color: Colors.grey.shade200,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (v, _) => Text('${v.toInt()}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx < 0 || idx >= sorted.length) return const SizedBox();
                return Text(
                  DateFormat('d/M').format(sorted[idx].date),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                );
              },
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF00C896),
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                radius: 4,
                color: const Color(0xFF00C896),
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF00C896).withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat Box ───────────────────────────────────────────────────
class _StatBox extends StatelessWidget {
  final String label, value, unit;
  final IconData icon;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 8),
              Text(value,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: color)),
              Text(unit,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Progress Tile ──────────────────────────────────────────────
class _ProgressTile extends StatelessWidget {
  final ProgressModel record;
  final Color bmiColor;
  final VoidCallback onDelete;

  const _ProgressTile(
      {required this.record,
      required this.bmiColor,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(record.id ?? record.date.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Hapus Record?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal')),
            ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Hapus')),
          ],
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: bmiColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('${record.bmi}',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: bmiColor,
                          fontSize: 13)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                          .format(record.date),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${record.weight} kg · ${record.height} cm · ${record.kategoriBMI}',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey),
                    ),
                    if (record.notes.isNotEmpty)
                      Text(record.notes,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Add Progress Sheet ─────────────────────────────────────────
class _AddProgressSheet extends StatefulWidget {
  final String uid;
  final FirestoreService db;
  const _AddProgressSheet({required this.uid, required this.db});

  @override
  State<_AddProgressSheet> createState() => _AddProgressSheetState();
}

class _AddProgressSheetState extends State<_AddProgressSheet> {
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _loading = false;

  double get _bmi {
    final w = double.tryParse(_weightCtrl.text) ?? 0;
    final h = double.tryParse(_heightCtrl.text) ?? 0;
    if (h <= 0) return 0;
    return double.parse((w / ((h / 100) * (h / 100))).toStringAsFixed(1));
  }

  Future<void> _save() async {
    final w = double.tryParse(_weightCtrl.text);
    final h = double.tryParse(_heightCtrl.text);
    if (w == null || h == null || w <= 0 || h <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Masukkan berat dan tinggi yang valid')));
      return;
    }
    setState(() => _loading = true);
    await widget.db.addProgress(ProgressModel(
      uid: widget.uid,
      weight: w,
      height: h,
      notes: _notesCtrl.text.trim(),
      date: DateTime.now(),
      createdAt: DateTime.now(),
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Catat Progress',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                        labelText: 'Berat (kg)',
                        prefixIcon: Icon(Icons.monitor_weight_outlined)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _heightCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                        labelText: 'Tinggi (cm)',
                        prefixIcon: Icon(Icons.height)),
                  ),
                ),
              ],
            ),
            if (_bmi > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C896).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.analytics_outlined,
                        color: Color(0xFF00C896)),
                    const SizedBox(width: 10),
                    Text('BMI: $_bmi',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF00C896))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  prefixIcon: Icon(Icons.notes)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
