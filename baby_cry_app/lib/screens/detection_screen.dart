import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/home_provider.dart';
import '../models/baby_model.dart';
import 'detection_result_screen.dart';

class DetectionScreen extends StatefulWidget {
  final int babyId;
  const DetectionScreen({Key? key, required this.babyId}) : super(key: key);

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  bool _isAnalyzing = false;
  int? _selectedBabyId;

  final Color primaryColor = const Color(0xFFD6A38B);
  final Color bgColor = const Color(0xFFF7F5F2);

  @override
  void initState() {
    super.initState();
    _selectedBabyId = widget.babyId != 0 ? widget.babyId : null;
  }

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  void _startRecording() async {
    final prov = Provider.of<HomeProvider>(context, listen: false);

    // Validasi: Jika bukan Guest, wajib pilih bayi
    if (prov.userRole != "guest" && _selectedBabyId == null) {
      _showSnackbar("Silakan pilih bayi terlebih dahulu.");
      return;
    }

    try {
      if (await _recorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();

        // 1. Ganti m4a menjadi wav agar terbaca oleh Python tanpa FFmpeg
        final path =
            '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.wav';

        // 2. Gunakan konfigurasi WAV (16kHz, Mono)
        const recordConfig = RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        );

        // 3. Gunakan _recorder (sesuai nama asli variabel di state Anda)
        await _recorder.start(recordConfig, path: path);

        setState(() => _isRecording = true);
      }
    } catch (e) {
      debugPrint("Mic Error: $e");
    }
  }

  void _stopAndAnalyze() async {
    final path = await _recorder.stop();
    final prov = Provider.of<HomeProvider>(context, listen: false);

    setState(() {
      _isRecording = false;
      _isAnalyzing = true;
    });

    if (path != null) {
      try {
        // Tentukan nama bayi untuk visualisasi halaman hasil
        String bName = "Tamu";
        if (prov.userRole != "guest" && _selectedBabyId != null) {
          try {
            bName = prov.babies.firstWhere((b) => b.id == _selectedBabyId).name;
          } catch (e) {
            bName = "Anak Anda";
          }
        }

        // PANGGIL API SERVICE dengan parameter lengkap: path, babyId, userId
        final result = await ApiService().detectCry(
          path,
          _selectedBabyId ?? 0,
          prov.userId ?? 0,
        );

        if (mounted) {
          // Segarkan data dashboard jika yang mendeteksi bukan Guest
          if (prov.userRole != "guest") {
            await prov.fetchAllData();
          }

          // Navigasi ke halaman hasil dengan mengirimkan data dinamis dari Laravel
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetectionResultScreen(
                result: result,
                babyName: bName,
                userRole: prov.userRole,
              ),
            ),
          );
        }
      } catch (e) {
        _showSnackbar("Gagal menganalisis: $e");
      } finally {
        if (mounted) setState(() => _isAnalyzing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<HomeProvider>(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          "Deteksi AI",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (prov.userRole != "guest") ...[
              const Text(
                "Deteksi Untuk:",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 10),
              _buildBabySelector(prov.babies),
              const SizedBox(height: 50),
            ],

            _isAnalyzing
                ? const CircularProgressIndicator()
                : _buildMicVisualizer(),

            const SizedBox(height: 30),
            Text(
              _isRecording
                  ? "Mendengarkan..."
                  : (_isAnalyzing
                        ? "Menganalisis Suara..."
                        : "Siap Mendeteksi"),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _isRecording ? Colors.red : Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Tahan tombol mikrofon di bawah untuk mulai merekam.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),

            const SizedBox(height: 80),
            _buildRecordButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildBabySelector(List<Baby> babies) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<int>(
        value: _selectedBabyId,
        hint: const Text("Pilih Nama Bayi", style: TextStyle(fontSize: 14)),
        underline: const SizedBox(),
        items: babies
            .map((b) => DropdownMenuItem(value: b.id, child: Text(b.name)))
            .toList(),
        onChanged: (val) => setState(() => _selectedBabyId = val),
      ),
    );
  }

  Widget _buildMicVisualizer() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.all(_isRecording ? 50 : 40),
      decoration: BoxDecoration(
        color: _isRecording
            ? Colors.red.withOpacity(0.1)
            : primaryColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        _isRecording ? Icons.settings_voice_rounded : Icons.mic_none_rounded,
        size: 80,
        color: _isRecording ? Colors.red : primaryColor,
      ),
    );
  }

  Widget _buildRecordButton() {
    return GestureDetector(
      onLongPressStart: (_) => _isAnalyzing ? null : _startRecording(),
      onLongPressEnd: (_) => _isAnalyzing ? null : _stopAndAnalyze(),
      child: Container(
        padding: const EdgeInsets.all(35),
        decoration: BoxDecoration(
          color: primaryColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Icon(Icons.mic, color: Colors.white, size: 40),
      ),
    );
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
