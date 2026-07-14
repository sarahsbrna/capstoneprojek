import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/baby_model.dart';
import '../models/cry_record_model.dart';

class HomeProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Data Utama Pengguna
  int? _userId;          // <--- PENTING: Untuk mengatasi error 'user field id is required'
  String _userName = "";
  String _userRole = "";
  
  // Data Konten
  List<Baby> _babies = [];
  List<CryRecord> _records = [];
  bool _isLoading = false;

  // Data Statistik
  Map<String, dynamic> _dailyStats = {};
  Map<String, dynamic> _realStats = {
    'total': 0,
    'classification': {},
    'parent_leaderboard': [],
    'hourly_trend': {},
  };
  String _selectedPeriod = "day";

  // --- Getters (Agar bisa diakses oleh UI/Screen) ---
  int? get userId => _userId;
  String get userName => _userName;
  String get userRole => _userRole;
  List<Baby> get babies => _babies;
  List<CryRecord> get records => _records;
  Map<String, dynamic> get dailyStats => _dailyStats;
  Map<String, dynamic> get realStats => _realStats;
  String get selectedPeriod => _selectedPeriod;
  bool get isLoading => _isLoading;

  /// 1. FUNGSI UTAMA: Mengambil semua data setelah Login
  Future<void> fetchAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Ambil Profil dari Laravel
      final profile = await _apiService.getUserProfile();

      // SIMPAN ID: Pastikan key 'id' sesuai dengan response JSON dari Laravel Anda
      _userId = profile['id']; 
      
      // Normalisasi Role
      _userRole = profile['role']?.toString().toLowerCase().trim() ?? "parent";

      // Logika Penamaan / Sapaan
      if (_userRole == "owner") {
        _userName = "Owner"; 
      } else if (_userRole == "parent") {
        _userName = profile['nama'] ?? "Orang Tua"; 
      } else {
        _userName = "Guest";
      }

      debugPrint("SYNC BERHASIL: ID=$_userId, Nama=$_userName, Role=$_userRole");

      // Jika bukan Guest, ambil data tambahan dari database
      if (_userRole != "guest") {
        // Ambil data bayi dan riwayat tangisan
        _babies = await _apiService.getBabies();
        _records = await _apiService.getCryRecords();

        // Ambil ringkasan statistik harian
        try {
          _dailyStats = await _apiService.getDailyStats();
        } catch (e) {
          debugPrint("Gagal mengambil daily stats: $e");
          _dailyStats = {}; 
        }
      }
    } catch (e) {
      debugPrint("Error Utama HomeProvider: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 2. FUNGSI STATISTIK LANJUTAN: Untuk StatisticsScreen
  Future<void> fetchStatistics(String period) async {
    _selectedPeriod = period;
    _isLoading = true;
    notifyListeners();

    try {
      // Panggil API Laravel: /api/statistics?period=...
      _realStats = await _apiService.getAdvancedStats(period);
    } catch (e) {
      debugPrint("Error Stats Lanjutan: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 3. MODE TAMU: Jika user memilih 'Mulai sebagai Tamu'
  void setGuestMode() {
    _userId = 0; // ID 0 menandakan tamu anonim
    _userRole = "guest";
    _userName = "Guest";
    _babies = [];
    _records = [];
    _dailyStats = {};
    _realStats = {
      'total': 0,
      'classification': {},
      'parent_leaderboard': [],
      'hourly_trend': {},
    };
    notifyListeners();
  }

  /// 4. LOGOUT: Bersihkan semua data dari memori HP
  void clearData() {
    _userId = null;
    _userName = "";
    _userRole = "";
    _babies = [];
    _records = [];
    _dailyStats = {};
    _realStats = {
      'total': 0,
      'classification': {},
      'parent_leaderboard': [],
      'hourly_trend': {},
    };
    notifyListeners();
  }
}