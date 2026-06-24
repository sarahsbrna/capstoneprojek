import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../providers/home_provider.dart';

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

  // Controller & Form State
  final _nameController = TextEditingController();
  String _selectedGender = "Laki-laki";
  DateTime _selectedDate = DateTime.now();
  int? _selectedParentId;

  // Tema Warna
  final Color bgColor = const Color(0xFFF7F5F2);
  final Color primaryColor = const Color(0xFFD6A38B);
  final Color textDark = const Color(0xFF2D2D2D);

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // Memuat daftar bayi dan daftar orang tua sekaligus
  Future<void> _loadInitialData() async {
    setState(() => _isFetching = true);
    try {
      final prov = Provider.of<HomeProvider>(context, listen: false);
      await prov.fetchAllData(); // Refresh list bayi di provider
      
      final parentData = await ApiService().getParentUsers();
      setState(() => _parents = parentData);
    } catch (e) {
      debugPrint("Error Load Data: $e");
    } finally {
      setState(() => _isFetching = false);
    }
  }

  // Fungsi Simpan Bayi
  void _saveBaby() async {
    if (_selectedParentId == null || _nameController.text.isEmpty) {
      _showSnackbar("Harap lengkapi semua data!");
      return;
    }

    setState(() => _isLoading = true);
    try {
      String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

      await ApiService().addBabyForParent(
        _nameController.text,
        _selectedGender,
        formattedDate,
        _selectedParentId!,
      );

      if (mounted) {
        Navigator.pop(context); // Tutup BottomSheet
        _showSnackbar("Bayi ${_nameController.text} berhasil didaftarkan!");
        _nameController.clear();
        _loadInitialData(); // Refresh list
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
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: textDark,
      ),
      // Tombol Tambah Bayi Baru
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBabySheet(),
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text("Registrasi Bayi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                        return _buildBabyCard(baby.name, baby.gender ?? "Laki-laki");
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
          Icon(Icons.child_care_rounded, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text("Belum ada data bayi terdaftar", style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildBabyCard(String name, String gender) {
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
            child: Icon(gender == "Laki-laki" ? Icons.face : Icons.face_3, color: primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Text("Status: Terhubung dengan Orang Tua", style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.verified_user_rounded, color: Colors.blue, size: 20),
        ],
      ),
    );
  }

  // FORM MODAL UNTUK REGISTRASI BAYI
  void _showAddBabySheet() {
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
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 24),
              const Text("Registrasi Bayi Baru", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Text("Hubungkan bayi ke akun orang tua yang tepat.", style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 25),

              // 1. Pilih Orang Tua (Dropdown)
              _buildInputLabel("Pilih Orang Tua"),
              _buildCardWrapper(
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  hint: const Text("Pilih Nama Akun", style: TextStyle(fontSize: 14)),
                  items: _parents.map((p) => DropdownMenuItem<int>(
                    value: p['id'], 
                    child: Text(p['nama'] ?? "Tanpa Nama")
                  )).toList(),
                  onChanged: (val) => setState(() => _selectedParentId = val),
                  decoration: const InputDecoration(border: InputBorder.none, prefixIcon: Icon(Icons.person_search_outlined)),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Nama Bayi
              _buildInputLabel("Nama Bayi"),
              _buildCardWrapper(
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(hintText: "Nama Lengkap", prefixIcon: Icon(Icons.child_care, color: primaryColor), border: InputBorder.none),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Jenis Kelamin & Tanggal Lahir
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
                  onPressed: _isLoading ? null : _saveBaby,
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text("Daftarkan Sekarang", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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