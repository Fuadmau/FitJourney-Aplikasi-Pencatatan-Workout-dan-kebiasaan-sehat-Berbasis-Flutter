import 'package:flutter/material.dart';
import '../models/user_models.dart';
import '../services/firestore_service.dart';
import '../services/services.dart';

class AppProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  bool _darkMode = false;
  int _currentIndex = 0;

  bool get darkMode => _darkMode;
  int get currentIndex => _currentIndex;

  void setIndex(int i) {
    _currentIndex = i;
    notifyListeners();
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    notifyListeners();
  }

  void setDarkMode(bool val) {
    _darkMode = val;
    notifyListeners();
  }

  // Inisialisasi habit default saat user pertama login
  Future<void> initUserData(String uid) async {
    await _db.initDefaultHabits(uid);
  }
}
