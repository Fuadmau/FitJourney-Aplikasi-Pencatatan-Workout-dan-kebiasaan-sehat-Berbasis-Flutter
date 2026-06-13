import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/habit_model.dart';
import '../models/progress_model.dart';
import '../models/workout_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ══════════════════════════════════════════════
  // WORKOUT
  // ══════════════════════════════════════════════

  Stream<List<WorkoutModel>> streamWorkouts(String uid) {
    return _db
        .collection('workouts')
        .where('uid', isEqualTo: uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => WorkoutModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  // ✅ Stream workout minggu ini — real-time untuk dashboard
  Stream<List<WorkoutModel>> streamWeeklyWorkouts(String uid) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start =
    DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return _db
        .collection('workouts')
        .where('uid', isEqualTo: uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => WorkoutModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Stream<List<WorkoutModel>> streamTodayWorkouts(String uid) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    return _db
        .collection('workouts')
        .where('uid', isEqualTo: uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => WorkoutModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Future<void> addWorkout(WorkoutModel workout) async {
    await _db.collection('workouts').add(workout.toMap());
  }

  Future<void> updateWorkout(String id, Map<String, dynamic> data) async {
    await _db.collection('workouts').doc(id).update(data);
  }

  Future<void> deleteWorkout(String id) async {
    await _db.collection('workouts').doc(id).delete();
  }

  Future<void> toggleWorkoutComplete(WorkoutModel workout) async {
    await _db.collection('workouts').doc(workout.id).update({
      'completed': !workout.completed,
    });
  }

  // Untuk stats screen (chart)
  Future<Map<String, dynamic>> getWeeklyStats(String uid) async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start =
    DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final snap = await _db
        .collection('workouts')
        .where('uid', isEqualTo: uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .get();
    final workouts = snap.docs
        .map((doc) => WorkoutModel.fromMap(doc.data(), doc.id))
        .toList();
    return {
      'total': workouts.length,
      'completed': workouts.where((w) => w.completed).length,
      'totalCalories': workouts.fold<int>(0, (sum, w) => sum + w.calories),
      'totalMinutes': workouts.fold<int>(0, (sum, w) => sum + w.duration),
    };
  }

  Future<List<Map<String, dynamic>>> getWeeklyChartData(String uid) async {
    final now = DateTime.now();
    final results = <Map<String, dynamic>>[];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final start = DateTime(day.year, day.month, day.day);
      final end = start.add(const Duration(days: 1));
      final snap = await _db
          .collection('workouts')
          .where('uid', isEqualTo: uid)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThan: Timestamp.fromDate(end))
          .get();
      final workouts = snap.docs
          .map((doc) => WorkoutModel.fromMap(doc.data(), doc.id))
          .toList();
      results.add({
        'day': DateFormat('EEE', 'id_ID').format(day),
        'count': workouts.length,
        'calories': workouts.fold<int>(0, (s, w) => s + w.calories),
      });
    }
    return results;
  }

  // ══════════════════════════════════════════════
  // HABIT
  // ══════════════════════════════════════════════

  String _todayKey() => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Stream<List<HabitModel>> streamTodayHabits(String uid) {
    return _db
        .collection('habits')
        .where('uid', isEqualTo: uid)
        .where('date', isEqualTo: _todayKey())
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => HabitModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Future<void> initDefaultHabits(String uid) async {
    final today = _todayKey();
    final existing = await _db
        .collection('habits')
        .where('uid', isEqualTo: uid)
        .where('date', isEqualTo: today)
        .get();
    if (existing.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (final h in HabitModel.defaultHabits) {
      final ref = _db.collection('habits').doc();
      batch.set(ref, {
        'uid': uid,
        'title': h['title'],
        'icon': h['icon'],
        'target': int.parse(h['target']!),
        'unit': h['unit'],
        'completed': 0,
        'date': today,
        'createdAt': Timestamp.now(),
      });
    }
    await batch.commit();
  }

  Future<void> addHabit(HabitModel habit) async {
    await _db.collection('habits').add(habit.toMap());
  }

  Future<void> updateHabitProgress(String id, int completed) async {
    await _db.collection('habits').doc(id).update({'completed': completed});
  }

  Future<void> deleteHabit(String id) async {
    await _db.collection('habits').doc(id).delete();
  }

  Future<List<Map<String, dynamic>>> getHabitConsistency(String uid) async {
    final now = DateTime.now();
    final results = <Map<String, dynamic>>[];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final dayKey = DateFormat('yyyy-MM-dd').format(day);
      final snap = await _db
          .collection('habits')
          .where('uid', isEqualTo: uid)
          .where('date', isEqualTo: dayKey)
          .get();
      final habits = snap.docs
          .map((doc) => HabitModel.fromMap(doc.data(), doc.id))
          .toList();
      final done = habits.where((h) => h.isDone).length;
      results.add({
        'day': DateFormat('EEE', 'id_ID').format(day),
        'total': habits.length,
        'done': done,
        'rate': habits.isEmpty ? 0.0 : done / habits.length,
      });
    }
    return results;
  }

  // ══════════════════════════════════════════════
  // PROGRESS TUBUH
  // ══════════════════════════════════════════════

  Stream<List<ProgressModel>> streamProgress(String uid) {
    return _db
        .collection('progress')
        .where('uid', isEqualTo: uid)
        .orderBy('date', descending: true)
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => ProgressModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Future<void> addProgress(ProgressModel progress) async {
    await _db.collection('progress').add(progress.toMap());
  }

  Future<void> deleteProgress(String id) async {
    await _db.collection('progress').doc(id).delete();
  }

  Future<ProgressModel?> getLatestProgress(String uid) async {
    final snap = await _db
        .collection('progress')
        .where('uid', isEqualTo: uid)
        .orderBy('date', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return ProgressModel.fromMap(snap.docs.first.data(), snap.docs.first.id);
  }
}
