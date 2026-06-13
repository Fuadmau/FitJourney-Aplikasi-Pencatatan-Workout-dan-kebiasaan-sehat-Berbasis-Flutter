import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../services/notification_service.dart';
import '../home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  int _umur = 20;
  String _gender = 'male';
  bool _obscure = true;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_namaCtrl.text.isEmpty ||
        _emailCtrl.text.isEmpty ||
        _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field wajib diisi'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_passCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password minimal 6 karakter'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Simpan provider SEBELUM await
    final auth = context.read<AuthProvider>();
    final appProvider = context.read<AppProvider>();

    final ok = await auth.register(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
      nama: _namaCtrl.text.trim(),
      umur: _umur,
      gender: _gender,
    );

    if (!mounted) return;

    if (ok) {
      // ✅ Tampilkan notif sukses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 10),
              Text('Selamat datang, ${auth.user?.nama ?? ''}! 🎉'),
            ],
          ),
          backgroundColor: const Color(0xFF00C896),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );

      await appProvider.initUserData(auth.uid!);
      if (!mounted) return;

      await NotificationService().setupDefaultReminders();
      if (!mounted) return;

      // ✅ Tunggu sebentar agar snackbar terlihat
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Registrasi gagal'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Daftar FitJourney 🏃',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Isi data dirimu untuk memulai',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey)),
              const SizedBox(height: 28),
              TextField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.person_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Password (min. 6 karakter)',
                  prefixIcon: const Icon(Icons.lock_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Umur
              Row(
                children: [
                  const Icon(Icons.cake_outlined, color: Colors.grey),
                  const SizedBox(width: 12),
                  Text('Umur: $_umur tahun'),
                  const Spacer(),
                  IconButton(
                    onPressed: () => setState(() {
                      if (_umur > 10) _umur--;
                    }),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _umur++),
                    icon: const Icon(Icons.add_circle_outline,
                        color: Color(0xFF00C896)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Gender
              Row(
                children: [
                  const Icon(Icons.wc_outlined, color: Colors.grey),
                  const SizedBox(width: 12),
                  const Text('Gender:'),
                  const SizedBox(width: 8),
                  Flexible(
                    child: ChoiceChip(
                      label: const Text('Laki-laki'),
                      selected: _gender == 'male',
                      onSelected: (_) => setState(() => _gender = 'male'),
                      selectedColor: const Color(0xFF00C896),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: ChoiceChip(
                      label: const Text('Perempuan'),
                      selected: _gender == 'female',
                      onSelected: (_) => setState(() => _gender = 'female'),
                      selectedColor: const Color(0xFF00C896),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: auth.isLoading ? null : _register,
                  child: auth.isLoading
                      ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                      : const Text('Buat Akun'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
