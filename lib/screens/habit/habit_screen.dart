// lib/screens/habit/habit_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/habit_model.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/services.dart';
import '../../models/user_models.dart';

class HabitScreen extends StatefulWidget {
  const HabitScreen({super.key});

  @override
  State<HabitScreen> createState() => _HabitScreenState();
}

class _HabitScreenState extends State<HabitScreen> {
  final _db = FirestoreService();

  void _showAddHabit(String uid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AddHabitSheet(uid: uid, db: _db),
    );
  }

  void _showUpdateProgress(BuildContext context, HabitModel habit) {
    int current = habit.completed;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(habit.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${habit.completed}/${habit.target} ${habit.unit}',
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      if (current > 0) setSt(() => current--);
                    },
                    icon: const Icon(Icons.remove_circle_outline, size: 30),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('$current',
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    onPressed: () {
                      if (current < habit.target) setSt(() => current++);
                    },
                    icon: const Icon(Icons.add_circle_outline,
                        size: 30, color: Color(0xFF00C896)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: habit.target > 0
                    ? (current / habit.target).clamp(0, 1)
                    : 0,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation(Color(0xFF00C896)),
                borderRadius: BorderRadius.circular(8),
                minHeight: 8,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _db.updateHabitProgress(habit.id!, current);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid ?? '';
    final today = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        actions: [
          IconButton(
            onPressed: () => _showAddHabit(uid),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          // Tanggal hari ini
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF00C896).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 18, color: Color(0xFF00C896)),
                const SizedBox(width: 8),
                Text(today,
                    style: const TextStyle(
                        color: Color(0xFF00C896),
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<HabitModel>>(
              stream: _db.streamTodayHabits(uid),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final habits = snap.data ?? [];
                if (habits.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: 72, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        const Text('Belum ada habit hari ini',
                            style: TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => _showAddHabit(uid),
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Habit'),
                        ),
                      ],
                    ),
                  );
                }

                final done = habits.where((h) => h.isDone).length;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  children: [
                    // Summary card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Progress Hari Ini',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15)),
                                  const SizedBox(height: 4),
                                  Text(
                                      '$done dari ${habits.length} habit selesai',
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 13)),
                                  const SizedBox(height: 12),
                                  LinearProgressIndicator(
                                    value: habits.isEmpty
                                        ? 0
                                        : done / habits.length,
                                    backgroundColor: Colors.grey.shade200,
                                    valueColor:
                                        const AlwaysStoppedAnimation(
                                            Color(0xFF00C896)),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                    minHeight: 10,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: CircularProgressIndicator(
                                    value: habits.isEmpty
                                        ? 0
                                        : done / habits.length,
                                    backgroundColor:
                                        Colors.grey.shade200,
                                    valueColor:
                                        const AlwaysStoppedAnimation(
                                            Color(0xFF00C896)),
                                    strokeWidth: 6,
                                  ),
                                ),
                                Text(
                                    '${habits.isEmpty ? 0 : (done / habits.length * 100).toInt()}%',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...habits.map((h) => _HabitCard(
                          habit: h,
                          onTap: () => _showUpdateProgress(context, h),
                          onDelete: () => _db.deleteHabit(h.id!),
                        )),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Habit Card ─────────────────────────────────────────────────
class _HabitCard extends StatelessWidget {
  final HabitModel habit;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HabitCard(
      {required this.habit,
      required this.onTap,
      required this.onDelete});

  IconData _getIcon() {
    switch (habit.icon) {
      case 'water_drop':
        return Icons.water_drop;
      case 'bedtime':
        return Icons.bedtime;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'menu_book':
        return Icons.menu_book;
      case 'self_improvement':
        return Icons.self_improvement;
      default:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(habit.id ?? habit.title),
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
            title: const Text('Hapus Habit?'),
            content: Text('Hapus "${habit.title}"?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal')),
              ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red),
                  child: const Text('Hapus')),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: habit.isDone
                        ? const Color(0xFF00C896).withOpacity(0.15)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_getIcon(),
                      color: habit.isDone
                          ? const Color(0xFF00C896)
                          : Colors.grey,
                      size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(habit.title,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              decoration: habit.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: habit.isDone
                                  ? Colors.grey
                                  : null)),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: habit.progress,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation(
                          habit.isDone
                              ? const Color(0xFF00C896)
                              : const Color(0xFF6C63FF),
                        ),
                        borderRadius: BorderRadius.circular(4),
                        minHeight: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${habit.completed}/${habit.target}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    Text(habit.unit,
                        style: const TextStyle(
                            fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Add Habit Sheet ─────────────────────────────────────────────
class _AddHabitSheet extends StatefulWidget {
  final String uid;
  final FirestoreService db;
  const _AddHabitSheet({required this.uid, required this.db});

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final _titleCtrl = TextEditingController();
  final _unitCtrl = TextEditingController(text: 'kali');
  int _target = 1;
  String _icon = 'check_circle_outline';
  bool _loading = false;

  final _icons = [
    {'label': 'Air', 'icon': 'water_drop'},
    {'label': 'Tidur', 'icon': 'bedtime'},
    {'label': 'Workout', 'icon': 'fitness_center'},
    {'label': 'Buku', 'icon': 'menu_book'},
    {'label': 'Meditasi', 'icon': 'self_improvement'},
  ];

  IconData _getIconData(String name) {
    switch (name) {
      case 'water_drop':
        return Icons.water_drop;
      case 'bedtime':
        return Icons.bedtime;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'menu_book':
        return Icons.menu_book;
      case 'self_improvement':
        return Icons.self_improvement;
      default:
        return Icons.check_circle_outline;
    }
  }

  Future<void> _save() async {
    if (_titleCtrl.text.isEmpty) return;
    setState(() => _loading = true);
    final habit = HabitModel(
      uid: widget.uid,
      title: _titleCtrl.text.trim(),
      icon: _icon,
      target: _target,
      unit: _unitCtrl.text.trim(),
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      createdAt: DateTime.now(),
    );
    await widget.db.addHabit(habit);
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
            Text('Tambah Habit',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nama Habit*',
                  prefixIcon: Icon(Icons.edit_outlined)),
            ),
            const SizedBox(height: 14),
            // Icon picker
            Text('Ikon',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: _icons
                  .map((i) => GestureDetector(
                        onTap: () =>
                            setState(() => _icon = i['icon']!),
                        child: AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _icon == i['icon']
                                ? const Color(0xFF00C896)
                                    .withOpacity(0.15)
                                : Colors.grey.shade100,
                            borderRadius:
                                BorderRadius.circular(12),
                            border: _icon == i['icon']
                                ? Border.all(
                                    color: const Color(0xFF00C896),
                                    width: 2)
                                : null,
                          ),
                          child: Icon(
                            _getIconData(i['icon']!),
                            color: _icon == i['icon']
                                ? const Color(0xFF00C896)
                                : Colors.grey,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _unitCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Satuan (misal: gelas, jam)'),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    const Text('Target',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey)),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (_target > 1)
                              setState(() => _target--);
                          },
                          icon: const Icon(
                              Icons.remove_circle_outline),
                        ),
                        Text('$_target',
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700)),
                        IconButton(
                          onPressed: () =>
                              setState(() => _target++),
                          icon: const Icon(
                              Icons.add_circle_outline,
                              color: Color(0xFF00C896)),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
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
                    : const Text('Simpan Habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
