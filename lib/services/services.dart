// lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_models.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream status login
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;

  // ── REGISTER ─────────────────────────────────────────────
  Future<UserModel?> register({
    required String email,
    required String password,
    required String nama,
    required int umur,
    required String gender,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    final userModel = UserModel(
      uid: user.uid,
      nama: nama,
      email: email,
      umur: umur,
      gender: gender,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _db.collection('users').doc(user.uid).set(userModel.toMap());
    return userModel;
  }

  // ── LOGIN ─────────────────────────────────────────────────
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // ── LOGOUT ───────────────────────────────────────────────
  Future<void> logout() async => await _auth.signOut();

  // ── GET USER DATA ─────────────────────────────────────────
  Future<UserModel?> getUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) return UserModel.fromMap(doc.data()!);
    return null;
  }

  // ── UPDATE USER ───────────────────────────────────────────
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    await _db.collection('users').doc(uid).update(data);
  }
}


