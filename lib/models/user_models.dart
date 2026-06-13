// lib/models/user_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String nama;
  final String email;
  final int umur;
  final String gender;
  final String photoUrl;
  final bool darkMode;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.umur,
    this.gender = 'male',
    this.photoUrl = '',
    this.darkMode = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      nama: map['nama'] ?? '',
      email: map['email'] ?? '',
      umur: map['umur'] ?? 0,
      gender: map['gender'] ?? 'male',
      photoUrl: map['photoUrl'] ?? '',
      darkMode: map['darkMode'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nama': nama,
      'email': email,
      'umur': umur,
      'gender': gender,
      'photoUrl': photoUrl,
      'darkMode': darkMode,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}








