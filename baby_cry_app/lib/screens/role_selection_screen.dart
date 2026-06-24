import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import 'login_screen.dart';
import 'home_screen.dart'; 

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  // Warna Tema (Konsisten dengan seluruh aplikasi)
  static const Color bgColor = Color(0xFFF8F5F1);
  static const Color textDark = Color(0xFF2F2F2F);
  static const Color textLight = Color(0xFF8B8B8B);
  static const Color primaryColor = Color(0xFFD6A38B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // 1. Judul & Subjudul
                Text(
                  "Deteksi tangisan bayi\nlebih cepat & akurat",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Bantu memahami kebutuhan si kecil\ndengan teknologi AI.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: textLight,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 30),

                // 2. Gambar Bayi dengan Lengkungan Blob
                ClipPath(
                  clipper: BabyShapeClipper(),
                  child: Container(
                    width: double.infinity,
                    height: 300,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE0E0E0),
                      image: DecorationImage(
                        image: AssetImage('assets/images/bayi.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // 3. Label Instruksi
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Pilih peran untuk melanjutkan",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textDark,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 4. Role: Orang Tua (Arahkan ke Login)
                _buildRoleCard(
                  title: "Orang Tua",
                  subtitle: "Pantau dan pahami tangisan\nsi kecil kapan saja.",
                  icon: Icons.favorite_border_rounded,
                  iconBgColor: const Color(0xFFFFE8DB),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(role: "Orang Tua"),
                      ),
                    );
                  },
                ),

                // 5. Role: Owner (Arahkan ke Login Admin)
                _buildRoleCard(
                  title: "Owner",
                  subtitle: "Kelola akun orang tua dan\nmonitor semua bayi.",
                  icon: Icons.admin_panel_settings_outlined,
                  iconBgColor: const Color(0xFFE5EEF9),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(role: "Owner"),
                      ),
                    );
                  },
                ),

                // 6. Role: Guest (Tanpa Login)
                _buildRoleCard(
                  title: "Guest",
                  subtitle: "Coba fitur deteksi tangisan\ntanpa perlu login.",
                  icon: Icons.person_outline_rounded,
                  iconBgColor: const Color(0xFFEAF5E1),
                  onTap: () {
                    // Set mode guest di provider agar dashboard menyesuaikan
                    Provider.of<HomeProvider>(context, listen: false).setGuestMode();

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                    );
                  },
                ),

                const SizedBox(height: 25),

                // 7. Footer Privasi
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.verified_user_outlined, size: 14, color: textLight),
                    const SizedBox(width: 8),
                    Text(
                      "Privasi terjamin. Data aman bersama kami.",
                      style: GoogleFonts.poppins(fontSize: 11, color: textLight),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget Helper untuk Kartu Peran
  Widget _buildRoleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBgColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Container Ikon Bulat
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, size: 28, color: textDark),
                ),

                const SizedBox(width: 16),

                // Info Peran
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: textLight,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                // Ikon Panah
                const Icon(Icons.chevron_right_rounded, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Clipper untuk menciptakan bentuk lengkungan organik asimetris (Blob Wave)
class BabyShapeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    final double w = size.width;
    final double h = size.height;

    // Mulai dari sisi kiri
    path.moveTo(0, h * 0.35);

    // Lengkungan Atas (Melengkung ke atas)
    path.quadraticBezierTo(w * 0.45, -h * 0.05, w, h * 0.25);

    // Garis lurus ke bawah di sisi kanan
    path.lineTo(w, h * 0.85);

    // Lengkungan Bawah (Gelombang menarik ke kiri bawah)
    path.quadraticBezierTo(w * 0.5, h * 1.1, 0, h * 0.75);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => true;
}