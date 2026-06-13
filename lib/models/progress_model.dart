import 'package:cloud_firestore/cloud_firestore.dart';
class ProgressModel {
  final String? id;
  final String uid;
  final double weight;   // kg
  final double height;   // cm
  final double bmi;
  final String photoUrl;
  final String notes;
  final DateTime date;
  final DateTime createdAt;

  ProgressModel({
    this.id,
    required this.uid,
    required this.weight,
    required this.height,
    required this.date,
    this.photoUrl = '',
    this.notes = '',
    required this.createdAt,
  }) : bmi = _hitungBMI(weight, height);

  static double _hitungBMI(double weight, double height) {
    if (height <= 0) return 0;
    final heightM = height / 100;
    return double.parse((weight / (heightM * heightM)).toStringAsFixed(1));
  }

  String get kategoriBMI {
    if (bmi < 18.5) return 'Kurus';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Gemuk';
    return 'Obesitas';
  }

  factory ProgressModel.fromMap(Map<String, dynamic> map, String docId) {
    final w = (map['weight'] ?? 0).toDouble();
    final h = (map['height'] ?? 0).toDouble();
    return ProgressModel(
      id: docId,
      uid: map['uid'] ?? '',
      weight: w,
      height: h,
      photoUrl: map['photoUrl'] ?? '',
      notes: map['notes'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'weight': weight,
      'height': height,
      'bmi': bmi,
      'photoUrl': photoUrl,
      'notes': notes,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
