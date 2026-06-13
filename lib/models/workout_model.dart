import 'package:cloud_firestore/cloud_firestore.dart';
class WorkoutModel {
  final String? id;
  final String uid;
  final String workoutName;
  final String category;
  final int duration;     // menit
  final int calories;     // kkal
  final int sets;
  final int reps;
  final String notes;
  final bool completed;
  final DateTime date;
  final DateTime createdAt;

  static const List<String> categories = [
    'Kekuatan',
    'Kardio',
    'Fleksibilitas',
    'Lainnya',
  ];

  WorkoutModel({
    this.id,
    required this.uid,
    required this.workoutName,
    this.category = 'Kekuatan',
    required this.duration,
    required this.calories,
    this.sets = 0,
    this.reps = 0,
    this.notes = '',
    this.completed = false,
    required this.date,
    required this.createdAt,
  });

  factory WorkoutModel.fromMap(Map<String, dynamic> map, String docId) {
    return WorkoutModel(
      id: docId,
      uid: map['uid'] ?? '',
      workoutName: map['workout_name'] ?? '',
      category: map['category'] ?? 'Kekuatan',
      duration: map['duration'] ?? 0,
      calories: map['calories'] ?? 0,
      sets: map['sets'] ?? 0,
      reps: map['reps'] ?? 0,
      notes: map['notes'] ?? '',
      completed: map['completed'] ?? false,
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'workout_name': workoutName,
      'category': category,
      'duration': duration,
      'calories': calories,
      'sets': sets,
      'reps': reps,
      'notes': notes,
      'completed': completed,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  WorkoutModel copyWith({bool? completed}) {
    return WorkoutModel(
      id: id,
      uid: uid,
      workoutName: workoutName,
      category: category,
      duration: duration,
      calories: calories,
      sets: sets,
      reps: reps,
      notes: notes,
      completed: completed ?? this.completed,
      date: date,
      createdAt: createdAt,
    );
  }
}