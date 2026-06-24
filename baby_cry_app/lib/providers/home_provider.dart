import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/baby_model.dart';
import '../models/cry_record_model.dart';

class HomeProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  String _userName = "";
  String _userRole = "";
  List<Baby> _babies = [];
  List<CryRecord> _records = [];

  // KODE BARU: Untuk menampung data statistik (Jumlah tangisan & jenisnya)
  Map<String, dynamic> _dailyStats = {};

  bool _isLoading = false;

  // Getters
  String get userName => _userName;
  String get userRole => _userRole;
  List<Baby> get babies => _babies;
  List<CryRecord> get records => _records;
  Map<String, dynamic> get dailyStats => _dailyStats; // Getter baru
  bool get isLoading => _isLoading;

  Future<void> fetchAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final profile = await _apiService.getUserProfile();

      // 1. Normalisasi Role
      _userRole = profile['role']?.toString().toLowerCase().trim() ?? "parent";

      // 2. KODE BARU: Logika Sapaan Dinamis sesuai permintaan Anda
      if (_userRole == "owner") {
        _userName = "Owner"; // Jika owner, paksa sapaan jadi "Halo, Owner"
      } else if (_userRole == "parent") {
        _userName =
            profile['nama'] ?? "Orang Tua"; // Jika parent, ambil nama dari DB
      } else {
        _userName = "Guest";
      }

      debugPrint("DATABASE SYNC: Nama = $_userName, Role = $_userRole");

      if (_userRole != "guest") {
        // Ambil data dasar
        _babies = await _apiService.getBabies();
        _records = await _apiService.getCryRecords();

        // 3. KODE BARU: Ambil statistik tangisan harian
        // Di Laravel, buat endpoint /api/daily-stats
        try {
          _dailyStats = await _apiService.getDailyStats();
        } catch (e) {
          debugPrint("Gagal mengambil statistik: $e");
          _dailyStats = {}; // Set kosong jika gagal
        }
      }
    } catch (e) {
      debugPrint("Error HomeProvider: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Di dalam HomeProvider, update variabel stats
  Map<String, dynamic> _realStats = {
    'total': 0,
    'classification': {},
    'parent_leaderboard': [], // Tambahan untuk Owner
    'hourly_trend': {}, // Tambahan: Jam ramai tangisan
  };
  String _selectedPeriod = "day"; // day, week, month

  Map<String, dynamic> get realStats => _realStats;
  String get selectedPeriod => _selectedPeriod;

  Future<void> fetchStatistics(String period) async {
    _selectedPeriod = period;
    _isLoading = true;
    notifyListeners();

    try {
      // Panggil API Laravel: /api/statistics?period=week
      _realStats = await _apiService.getAdvancedStats(period);
    } catch (e) {
      debugPrint("Error Stats: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setGuestMode() {
    _userRole = "guest";
    _userName = "Guest";
    _babies = [];
    _records = [];
    _dailyStats = {}; // Pastikan statistik kosong untuk guest
    notifyListeners();
  }

  // KODE BARU: Fungsi untuk membersihkan data saat Logout
  void clearData() {
    _userName = "";
    _userRole = "";
    _babies = [];
    _records = [];
    _dailyStats = {};
    notifyListeners();
  }
}
