import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../providers/home_provider.dart';
import '../models/baby_model.dart';

class AddBabyScreen extends StatefulWidget {
  const AddBabyScreen({Key? key}) : super(key: key);

  @override
  State<AddBabyScreen> createState() => _AddBabyScreenState();
}

class _AddBabyScreenState extends State<AddBabyScreen> {
  // State Data
  List<Map<String, dynamic>> _parents = [];
  bool _isFetching = true;
  bool _isLoading = false;

  // Controller & State Form
  final _nameController = TextEditingController();
  String _selectedGender = "Laki-laki";
  DateTime _selectedDate = DateTime.now();
  int? _selectedParentId;

  // Warna Tema
  final Color bgColor = const Color(0xFFF7F5F2);
  final Color primaryColor = const Color(0xFFD6A38B);
  final Color textDark = const Color(0xFF2D2D2D);

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // 1. FUNGSI LOAD DATA (Bayi & List Orang Tua)
  Future<void> _loadInitialData() async {
    setState(() => _isFetching = true);
    try {
      final prov = Provider.of<HomeProvider>(context, listen: false);
      await prov.fetchAllData(); // Refresh list bayi dari DB lewat Provider
      
      final parentData = await ApiService().getParentUsers(); // Ambil list orang tua untuk dropdown
      setState(() => _parents = parentData);
    } catch (e) {
      debugPrint("Error Load Data: $e");
    } finally {
      setState(() => _isFetching = false);
    }
  }

  // 2. FUNGSI HAPUS BAYI
  void _deleteBaby(int id, String nama) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Bayi"),
        content: Text("Yakin ingin menghapus data $nama? Tindakan ini tidak bisa dibatalkan."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ApiService().deleteBaby(id);
                _showSnackbar("Data $nama berhasil dihapus");
                _loadInitialData();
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

  // 3. FUNGSI SIMPAN (Create & Update)
  void _handleSave({int? id}) async {
    if (_selectedParentId == null || _nameController.text.isEmpty) {
      _showSnackbar("Harap lengkapi nama dan pilih orang tua!");
      return;
    }

    setState(() => _isLoading = true);
    try {
      String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

      if (id == null) {
        // PROSES CREATE
        await ApiService().addBabyForParent(_nameController.text, _selectedGender, formattedDate, _selectedParentId!);
        _showSnackbar("Bayi berhasil didaftarkan");
      } else {
        // PROSES UPDATE
        await ApiService().updateBaby(id, _nameController.text, _selectedGender, formattedDate, _selectedParentId!);
        _showSnackbar("Data bayi berhasil diperbarui");
      }

      if (mounted) {
        Navigator.pop(context); // Tutup BottomSheet
        _loadInitialData(); // Refresh list utama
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
    final prov = Provider.of<HomeProvider>(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Manajemen Bayi", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent, elevation: 0, centerTitle: true, foregroundColor: textDark,
      ),
      // Tombol Tambah Mengambang
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBabyFormSheet(),
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text("Daftar Bayi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isFetching
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadInitialData,
              child: prov.babies.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(24),
                      itemCount: prov.babies.length,
                      itemBuilder: (context, index) {
                        final baby = prov.babies[index];
                        return _buildBabyCard(baby);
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
          Icon(Icons.child_care_rounded, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text("Belum ada bayi terdaftar di sistem", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildBabyCard(Baby baby) {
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
          child: Icon(Icons.face, color: primaryColor),
        ),
        title: Text(baby.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(baby.gender ?? "Laki-laki"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
              onPressed: () => _showBabyFormSheet(baby: baby),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
              onPressed: () => _deleteBaby(baby.id, baby.name),
            ),
          ],
        ),
      ),
    );
  }

  // --- MODAL FORM (REUSABLE UNTUK TAMBAH & EDIT) ---
  void _showBabyFormSheet({Baby? baby}) {
    bool isEdit = baby != null;
    
    if (isEdit) {
      _nameController.text = baby.name;
      _selectedGender = baby.gender ?? "Laki-laki";
      _selectedParentId = baby.userId; // Mengisi otomatis orang tua yang sudah ada
      if (baby.dob != null) _selectedDate = DateTime.parse(baby.dob!);
    } else {
      _nameController.clear();
      _selectedGender = "Laki-laki";
      _selectedDate = DateTime.now();
      _selectedParentId = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder( // StatefulBuilder agar UI Modal ter-update saat dropdown/tgl berubah
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(color: bgColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 24),
              Text(isEdit ? "Edit Data Anak" : "Pendaftaran Bayi Baru", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 25),

              // 1. DROPDOWN ORANG TUA
              _buildInputLabel("Hubungkan ke Akun Orang Tua"),
              _buildCardWrapper(
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  value: _selectedParentId,
                  hint: const Text("Pilih Nama Orang Tua", style: TextStyle(fontSize: 14)),
                  items: _parents.map((p) => DropdownMenuItem<int>(
                    value: p['id'], child: Text(p['nama'] ?? "User")
                  )).toList(),
                  onChanged: (val) {
                    setModalState(() => _selectedParentId = val);
                    setState(() => _selectedParentId = val);
                  },
                  decoration: const InputDecoration(border: InputBorder.none, prefixIcon: Icon(Icons.person_search_outlined)),
                ),
              ),
              const SizedBox(height: 16),

              // 2. NAMA BAYI
              _buildInputLabel("Nama Bayi"),
              _buildCardWrapper(
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(hintText: "Nama Lengkap", prefixIcon: Icon(Icons.child_care, color: primaryColor), border: InputBorder.none),
                ),
              ),
              const SizedBox(height: 16),

              // 3. GENDER & TANGGAL LAHIR
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputLabel("Gender"),
                        _buildCardWrapper(
                          child: DropdownButtonFormField<String>(
                            value: _selectedGender,
                            items: ["Laki-laki", "Perempuan"].map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
                            onChanged: (val) => setModalState(() => _selectedGender = val!),
                            decoration: const InputDecoration(border: InputBorder.none, prefixIcon: Icon(Icons.wc)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputLabel("Tgl Lahir"),
                        _buildCardWrapper(
                          child: ListTile(
                            onTap: () async {
                              final picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime.now());
                              if (picked != null) setModalState(() => _selectedDate = picked);
                            },
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                            title: Text(DateFormat('dd/MM/yy').format(_selectedDate), style: const TextStyle(fontSize: 13)),
                            leading: Icon(Icons.calendar_month, color: primaryColor, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () => _handleSave(id: baby?.id),
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : Text(isEdit ? "Perbarui Data" : "Simpan Pendaftaran", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(padding: const EdgeInsets.only(left: 4, bottom: 6), child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)));
  }

  Widget _buildCardWrapper({required Widget child}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: child,
    );
  }
}