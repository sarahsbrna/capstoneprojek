import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import 'detection_screen.dart';
import 'add_baby_screen.dart';
import 'manage_parents_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart'; // Import halaman baru
import 'tips_screen.dart';       // Import halaman baru

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final Color primaryColor = const Color(0xFFD6A38B);

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<HomeProvider>(context);

    // LOGIKA NAVIGASI: Daftar halaman harus berjumlah 5 sesuai Navbar
    final List<Widget> pages = [
      _buildDashboardContent(prov), // Index 0: Beranda
      const StatisticsScreen(),     // Index 1: Statistik
      const HistoryScreen(),        // Index 2: Riwayat
      const TipsScreen(),           // Index 3: Tips
      const SettingsScreen(),       // Index 4: Profil
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F2),
      body: prov.isLoading && _currentIndex == 0
          ? const Center(child: CircularProgressIndicator())
          : pages[_currentIndex], // Body berubah otomatis sesuai tab yang dipilih
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          // PROTEKSI GUEST: Guest tidak boleh masuk ke Statistik & Riwayat
          if (prov.userRole == "guest" && (index == 1 || index == 2)) {
            _showGuestWarning();
            return;
          }
          setState(() => _currentIndex = index);
        },
        type: BottomNavigationBarType.fixed, // Penting agar 5 ikon muat & rapi
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Beranda"),
          BottomNavigationBarItem(icon: Icon(Icons.insights_rounded), label: "Statistik"),
          BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: "Riwayat"),
          BottomNavigationBarItem(icon: Icon(Icons.lightbulb_rounded), label: "Tips"),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profil"),
        ],
      ),
    );
  }

  // --- KONTEN DASHBOARD UTAMA (TIDAK ADA PERUBAHAN DESAIN) ---
  Widget _buildDashboardContent(HomeProvider prov) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () =>
            prov.userRole != "guest" ? prov.fetchAllData() : Future.value(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Halo, ${prov.userName}!",
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              Text(
                prov.userRole == "owner"
                    ? "Administrator Sistem"
                    : "Pantau bayi Anda dengan AI",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 25),
              _buildDetectionBanner(prov),
              const SizedBox(height: 30),
              if (prov.userRole == "owner") _buildOwnerGrid(prov),
              if (prov.userRole == "parent") _buildParentDashboard(prov),
              if (prov.userRole == "guest") _buildGuestInfo(),
              const SizedBox(height: 30),
              if (prov.userRole != "guest" && prov.records.isNotEmpty) ...[
                const Text(
                  "Aktivitas Terakhir",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...prov.records
                    .take(3)
                    .map((r) => _buildMiniHistoryCard(r))
                    .toList(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPER BAWAAN (TIDAK DIUBAH DESAINNYA) ---
  Widget _buildOwnerGrid(HomeProvider prov) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Ringkasan Data", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildSmallStatCard("Total Bayi", prov.babies.length.toString(), Icons.child_care, Colors.blue),
            _buildSmallStatCard("Terekam", prov.dailyStats['total']?.toString() ?? "0", Icons.mic, Colors.orange),
          ],
        ),
        const SizedBox(height: 25),
        const Text("Menu Cepat", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildActionTile("Kelola Akun Orang Tua", Icons.person_add, Colors.purple, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ManageParentsScreen()))),
        _buildActionTile("Daftarkan Bayi Baru", Icons.add_to_photos, Colors.green, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AddBabyScreen()))),
      ],
    );
  }

  Widget _buildParentDashboard(HomeProvider prov) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Statistik Bayi Anda", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statItem("Total Menangis", prov.dailyStats['total']?.toString() ?? "0"),
              const VerticalDivider(),
              _statItem("Paling Sering", prov.dailyStats['most_frequent'] ?? "-"),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text("Profil Anak", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...prov.babies.map((b) => ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          leading: const Icon(Icons.face, color: Colors.orange),
          title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text("Status: Terpantau"),
        )).toList(),
      ],
    );
  }

  Widget _buildGuestInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(24)),
      child: const Column(
        children: [
          Icon(Icons.auto_awesome, color: Colors.brown, size: 40),
          SizedBox(height: 12),
          Text("Selamat Datang di BabyCry AI", style: TextStyle(fontWeight: FontWeight.bold)),
          Text("Gunakan tombol di atas untuk mencoba deteksi tangisan secara instan tanpa daftar.", textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildDetectionBanner(HomeProvider prov) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Deteksi Sekarang", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const Text("Analisis tangisan bayi dengan teknologi AI", style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => DetectionScreen(babyId: prov.babies.isNotEmpty ? prov.babies[0].id : 0))),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: primaryColor),
            child: const Text("Mulai Rekam Suara"),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ])
        ],
      ),
    );
  }

  Widget _buildActionTile(String title, IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, size: 18),
      ),
    );
  }

  Widget _statItem(String label, String val) {
    return Column(children: [Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey))]);
  }

  Widget _buildMiniHistoryCard(dynamic r) {
    return Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(title: Text(r.categoryName), subtitle: Text(r.createdAt), dense: true));
  }

  void _showGuestWarning() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Silakan Login sebagai Orang Tua/Owner untuk akses riwayat.")));
  }
}