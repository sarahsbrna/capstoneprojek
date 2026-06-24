import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import '../services/api_service.dart';
import 'role_selection_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Color primaryColor = const Color(0xFFD6A38B);
  final Color bgColor = const Color(0xFFF7F5F2);

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<HomeProvider>(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Pengaturan & Profil", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER PROFIL (Tampil untuk semua)
            _buildProfileCard(prov),
            
            const SizedBox(height: 32),

            // 2. BAGIAN AKUN (Hanya untuk yang LOGIN: Owner & Parent)
            if (prov.userRole != "guest") ...[
              _buildSectionTitle("Keamanan Akun"),
              _buildSettingTile(
                title: "Edit Profil",
                subtitle: "Ubah nama dan email Anda",
                icon: Icons.person_outline_rounded,
                onTap: () => _showEditProfileBottomSheet(context, prov),
              ),
              _buildSettingTile(
                title: "Ganti Kata Sandi",
                subtitle: "Perbarui password secara berkala",
                icon: Icons.lock_reset_rounded,
                onTap: () => _showChangePasswordBottomSheet(context),
              ),
              const SizedBox(height: 24),
            ],

            // 3. DAFTAR ANAK (KHUSUS PARENT)
            if (prov.userRole == "parent") ...[
              _buildSectionTitle("Anak Terdaftar"),
              if (prov.babies.isEmpty)
                _buildEmptyInfo("Belum ada data bayi yang terhubung.")
              else
                ...prov.babies.map((baby) => _buildBabyTile(baby.name)).toList(),
              const SizedBox(height: 24),
            ],

            // 4. INFORMASI APLIKASI
            _buildSectionTitle("Bantuan"),
            _buildSettingTile(
              title: "Kebijakan Privasi",
              subtitle: "Bagaimana kami menjaga data Anda",
              icon: Icons.privacy_tip_outlined,
              onTap: () {},
            ),
            _buildSettingTile(
              title: "Hubungi Admin",
              subtitle: "Butuh bantuan lebih lanjut?",
              icon: Icons.support_agent_rounded,
              onTap: () {},
            ),

            const SizedBox(height: 40),

            // 5. TOMBOL LOGOUT (Merah Mencolok)
            _buildLogoutButton(context, prov),
            
            const SizedBox(height: 20),
            const Center(
              child: Text("Baby Cry Detection AI v1.0.0", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildProfileCard(HomeProvider prov) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: primaryColor.withOpacity(0.1),
            child: Icon(Icons.person, size: 40, color: primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(prov.userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: prov.userRole == "owner" ? Colors.blue.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    prov.userRole.toUpperCase(),
                    style: TextStyle(color: prov.userRole == "owner" ? Colors.blue : Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey)),
    );
  }

  Widget _buildSettingTile({required String title, required String subtitle, required IconData icon, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      ),
    );
  }

  Widget _buildBabyTile(String name) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          const Icon(Icons.child_care, color: Colors.orange, size: 20),
          const SizedBox(width: 12),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          const Icon(Icons.verified, color: Colors.blue, size: 16),
        ],
      ),
    );
  }

  Widget _buildEmptyInfo(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.grey.withOpacity(0.05), borderRadius: BorderRadius.circular(16)),
      child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic)),
    );
  }

  Widget _buildLogoutButton(BuildContext context, HomeProvider prov) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _confirmLogout(context, prov),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.red,
          elevation: 0,
          side: const BorderSide(color: Colors.red),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Text("Keluar Akun", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  // --- LOGIC FUNCTIONS ---

  void _confirmLogout(BuildContext context, HomeProvider prov) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Anda yakin ingin keluar?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              await ApiService().logout();
              prov.clearData();
              if (mounted) {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => const RoleSelectionScreen()), (r) => false);
              }
            },
            child: const Text("Keluar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showEditProfileBottomSheet(BuildContext context, HomeProvider prov) {
    final nameCont = TextEditingController(text: prov.userName);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Edit Profil", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: nameCont, decoration: const InputDecoration(labelText: "Nama Lengkap", border: OutlineInputBorder())),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context), 
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                child: const Text("Simpan Perubahan", style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Ganti Kata Sandi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const TextField(obscureText: true, decoration: InputDecoration(labelText: "Password Lama", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            const TextField(obscureText: true, decoration: InputDecoration(labelText: "Password Baru", border: OutlineInputBorder())),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                child: const Text("Update Password", style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}