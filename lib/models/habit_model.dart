import 'package:cloud_firestore/cloud_firestore.dart';
class HabitModel {
  final String? id;
  final String uid;
  final String title;
  final String icon;
  final int target;
  final String unit;
  final int completed;
  final String date; // "YYYY-MM-DD"
  final DateTime createdAt;

  static const List<Map<String, String>> defaultHabits = [
    {'title': 'Minum Air', 'icon': 'water_drop', 'unit': 'gelas', 'target': '8'},
    {'title': 'Tidur Cukup', 'icon': 'bedtime', 'unit': 'jam', 'target': '8'},
    {'title': 'Workout', 'icon': 'fitness_center', 'unit': 'sesi', 'target': '1'},
    {'title': 'Membaca', 'icon': 'menu_book', 'unit': 'halaman', 'target': '20'},
    {'title': 'Meditasi', 'icon': 'self_improvement', 'unit': 'menit', 'target': '10'},
  ];

  HabitModel({
    this.id,
    required this.uid,
    required this.title,
    required this.icon,
    required this.target,
    required this.unit,
    this.completed = 0,
    required this.date,
    required this.createdAt,
  });

  bool get isDone => completed >= target;
  double get progress => target > 0 ? (completed / target).clamp(0, 1) : 0;

  factory HabitModel.fromMap(Map<String, dynamic> map, String docId) {
    return HabitModel(
      id: docId,
      uid: map['uid'] ?? '',
      title: map['title'] ?? '',
      icon: map['icon'] ?? 'check_circle',
      target: map['target'] ?? 1,
      unit: map['unit'] ?? '',
      completed: map['completed'] ?? 0,
      date: map['date'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'title': title,
      'icon': icon,
      'target': target,
      'unit': unit,
      'completed': completed,
      'date': date,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  HabitModel copyWith({int? completed}) {
    return HabitModel(
      id: id,
      uid: uid,
      title: title,
      icon: icon,
      target: target,
      unit: unit,
      completed: completed ?? this.completed,
      date: date,
      createdAt: createdAt,
    );
  }
}