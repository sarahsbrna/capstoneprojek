import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/home_provider.dart'; 

import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role; // Label UI (misal: "Owner" atau "Orang Tua")

  const LoginScreen({Key? key, required this.role}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  // Tema Warna Konsisten
  final Color bgColor = const Color(0xFFF7F5F2);
  final Color textDark = const Color(0xFF2D2D2D);
  final Color textLight = const Color(0xFF7A7A7A);
  final Color primaryColor = const Color(0xFFD6A38B);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // LOGIKA LOGIN & SINKRONISASI ROLE
  void _handleLogin() async {
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    final homeProv = Provider.of<HomeProvider>(context, listen: false);

    // 1. Validasi Sederhana
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar("Email dan Password tidak boleh kosong");
      return;
    }

    // 2. Eksekusi Login ke Laravel (Mendapatkan Token)
    bool success = await authProv.login(
      _emailController.text,
      _passwordController.text,
    );

    if (success) {
      // 3. KUNCI SINKRONISASI: Tunggu sampai data profil & role benar-benar masuk
      // Ini mencegah Owner masuk ke tampilan Parent karena data belum ter-update
      await homeProv.fetchAllData();

      if (mounted) {
        // 4. Navigasi Bersih ke Dashboard
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    } else {
      // Tampilkan error jika email tidak ditemukan atau password salah di DB
      _showSnackBar(authProv.errorMessage ?? "Login Gagal. Periksa akun Anda.");
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    // Monitor status loading dari AuthProvider
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                "Selamat Datang!",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textDark),
              ),
              const SizedBox(height: 8),
              Text(
                "Silakan masuk ke panel ${widget.role} untuk memantau deteksi tangisan.",
                style: TextStyle(fontSize: 14, color: textLight, height: 1.4),
              ),
              const SizedBox(height: 40),

              // Input Email
              _buildTextField(
                controller: _emailController,
                label: "Alamat Email",
                hint: "Masukkan email terdaftar",
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              // Input Password
              _buildTextField(
                controller: _passwordController,
                label: "Kata Sandi",
                hint: "Masukkan kata sandi",
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              const SizedBox(height: 40),

              // Tombol Login
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: authProvider.isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: authProvider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          "Masuk Sekarang",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                ),
              ),

              const SizedBox(height: 30),
              
              // Catatan Footer
              Center(
                child: Text(
                  widget.role == "Owner" 
                    ? "Gunakan akun administrator Anda." 
                    : "Akun Orang Tua diberikan oleh pihak pengelola.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget Helper: TextField dengan desain kartu bayangan
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textDark)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword ? _obscurePassword : false,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              prefixIcon: Icon(icon, color: primaryColor, size: 22),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    )
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
}