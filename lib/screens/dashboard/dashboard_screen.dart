import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/habit_model.dart';
import '../../models/workout_model.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final app = context.watch<AppProvider>();
    final uid = auth.uid ?? '';
    final db = FirestoreService();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ─────────────────────────────────────
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFF00C896),
                    backgroundImage: auth.user?.photoUrl.isNotEmpty == true
                        ? NetworkImage(auth.user!.photoUrl)
                        : null,
                    child: auth.user?.photoUrl.isEmpty == true
                        ? Text(
                      auth.user?.nama.isNotEmpty == true
                          ? auth.user!.nama[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Selamat datang kembali,',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.grey)),
                        Text(
                          auth.user?.nama ?? 'Sobat Fit',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => app.toggleDarkMode(),
                    icon: Icon(app.darkMode
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded),
                  ),
                  // ✅ Logout yang benar — navigasi ke LoginScreen
                  IconButton(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Keluar?'),
                          content: const Text('Yakin ingin logout?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Batal')),
                            ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Logout')),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        await context.read<AuthProvider>().logout();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginScreen()),
                                (route) => false,
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.logout_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Banner motivasi ─────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C896), Color(0xFF00A37A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tetap Semangat! 💪',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Konsistensi adalah kunci keberhasilan',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.emoji_events,
                        color: Colors.white, size: 48),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Statistik Mingguan — REAL TIME via Stream ───
              Text('Minggu Ini',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              // ✅ Pakai StreamBuilder agar real-time
              StreamBuilder<List<WorkoutModel>>(
                stream: db.streamWeeklyWorkouts(uid),
                builder: (context, snap) {
                  final workouts = snap.data ?? [];
                  final total = workouts.length;
                  final totalCalories =
                  workouts.fold<int>(0, (s, w) => s + w.calories);
                  final totalMinutes =
                  workouts.fold<int>(0, (s, w) => s + w.duration);
                  return Row(
                    children: [
                      _StatCard(
                        label: 'Workout',
                        value: '$total',
                        unit: 'sesi',
                        icon: Icons.fitness_center,
                        color: const Color(0xFF6C63FF),
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Kalori',
                        value: '$totalCalories',
                        unit: 'kkal',
                        icon: Icons.local_fire_department,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Durasi',
                        value: '$totalMinutes',
                        unit: 'menit',
                        icon: Icons.timer_outlined,
                        color: Colors.blue,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // ── Habit Hari Ini ──────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Habit Hari Ini',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  TextButton(
                    onPressed: () => app.setIndex(2),
                    child: const Text('Lihat Semua',
                        style: TextStyle(color: Color(0xFF00C896))),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<HabitModel>>(
                stream: db.streamTodayHabits(uid),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final habits = snap.data ?? [];
                  if (habits.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.grey),
                            const SizedBox(width: 10),
                            Text('Belum ada habit hari ini',
                                style:
                                TextStyle(color: Colors.grey.shade600)),
                          ],
                        ),
                      ),
                    );
                  }
                  final done = habits.where((h) => h.isDone).length;
                  return Column(
                    children: [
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
                                  Text('$done / ${habits.length} selesai',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  Text(
                                      '${(done / habits.length * 100).toInt()}%',
                                      style: const TextStyle(
                                          color: Color(0xFF00C896),
                                          fontWeight: FontWeight.w700)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              LinearProgressIndicator(
                                value: done / habits.length,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: const AlwaysStoppedAnimation(
                                    Color(0xFF00C896)),
                                borderRadius: BorderRadius.circular(8),
                                minHeight: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...habits.take(3).map((h) => _HabitTile(habit: h)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // ── Workout Hari Ini ────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Workout Hari Ini',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  TextButton(
                    onPressed: () => app.setIndex(1),
                    child: const Text('Lihat Semua',
                        style: TextStyle(color: Color(0xFF00C896))),
                  ),
                ],
              ),
              StreamBuilder<List<WorkoutModel>>(
                stream: db.streamTodayWorkouts(uid),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final workouts = snap.data ?? [];
                  if (workouts.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.add_circle_outline,
                                color: Color(0xFF00C896)),
                            const SizedBox(width: 10),
                            const Text('Belum ada workout hari ini'),
                          ],
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: workouts
                        .take(3)
                        .map((w) => _WorkoutTile(workout: w))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat Card ──────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value, unit;
  final IconData icon;
  final Color color;

  const _StatCard({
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
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              Text(unit,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  final HabitModel habit;
  const _HabitTile({required this.habit});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              habit.isDone ? Icons.check_circle : Icons.circle_outlined,
              color: habit.isDone ? const Color(0xFF00C896) : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(habit.title,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      decoration:
                      habit.isDone ? TextDecoration.lineThrough : null)),
            ),
            Text(
              '${habit.completed}/${habit.target} ${habit.unit}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutTile extends StatelessWidget {
  final WorkoutModel workout;
  const _WorkoutTile({required this.workout});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00C896).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.fitness_center,
                  color: Color(0xFF00C896), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(workout.workoutName,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                      '${workout.duration} mnt · ${workout.calories} kkal · ${workout.category}',
                      style:
                      const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            Icon(
              workout.completed
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color:
              workout.completed ? const Color(0xFF00C896) : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
