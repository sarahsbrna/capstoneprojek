import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  // Helper untuk menentukan warna berdasarkan kategori tangisan [1]
  Color _getCategoryColor(String category) {
    category = category.toLowerCase();
    if (category.contains("lelah") || category.contains("ngantuk")) return Colors.blue;
    if (category.contains("sakit") || category.contains("kolik")) return Colors.red;
    if (category.contains("nyaman") || category.contains("tidak")) return Colors.orange;
    return const Color(0xFFD6A38B); // Default warna peach
  }

  // Helper untuk menentukan ikon berdasarkan kategori tangisan [1]
  IconData _getCategoryIcon(String category) {
    category = category.toLowerCase();
    if (category.contains("lelah") || category.contains("ngantuk")) return Icons.bedtime_rounded;
    if (category.contains("sakit") || category.contains("kolik")) return Icons.sick_rounded;
    if (category.contains("nyaman") || category.contains("tidak")) return Icons.sentiment_very_dissatisfied_rounded;
    return Icons.face_rounded; // Default ikon wajah bayi
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<HomeProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F2),
      appBar: AppBar(
        title: const Text("Riwayat Tangisan", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF2D2D2D),
        centerTitle: true,
      ),
      body: prov.userRole == "guest"
          ? _buildGuestEmptyState() 
          : RefreshIndicator(
              onRefresh: () => prov.fetchAllData(), 
              color: const Color(0xFFD6A38B),
              child: prov.records.isEmpty
                  ? _buildEmptyState(context)
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      itemCount: prov.records.length,
                      itemBuilder: (context, index) {
                        final rec = prov.records[index];

                        // --- ANTISIPASI NULL SAFETY (UI SANGAT AMAN & ANTI-CRASH) --- [4]
                        final String category = rec.categoryName ?? "Tidak Nyaman";
                        final String babyName = rec.babyName ?? "Tamu";
                        final String parentName = rec.parentName ?? "Umum (Tanpa Login)";
                        final String time = rec.createdAt ?? "-";
                        
                        // Menghindari persen ganda jika dari Laravel sudah membawa tanda '%'
                        String accuracy = rec.confidence ?? "0%";
                        if (!accuracy.contains('%')) {
                          accuracy = "$accuracy%";
                        }

                        return _buildHistoryCard(
                          category: category,
                          babyName: babyName,
                          parentName: parentName,
                          time: time,
                          accuracy: accuracy,
                          color: _getCategoryColor(category),
                          icon: _getCategoryIcon(category),
                        );
                      },
                    ),
            ),
    );
  }

  // Widget: Tampilan jika data kosong
  Widget _buildEmptyState(BuildContext context) {
    return ListView( 
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
        Center(
          child: Column(
            children: [
              Icon(Icons.history_toggle_off_rounded, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text(
                "Belum ada riwayat tangisan.", 
                style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w600)
              ),
              const SizedBox(height: 4),
              const Text(
                "Mulai deteksi sekarang di Beranda.", 
                style: TextStyle(color: Colors.grey, fontSize: 13)
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widget: Tampilan khusus Guest (Tanpa Login)
  Widget _buildGuestEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.brown.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.lock_person_rounded, size: 80, color: Colors.brown.withOpacity(0.3)),
            ),
            const SizedBox(height: 24),
            const Text(
              "Fitur Terbatas",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2D2D2D)),
            ),
            const SizedBox(height: 12),
            const Text(
              "Riwayat deteksi hanya tersedia untuk pengguna terdaftar (Owner atau Orang Tua).",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, height: 1.5, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // Widget: Desain Kartu Item Riwayat (SANGAT DETAIL & MUDAH DIPAHAMI) [1]
  Widget _buildHistoryCard({
    required String category,
    required String babyName,
    required String parentName, // <--- Parameter baru nama orang tua [1]
    required String time,
    required String accuracy,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Row(
          children: [
            // Ikon Kategori Dinamis [1]
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 16),
            
            // Informasi Teks (Kiri) [1]
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kategori Tangisan
                  Text(
                    category,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2D2D)),
                  ),
                  const SizedBox(height: 8),
                  
                  // Baris Informasi Anak (Bayi) [1]
                  Row(
                    children: [
                      const Icon(Icons.child_care_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        "Anak: $babyName",
                        style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Baris Informasi Orang Tua [1]
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        "Orang Tua: $parentName",
                        style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Baris Informasi Tanggal / Waktu [1]
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        time,
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Badge Akurasi (Kanan) [1]
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    accuracy,
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const Text(
                    "Akurasi",
                    style: TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}