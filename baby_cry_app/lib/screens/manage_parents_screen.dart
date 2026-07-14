import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ManageParentsScreen extends StatefulWidget {
  const ManageParentsScreen({Key? key}) : super(key: key);

  @override
  State<ManageParentsScreen> createState() => _ManageParentsScreenState();
}

class _ManageParentsScreenState extends State<ManageParentsScreen> {
  // State Data
  List<Map<String, dynamic>> _parents = [];
  bool _isFetching = true;
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Controller Form
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Warna Tema
  final Color bgColor = const Color(0xFFF7F5F2);
  final Color primaryColor = const Color(0xFFD6A38B);
  final Color textDark = const Color(0xFF2D2D2D);

  @override
  void initState() {
    super.initState();
    _loadParents();
  }

  // 1. FUNGSI READ (Ambil Data)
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

  // 2. FUNGSI DELETE (Hapus Data)
  void _deleteParent(int id, String nama) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Akun"),
        content: Text("Yakin ingin menghapus akun $nama? Data bayi terkait juga akan terhapus."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ApiService().deleteParentAccount(id);
                _showSnackbar("Akun $nama berhasil dihapus");
                _loadParents();
              } catch (e) {
                _showSnackbar(e.toString());
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 3. FUNGSI SAVE (Create atau Update)
  void _handleSave({int? id}) async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      _showSnackbar("Nama dan Email wajib diisi!");
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (id == null) {
        // PROSES TAMBAH BARU
        await ApiService().createParentAccount(
          _nameController.text, 
          _emailController.text, 
          _passwordController.text
        );
        _showSnackbar("Akun berhasil didaftarkan");
      } else {
        // PROSES UPDATE
        await ApiService().updateParentAccount(
          id, 
          _nameController.text, 
          _emailController.text,
          password: _passwordController.text.isNotEmpty ? _passwordController.text : null
        );
        _showSnackbar("Data berhasil diperbarui");
      }
      
      if (mounted) {
        Navigator.pop(context); // Tutup form
        _loadParents(); // Refresh list
      }
    } catch (e) {
      _showSnackbar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
        backgroundColor: Colors.transparent, elevation: 0, centerTitle: true, foregroundColor: textDark,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormSheet(),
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

  // --- WIDGET KOMPONEN ---

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("Belum ada data orang tua", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildParentCard(Map<String, dynamic> parent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: primaryColor.withOpacity(0.1),
          child: Icon(Icons.person, color: primaryColor),
        ),
        title: Text(parent['nama'] ?? "Tanpa Nama", style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(parent['email'] ?? "-"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
              onPressed: () => _showFormSheet(parent: parent),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
              onPressed: () => _deleteParent(parent['id'], parent['nama']),
            ),
          ],
        ),
      ),
    );
  }

  // MODAL FORM (REUSABLE UNTUK TAMBAH & EDIT)
  void _showFormSheet({Map<String, dynamic>? parent}) {
    bool isEdit = parent != null;
    if (isEdit) {
      _nameController.text = parent['nama'];
      _emailController.text = parent['email'];
      _passwordController.clear();
    } else {
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(color: bgColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 24),
              Text(isEdit ? "Edit Profil Orang Tua" : "Daftarkan Orang Tua Baru", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 25),
              
              _buildTextField(controller: _nameController, hint: "Nama Lengkap", icon: Icons.person_outline),
              const SizedBox(height: 16),
              _buildTextField(controller: _emailController, hint: "Email", icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              
              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: isEdit ? "Ganti Password (Kosongkan jika tidak)" : "Password Akun",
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
                  onPressed: _isLoading ? null : () => _handleSave(id: parent?['id']),
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : Text(isEdit ? "Perbarui Data" : "Simpan Akun", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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