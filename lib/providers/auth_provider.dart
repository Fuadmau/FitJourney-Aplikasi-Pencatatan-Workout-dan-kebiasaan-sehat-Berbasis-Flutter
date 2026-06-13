import 'package:flutter/material.dart';
import '../models/user_models.dart';
import '../services/services.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  String? get uid => _user?.uid;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _error = msg;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final cred = await _authService.login(email: email, password: password);
      // ✅ Retry getUserData hingga 3x untuk menunggu Firestore propagasi
      UserModel? userData;
      for (int i = 0; i < 3; i++) {
        userData = await _authService.getUserData(cred.user!.uid);
        if (userData != null) break;
        await Future.delayed(const Duration(milliseconds: 500));
      }
      // ✅ Jika tetap null, buat UserModel dari Firebase Auth data
      _user = userData ?? UserModel(
        uid: cred.user!.uid,
        nama: cred.user!.displayName ?? email.split('@')[0],
        email: email,
        umur: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');
      _setError(_parseFirebaseError(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String nama,
    required int umur,
    required String gender,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authService.register(
        email: email,
        password: password,
        nama: nama,
        umur: umur,
        gender: gender,
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('REGISTER ERROR: $e');
      _setError(_parseFirebaseError(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (_user == null) return;
    await _authService.updateUser(_user!.uid, data);
    _user = await _authService.getUserData(_user!.uid);
    notifyListeners();
  }

  String _parseFirebaseError(String error) {
    if (error.contains('user-not-found')) return 'Email tidak ditemukan';
    if (error.contains('wrong-password')) return 'Password salah';
    if (error.contains('invalid-credential')) return 'Email atau password salah';
    if (error.contains('email-already-in-use')) return 'Email sudah digunakan';
    if (error.contains('weak-password')) return 'Password terlalu lemah (min. 6 karakter)';
    if (error.contains('invalid-email')) return 'Format email tidak valid';
    if (error.contains('network-request-failed')) return 'Tidak ada koneksi internet';
    if (error.contains('too-many-requests')) return 'Terlalu banyak percobaan, coba lagi nanti';
    return 'Terjadi kesalahan, coba lagi';
  }
}
