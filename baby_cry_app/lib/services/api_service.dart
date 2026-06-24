import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/baby_model.dart';
import '../models/cry_record_model.dart';

class ApiService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  // Gunakan localhost untuk Chrome, atau 10.0.2.2 untuk Emulator Android
  final String baseUrl = "http://localhost:8000/api";

  ApiService() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          String? token = await _storage.read(key: 'token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  // ==========================================
  // 1. SISTEM AUTENTIKASI
  // ==========================================

  Future<Response> login(String email, String password) async {
    try {
      Response response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );
      if (response.statusCode == 200) {
        // Simpan token yang diberikan Laravel
        await _storage.write(key: 'token', value: response.data['token']);
      }
      return response;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Email atau password salah";
    }
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      Response res = await _dio.get('/user');

      // LOGIKA ANTISIPASI:
      // Jika Laravel mengirim { "user": { "nama": "..." } }
      if (res.data is Map && res.data.containsKey('user')) {
        return res.data['user'];
      }

      // Jika Laravel mengirim langsung { "nama": "..." }
      return res.data;
    } catch (e) {
      throw "Gagal mengambil profil user";
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } finally {
      await _storage.delete(key: 'token');
    }
  }

  // ==========================================
  // 2. FITUR KHUSUS OWNER (ADMIN)
  // ==========================================

  Future<Response> createParentAccount(
    String nama,
    String email,
    String password,
  ) async {
    try {
      return await _dio.post(
        '/users',
        data: {
          'nama': nama,
          'email': email,
          'password': password,
          'role': 'parent',
        },
      );
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal membuat akun orang tua";
    }
  }

  Future<List<Map<String, dynamic>>> getParentUsers() async {
    try {
      Response res = await _dio.get('/users-parents');
      return List<Map<String, dynamic>>.from(res.data);
    } catch (e) {
      throw "Gagal mengambil daftar orang tua";
    }
  }

  // lib/services/api_service.dart

  // ==========================================
  // 3. PENGAMBILAN DATA & STATISTIK (Update)
  // ==========================================

  // Fungsi baru untuk mengambil statistik mendalam berdasarkan periode
  Future<Map<String, dynamic>> getAdvancedStats(String period) async {
    try {
      // Mengirim parameter period (day/week/month) ke Laravel
      Response res = await _dio.get(
        '/statistics',
        queryParameters: {'period': period},
      );

      // Respon dari Laravel berupa:
      // { "total": 10, "classification": {...}, "per_parent": {...}, "per_baby": {...} }
      return res.data;
    } on DioException catch (e) {
      // Memberikan pesan error yang jelas jika server bermasalah
      throw e.response?.data['message'] ?? "Gagal memuat data statistik rill";
    }
  }
  // lib/services/api_service.dart

  // lib/services/api_service.dart

  Future<Response> addBabyForParent(
    String nama,
    String gender,
    String dob,
    int parentId,
  ) async {
    return await _dio.post(
      '/babies',
      data: {
        'nama': nama, // SESUAI KOLOM DB
        'gender': gender, // SESUAI KOLOM DB
        'date_of_birth': dob, // SESUAI KOLOM DB
        'user_id': parentId, // SESUAI KOLOM DB
      },
    );
  }

  // ==========================================
  // 3. PENGAMBILAN DATA & STATISTIK
  // ==========================================

  Future<List<Baby>> getBabies() async {
    try {
      Response res = await _dio.get('/babies');
      return (res.data as List).map((e) => Baby.fromJson(e)).toList();
    } catch (e) {
      throw "Gagal memuat daftar bayi";
    }
  }

  Future<List<CryRecord>> getCryRecords() async {
    try {
      Response res = await _dio.get('/cry-records');
      return (res.data as List).map((e) => CryRecord.fromJson(e)).toList();
    } catch (e) {
      throw "Gagal memuat riwayat tangisan";
    }
  }

  Future<Map<String, dynamic>> getDailyStats() async {
    try {
      Response res = await _dio.get('/daily-stats');
      return res.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal mengambil data statistik";
    }
  }

  // ==========================================
  // 4. FITUR TAMBAH & DETEKSI
  // ==========================================

  Future<Response> addBaby(String nama, String gender, String dob) async {
    try {
      return await _dio.post(
        '/babies',
        data: {'nama': nama, 'gender': gender, 'date_of_birth': dob},
      );
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal menambah data bayi";
    }
  }

  Future<Map<String, dynamic>> detectCry(String filePath, int babyId) async {
    try {
      FormData formData = FormData.fromMap({
        // Jika Guest (babyId=0), Laravel harus menghandle ini agar tidak error FK
        "baby_id": babyId == 0 ? null : babyId,
        "audio": await MultipartFile.fromFile(
          filePath,
          filename: "recording_${DateTime.now().millisecondsSinceEpoch}.m4a",
        ),
      });

      Response response = await _dio.post('/detect-cry', data: formData);
      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal menganalisis suara";
    }
  }
}
