// lib/screens/workout/workout_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/workout_model.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/services.dart';
import '../../models/user_models.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final _db = FirestoreService();

  void _showAddWorkout(BuildContext context, String uid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddWorkoutSheet(uid: uid, db: _db),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Workout'),
        actions: [
          IconButton(
            onPressed: () => _showAddWorkout(context, uid),
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Tambah Workout',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_workout',
        onPressed: () => _showAddWorkout(context, uid),
        backgroundColor: const Color(0xFF00C896),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder<List<WorkoutModel>>(
        stream: _db.streamWorkouts(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final workouts = snap.data ?? [];
          if (workouts.isEmpty) {
            return _EmptyState(
              icon: Icons.fitness_center,
              title: 'Belum ada workout',
              subtitle: 'Tambahkan latihan pertamamu!',
              onAction: () => _showAddWorkout(context, uid),
            );
          }
          // Group by date
          final grouped = <String, List<WorkoutModel>>{};
          for (final w in workouts) {
            final key = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(w.date);
            grouped.putIfAbsent(key, () => []).add(w);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: grouped.entries.map((e) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(e.key,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF00C896))),
                  ),
                  ...e.value.map((w) => _WorkoutCard(
                        workout: w,
                        db: _db,
                        onDelete: () => _db.deleteWorkout(w.id!),
                      )),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// ── Workout Card ────────────────────────────────────────────────
class _WorkoutCard extends StatelessWidget {
  final WorkoutModel workout;
  final FirestoreService db;
  final VoidCallback onDelete;

  const _WorkoutCard(
      {required this.workout, required this.db, required this.onDelete});

  Color _categoryColor() {
    switch (workout.category) {
      case 'Kekuatan':
        return const Color(0xFF6C63FF);
      case 'Kardio':
        return Colors.orange;
      case 'Fleksibilitas':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor();
    return Dismissible(
      key: Key(workout.id ?? ''),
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
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Hapus Workout?'),
            content: Text('Hapus "${workout.workoutName}"?'),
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
        );
      },
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Kategori indicator
              Container(
                width: 4,
                height: 60,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(workout.workoutName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _InfoChip(
                            icon: Icons.timer_outlined,
                            label: '${workout.duration} mnt'),
                        const SizedBox(width: 8),
                        _InfoChip(
                            icon: Icons.local_fire_department,
                            label: '${workout.calories} kkal'),
                        if (workout.sets > 0) ...[
                          const SizedBox(width: 8),
                          _InfoChip(
                              icon: Icons.repeat,
                              label:
                                  '${workout.sets}×${workout.reps}'),
                        ],
                      ],
                    ),
                    if (workout.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(workout.notes,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              // Complete toggle
              GestureDetector(
                onTap: () => db.toggleWorkoutComplete(workout),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: workout.completed
                        ? const Color(0xFF00C896)
                        : Colors.transparent,
                    border: Border.all(
                      color: workout.completed
                          ? const Color(0xFF00C896)
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: workout.completed
                      ? const Icon(Icons.check, color: Colors.white, size: 20)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey),
        const SizedBox(width: 3),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

// ── Add Workout Bottom Sheet ────────────────────────────────────
class _AddWorkoutSheet extends StatefulWidget {
  final String uid;
  final FirestoreService db;
  const _AddWorkoutSheet({required this.uid, required this.db});

  @override
  State<_AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends State<_AddWorkoutSheet> {
  final _nameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController(text: '30');
  final _caloriesCtrl = TextEditingController(text: '100');
  final _setsCtrl = TextEditingController(text: '3');
  final _repsCtrl = TextEditingController(text: '10');
  final _notesCtrl = TextEditingController();
  String _category = 'Kekuatan';
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _caloriesCtrl.dispose();
    _setsCtrl.dispose();
    _repsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nama workout harus diisi')));
      return;
    }
    setState(() => _loading = true);
    final workout = WorkoutModel(
      uid: widget.uid,
      workoutName: _nameCtrl.text.trim(),
      category: _category,
      duration: int.tryParse(_durationCtrl.text) ?? 30,
      calories: int.tryParse(_caloriesCtrl.text) ?? 100,
      sets: int.tryParse(_setsCtrl.text) ?? 0,
      reps: int.tryParse(_repsCtrl.text) ?? 0,
      notes: _notesCtrl.text.trim(),
      date: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await widget.db.addWorkout(workout);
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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Tambah Workout',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),

            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nama Workout*',
                  prefixIcon: Icon(Icons.fitness_center)),
            ),
            const SizedBox(height: 14),

            // Kategori
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.category_outlined)),
              items: WorkoutModel.categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Durasi (mnt)',
                        prefixIcon: Icon(Icons.timer_outlined)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _caloriesCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Kalori (kkal)',
                        prefixIcon: Icon(Icons.local_fire_department)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _setsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Sets',
                        prefixIcon: Icon(Icons.repeat)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _repsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Reps',
                        prefixIcon: Icon(Icons.format_list_numbered)),
                  ),
                ),
              ],
            ),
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
                    : const Text('Simpan Workout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty State Widget ─────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(subtitle,
              style:
                  TextStyle(fontSize: 14, color: Colors.grey.shade500)),
          if (onAction != null) ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Sekarang'),
            ),
          ],
        ],
      ),
    );
  }
}
