import 'package:flutter/material.dart';

// Model sederhana untuk mengatur tema hasil
class _ResultTheme {
  final IconData icon;
  final Color color;
  final String label;

  _ResultTheme({required this.icon, required this.color, required this.label});
}

class DetectionResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  final String babyName;
  final String userRole;

  const DetectionResultScreen({
    Key? key,
    required this.result,
    required this.babyName,
    required this.userRole,
  }) : super(key: key);

  // Konstanta Warna Utama
  static const Color primaryColor = Color(0xFFD6A38B);
  static const Color backgroundColor = Color(0xFFF7F5F2);

  // Helper untuk menentukan Ikon & Warna berdasarkan hasil AI
  _ResultTheme _getTheme(String? category) {
    final cat = category?.toLowerCase() ?? "";

    if (cat.contains("lelah")) {
      return _ResultTheme(icon: Icons.bedtime_rounded, color: Colors.blue, label: "Lelah / Mengantuk");
    } else if (cat.contains("sakit")) {
      return _ResultTheme(icon: Icons.sick_rounded, color: Colors.red, label: "Rasa Sakit / Kolik");
    } else if (cat.contains("lapar") || cat.contains("nyaman")) {
      return _ResultTheme(icon: Icons.sentiment_very_dissatisfied_rounded, color: Colors.orange, label: "Tidak Nyaman / Popok");
    } else {
      return _ResultTheme(icon: Icons.sentiment_very_dissatisfied_rounded, color: Colors.orange, label: "Tidak Nyaman / Popok");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = _getTheme(result['category']);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("Hasil Analisis AI", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            _buildMainResultCard(theme),
            const SizedBox(height: 24),
            _buildProbabilityDistributionCard(), // <--- 1. SEKSI AKURASI SEMUA KELAS [1]
            const SizedBox(height: 24),
            _buildRecommendationSection(),
            const SizedBox(height: 40),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  // 1. KARTU HASIL UTAMA
  Widget _buildMainResultCard(_ResultTheme theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        children: [
          Text(
            userRole == "guest" ? "Deteksi Mode Tamu" : "Tangisan $babyName",
            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 20),
          
          // Ikon Dinamis
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(theme.icon, size: 80, color: theme.color),
          ),
          
          const SizedBox(height: 20),
          
          // Label Kategori
          Text(
            theme.label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: theme.color),
          ),
          const SizedBox(height: 8),
          
          Text(
            "Terdeteksi sebagai emosi dominan tangisan bayi Anda.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // --- 2. WIDGET BARU: VISUALISASI PERSENTASE KETIGA KELAS [1] ---
  Widget _buildProbabilityDistributionCard() {
    // Logika Penyelamat: Jika server belum mengirim array 'scores', buat visualisasi tiruan
    final Map<String, dynamic> scores = result['scores'] ?? {
      'lelah': result['category']?.toLowerCase() == 'lelah' ? result['confidence'] ?? '100.00%' : '0.00%',
      'sakit': result['category']?.toLowerCase() == 'sakit' ? result['confidence'] ?? '100.00%' : '0.00%',
      'tidak_nyaman': result['category']?.toLowerCase() == 'tidak_nyaman' ? result['confidence'] ?? '100.00%' : '0.00%',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Distribusi Akurasi AI",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF2D2D2D)),
          ),
          const SizedBox(height: 20),
          _buildAccuracyBar("Lelah / Mengantuk", scores['lelah'] ?? '0.00%', Colors.blue),
          _buildAccuracyBar("Rasa Sakit / Kolik", scores['sakit'] ?? '0.00%', Colors.red),
          _buildAccuracyBar("Tidak Nyaman / Popok", scores['tidak_nyaman'] ?? '0.00%', Colors.orange),
        ],
      ),
    );
  }

  // Widget Pembantu untuk Menggambar Bar/Batang Akurasi per baris [1]
  Widget _buildAccuracyBar(String label, String value, Color color) {
    final double percent = (double.tryParse(value.replaceAll('%', '')) ?? 0.0) / 100.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)),
              Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  // 3. BAGIAN REKOMENDASI
  Widget _buildRecommendationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            "Rekomendasi Tindakan",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF2D2D2D)),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: primaryColor.withOpacity(0.1)),
          ),
          child: Text(
            result['recommendation'] ?? "Pastikan bayi dalam posisi yang nyaman dan periksa kebersihan tubuhnya.",
            style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  // 4. TOMBOL AKSI
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 58,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 0,
            ),
            child: const Text(
              "Kembali ke Beranda",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ),
        if (userRole == "guest") ...[
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text(
              "Daftar Akun untuk Simpan Riwayat",
              style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ],
      ],
    );
  }
}