import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  // Helper untuk menentukan warna berdasarkan kategori tangisan
  Color _getCategoryColor(String category) {
    category = category.toLowerCase();
    if (category.contains("lapar")) return Colors.orange;
    if (category.contains("ngantuk")) return Colors.blue;
    if (category.contains("sakit")) return Colors.red;
    if (category.contains("popok")) return Colors.green;
    return const Color(0xFFD6A38B); // Default warna peach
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
      // Pengecekan Role: Guest tidak bisa melihat riwayat di database
      body: prov.userRole == "guest"
          ? _buildGuestEmptyState() 
          : RefreshIndicator(
              onRefresh: () => prov.fetchAllData(), // Tarik ke bawah untuk refresh
              color: const Color(0xFFD6A38B),
              child: prov.records.isEmpty
                  ? _buildEmptyState(context) // Kirim context ke sini
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      itemCount: prov.records.length,
                      itemBuilder: (context, index) {
                        final rec = prov.records[index];
                        return _buildHistoryCard(
                          category: rec.categoryName,
                          time: rec.createdAt,
                          accuracy: "${rec.confidence}%",
                          color: _getCategoryColor(rec.categoryName),
                        );
                      },
                    ),
            ),
    );
  }

  // Widget: Tampilan jika data kosong (Menerima BuildContext)
  Widget _buildEmptyState(BuildContext context) {
    return ListView( 
      children: [
        // Penggunaan MediaQuery yang benar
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

  // Widget: Desain Kartu Item Riwayat
  Widget _buildHistoryCard({
    required String category,
    required String time,
    required String accuracy,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Ikon Kategori Bulat
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.graphic_eq_rounded, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            
            // Informasi Teks (Kiri)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2D2D)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),

            // Badge Akurasi (Kanan)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  accuracy,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const Text(
                  "Akurasi",
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}