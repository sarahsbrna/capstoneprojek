import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ManageParentsScreen extends StatefulWidget {
  const ManageParentsScreen({Key? key}) : super(key: key);

  @override
  State<ManageParentsScreen> createState() => _ManageParentsScreenState();
}

class _ManageParentsScreenState extends State<ManageParentsScreen> {
  // Data State
  List<Map<String, dynamic>> _parents = [];
  bool _isFetching = true;
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Controller Form
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Warna Tema Konsisten
  final Color bgColor = const Color(0xFFF7F5F2);
  final Color primaryColor = const Color(0xFFD6A38B);
  final Color textDark = const Color(0xFF2D2D2D);

  @override
  void initState() {
    super.initState();
    _loadParents();
  }

  // 1. Fungsi Mengambil Data Orang Tua dari Database
  Future<void> _loadParents() async {
    setState(() => _isFetching = true);
    try {
      final data = await ApiService().getParentUsers();
      setState(() => _parents = data);
    } catch (e) {
      _showSnackbar("Gagal memuat data: ${e.toString()}");
    } finally {
      setState(() => _isFetching = false);
    }
  }

  // 2. Fungsi Membuat Akun Baru
  void _createAccount() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackbar("Semua data wajib diisi!");
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ApiService().createParentAccount(
        _nameController.text,
        _emailController.text,
        _passwordController.text,
      );
      
      if (mounted) {
        Navigator.pop(context); // Tutup BottomSheet
        _showSnackbar("Akun ${_nameController.text} berhasil dibuat!");
        _clearForm();
        _loadParents(); // Refresh daftar
      }
    } catch (e) {
      _showSnackbar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Kelola Orang Tua", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: textDark,
      ),
      // Tombol Tambah Mengambang
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddParentSheet(),
        backgroundColor: primaryColor,
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: const Text("Tambah Data", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isFetching
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadParents,
              child: _parents.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(24),
                      itemCount: _parents.length,
                      itemBuilder: (context, index) {
                        final parent = _parents[index];
                        return _buildParentCard(parent);
                      },
                    ),
            ),
    );
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text("Belum ada data orang tua", style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildParentCard(Map<String, dynamic> parent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: primaryColor.withOpacity(0.1),
            child: Icon(Icons.person, color: primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  parent['nama'] ?? "Tanpa Nama",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  parent['email'] ?? "-",
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ],
      ),
    );
  }

  // MODAL BOTTOM SHEET UNTUK TAMBAH DATA
  void _showAddParentSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder( // Agar obscure password bekerja di dalam modal
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(color: bgColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 24),
              const Text("Tambah Akun Orang Tua", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              
              _buildTextField(controller: _nameController, hint: "Nama Lengkap", icon: Icons.person_outline),
              const SizedBox(height: 16),
              _buildTextField(controller: _emailController, hint: "Alamat Email", icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              
              // TextField Password khusus dengan toggle obscure
              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: "Password Default",
                    prefixIcon: Icon(Icons.lock_outline, color: primaryColor),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                      onPressed: () => setModalState(() => _obscurePassword = !_obscurePassword),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createAccount,
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text("Simpan Data", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hint, required IconData icon, TextInputType keyboardType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: primaryColor),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}