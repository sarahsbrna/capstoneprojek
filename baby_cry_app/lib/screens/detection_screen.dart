import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/home_provider.dart';

class DetectionScreen extends StatefulWidget {
  final int babyId; // Untuk Guest, nilai ini bisa 0
  const DetectionScreen({Key? key, required this.babyId}) : super(key: key);

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  bool _isProcessing = false;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  // Memulai Perekaman
  void _startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        // Nama file unik berdasarkan waktu
        final path = '${dir.path}/cry_test_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _recorder.start(const RecordConfig(), path: path);
        setState(() => _isRecording = true);
      } else {
        _showSnackbar("Izin mikrofon ditolak.");
      }
    } catch (e) {
      debugPrint("Mic Error: $e");
    }
  }

  // Berhenti merekam dan kirim ke AI Laravel
  void _stopAndUpload() async {
    final path = await _recorder.stop();
    setState(() {
      _isRecording = false;
      _isProcessing = true;
    });

    if (path != null) {
      try {
        final prov = Provider.of<HomeProvider>(context, listen: false);
        
        // 1. Kirim file audio ke API Laravel
        // Jika Guest, babyId akan bernilai 0
        final result = await ApiService().detectCry(path, widget.babyId);
        
        // 2. Refresh riwayat di Dashboard (HANYA jika bukan Guest)
        if (prov.userRole != "guest" && mounted) {
          await prov.fetchAllData();
        }

        // 3. Tampilkan Hasil Deteksi & Rekomendasi
        if (mounted) _showResult(result);

      } catch (e) {
        _showSnackbar("Gagal menganalisis: ${e.toString()}");
      } finally {
        if (mounted) setState(() => _isProcessing = false);
      }
    }
  }

  // Tampilkan Hasil (Kategori & Rekomendasi dari Database)
  void _showResult(Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Text("Hasil Deteksi AI", style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
            
            // Kategori (Misal: Lapar, Sakit, dll)
            Text(
              data['category'] ?? "Tidak Terdeteksi", 
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFD6A38B))
            ),
            
            // Akurasi (%)
            Text(
              "Tingkat Keyakinan: ${data['confidence'] ?? '0'}%", 
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey)
            ),
            
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft, 
              child: Text("Rekomendasi Tindakan:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
            ),
            const SizedBox(height: 8),
            
            // Rekomendasi dari tabel 'recommendations' di Laravel
            Text(
              data['recommendation'] ?? "Cobalah untuk memeriksa kenyamanan bayi atau memberikan susu.",
              textAlign: TextAlign.left,
              style: const TextStyle(height: 1.5, fontSize: 15, color: Color(0xFF4A4A4A)),
            ),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD6A38B),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text("Tutup", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F2),
      appBar: AppBar(
        title: const Text("Deteksi Mikrofon", style: TextStyle(fontWeight: FontWeight.bold)), 
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isProcessing) ...[
              const CircularProgressIndicator(color: Color(0xFFD6A38B)),
              const SizedBox(height: 24),
              const Text("AI sedang menganalisis suara...", style: TextStyle(color: Colors.grey, fontSize: 16)),
            ] else ...[
              // Visual Ikon saat Merekam
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: EdgeInsets.all(_isRecording ? 50 : 40),
                decoration: BoxDecoration(
                  color: _isRecording ? Colors.red.withOpacity(0.1) : const Color(0xFFD6A38B).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isRecording ? Icons.settings_voice : Icons.mic_none_rounded, 
                  size: 100, 
                  color: _isRecording ? Colors.red : const Color(0xFFD6A38B)
                ),
              ),
              const SizedBox(height: 30),
              Text(
                _isRecording ? "Mendengarkan Tangisan..." : "Siap Mendeteksi",
                style: TextStyle(
                  fontSize: 20, 
                  fontWeight: FontWeight.bold, 
                  color: _isRecording ? Colors.red : Colors.black87
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Tahan tombol di bawah untuk mulai merekam",
                style: TextStyle(color: Colors.grey),
              ),
            ],
            
            const SizedBox(height: 80),
            
            // Tombol Perekam (GestureDetector untuk Tahan & Lepas)
            GestureDetector(
              onLongPressStart: (_) => _isProcessing ? null : _startRecording(),
              onLongPressEnd: (_) => _isProcessing ? null : _stopAndUpload(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.all(_isRecording ? 45 : 35),
                decoration: BoxDecoration(
                  color: const Color(0xFFD6A38B),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD6A38B).withOpacity(0.3), 
                      blurRadius: 20, 
                      spreadRadius: 5,
                      offset: const Offset(0, 10)
                    )
                  ]
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 42),
              ),
            ),
          ],
        ),
      ),
    );
  }
}