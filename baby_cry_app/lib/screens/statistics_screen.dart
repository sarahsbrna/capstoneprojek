import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final Color primaryColor = const Color(0xFFD6A38B);
  final Color bgColor = const Color(0xFFF7F5F2);

  @override
  void initState() {
    super.initState();
    // Ambil data awal (Hari Ini)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HomeProvider>(context, listen: false).fetchStatistics("day");
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<HomeProvider>(context);
    final stats = prov.realStats;
    final bool isOwner = prov.userRole == "owner";

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(isOwner ? "Insight Pengelola" : "Laporan Si Kecil", 
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent, elevation: 0, centerTitle: true, foregroundColor: Colors.black,
      ),
      body: prov.isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () => prov.fetchStatistics(prov.selectedPeriod),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. FILTER PERIODE (FRIENDLY PILLS)
                  _buildPeriodFilter(prov),
                  const SizedBox(height: 25),

                  // 2. KARTU RINGKASAN UTAMA
                  _buildMainBanner(stats, isOwner),
                  const SizedBox(height: 30),

                  // 3. GRID KLASIFIKASI AI
                  const Text("Analisis Jenis Tangisan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildClassificationSection(stats['classification'] ?? {}),
                  const SizedBox(height: 30),

                  // 4. LOGIKA DATA REAL PER ROLE
                  if (isOwner) ...[
                    const Text("Detail Tiap Orang Tua & Bayi", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildOwnerDetailedList(stats['detailed_stats'] ?? []),
                  ] else ...[
                    const Text("Aktivitas Bayi Anda", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildParentBabyList(stats['per_baby'] ?? {}),
                  ],

                  const SizedBox(height: 30),
                  
                  // 5. BOX INSIGHT (WAKTU PALING RAMAI)
                  _buildInsightBox(stats['peak_hour'] ?? "00:00"),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
    );
  }

  // --- WIDGET KOMPONEN ---

  Widget _buildMainBanner(Map<String, dynamic> stats, bool isOwner) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Text(isOwner ? "Total Deteksi Seluruh Sistem" : "Total Deteksi Hari Ini", 
            style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(stats['total']?.toString() ?? "0", 
            style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildClassificationSection(Map<dynamic, dynamic> data) {
    return Row(
      children: [
        _classCard("Lelah", data['lelah'] ?? 0, Colors.blue),
        const SizedBox(width: 12),
        _classCard("Sakit", data['sakit'] ?? 0, Colors.red),
        const SizedBox(width: 12),
        _classCard("Uncomfortable", data['tidak_nyaman'] ?? 0, Colors.orange),
      ],
    );
  }

  Widget _classCard(String label, dynamic val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Text(val.toString(), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // KHUSUS OWNER: List Expandable (Orang Tua -> Bayi) [1]
  Widget _buildOwnerDetailedList(List<dynamic> list) {
    if (list.isEmpty) return _emptyInfo("Belum ada aktivitas terekam.");
    return Column(
      children: list.map((parent) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            leading: CircleAvatar(backgroundColor: primaryColor.withOpacity(0.1), child: const Icon(Icons.person, size: 20, color: Color(0xFFD6A38B))),
            title: Text(parent['nama_orang_tua'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text("${parent['babies'].length} Bayi", style: const TextStyle(fontSize: 11)),
            children: [
              const Divider(indent: 20, endIndent: 20, height: 1),
              ...parent['babies'].map<Widget>((baby) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 30),
                leading: const Icon(Icons.child_care, size: 18, color: Colors.grey),
                // === SINKRONISASI OWNER: Menampilkan "Nama Bayi (Anak Orang Tua)" === [1]
                title: Text(
                  "${baby['nama_bayi']} (Anak ${parent['nama_orang_tua']})", 
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)
                ),
                trailing: Text("${baby['count']} Deteksi", style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 13)),
              )).toList(),
            ],
          ),
        ),
      )).toList(),
    );
  }

  // KHUSUS PARENT: List Bayinya Sendiri [1]
  Widget _buildParentBabyList(Map<dynamic, dynamic> data) {
    return Column(
      children: data.entries.map((e) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            const Icon(Icons.face_retouching_natural_rounded, color: Colors.orange),
            const SizedBox(width: 15),
            // === SINKRONISASI PARENT: Dibungkus Expanded agar teks panjang tidak meluber === [1]
            Expanded(
              child: Text(
                e.key, // Ini akan berisi "Nama Bayi (Orang Tua: Nama)" dari Laravel [1]
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis, // Memotong teks dengan '...' jika terlalu panjang [1]
              ),
            ),
            const SizedBox(width: 10),
            Text("${e.value}x Menangis", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildInsightBox(String peakHour) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.brown.shade800, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Colors.amber, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Insight AI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                Text("Berdasarkan data, jam paling sibuk bayi menangis adalah pukul $peakHour.", 
                  style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- REUSABLE PILL FILTER ---
  Widget _buildPeriodFilter(HomeProvider prov) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          _filterBtn("Harian", "day", prov),
          _filterBtn("Mingguan", "week", prov),
          _filterBtn("Bulanan", "month", prov),
        ],
      ),
    );
  }

  Widget _filterBtn(String label, String code, HomeProvider prov) {
    bool active = prov.selectedPeriod == code;
    return Expanded(
      child: GestureDetector(
        onTap: () => prov.fetchStatistics(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: active ? primaryColor : Colors.white, borderRadius: BorderRadius.circular(15)),
          child: Center(child: Text(label, style: TextStyle(color: active ? Colors.white : Colors.grey, fontWeight: FontWeight.bold, fontSize: 13))),
        ),
      ),
    );
  }

  Widget _emptyInfo(String text) => Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 12))));
}