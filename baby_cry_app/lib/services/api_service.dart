import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/baby_model.dart';
import '../models/cry_record_model.dart';

class ApiService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  // URL API (Gunakan Ngrok atau IP Lokal)
  final String baseUrl = "https://babycry-production-4eaf.up.railway.app/api";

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
        await _storage.write(key: 'token', value: response.data['token']);
      }
      return response;
    } on DioException catch (e) {
      // SEMENTARA: Cetak error asli dari server di terminal debug VS Code Anda
      print(
        "❌ DETAIL ERROR LOGIN DARI SERVER: ${e.response?.statusCode} - ${e.response?.data}",
      );

      // Tampilkan error asli di layar HP agar tidak tersamarkan
      throw e.response?.data['message'] ??
          "Server Error: ${e.response?.statusCode}";
    }
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      Response res = await _dio.get('/user');
      if (res.data is Map && res.data.containsKey('user')) {
        return res.data['user'];
      }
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

  Future<Response> updateParentAccount(
    int id,
    String nama,
    String email, {
    String? password,
  }) async {
    try {
      Map<String, dynamic> data = {'nama': nama, 'email': email};
      if (password != null && password.isNotEmpty) {
        data['password'] = password;
      }
      return await _dio.put('/users/$id', data: data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal memperbarui akun";
    }
  }

  Future<Response> deleteParentAccount(int id) async {
    try {
      return await _dio.delete('/users/$id');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal menghapus akun orang tua";
    }
  }

  // ==========================================
  // 3. PENGAMBILAN DATA & STATISTIK
  // ==========================================

  Future<Map<String, dynamic>> getAdvancedStats(String period) async {
    try {
      Response res = await _dio.get(
        '/statistics',
        queryParameters: {'period': period},
      );
      return res.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal memuat data statistik rill";
    }
  }

  Future<Response> addBabyForParent(
    String nama,
    String gender,
    String dob,
    int parentId,
  ) async {
    return await _dio.post(
      '/babies',
      data: {
        'nama': nama,
        'gender': gender,
        'date_of_birth': dob,
        'user_id': parentId,
      },
    );
  }

  Future<Response> updateBaby(
    int id,
    String nama,
    String gender,
    String dob,
    int parentId,
  ) async {
    try {
      return await _dio.put(
        '/babies/$id',
        data: {
          'nama': nama,
          'gender': gender,
          'date_of_birth': dob,
          'user_id': parentId,
        },
      );
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal memperbarui data bayi";
    }
  }

  Future<Response> deleteBaby(int id) async {
    try {
      return await _dio.delete('/babies/$id');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal menghapus data bayi";
    }
  }

  Future<List<Baby>> getBabies() async {
    try {
      Response res = await _dio.get('/babies');
      final data = res.data;
      final list = data is List ? data : data['data'] ?? data['babies'] ?? [];
      return (list as List).map((e) => Baby.fromJson(e)).toList();
    } catch (e) {
      throw "Gagal memuat daftar bayi";
    }
  }

  Future<List<CryRecord>> getCryRecords() async {
    try {
      Response res = await _dio.get('/cry-records');
      final data = res.data;
      final list = data is List ? data : data['data'] ?? [];
      return (list as List).map((e) => CryRecord.fromJson(e)).toList();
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

  // PERBAIKAN: Menambahkan parameter int userId agar terbaca di dalam fungsi
  Future<Map<String, dynamic>> detectCry(
    String filePath,
    int babyId,
    int userId,
  ) async {
    try {
      FormData formData = FormData.fromMap({
        "baby_id": babyId,
        "user_id": userId, // Mengirim 0 jika Guest
        "cry_category_id": 1,
        "confidence": 0,
        "audio": await MultipartFile.fromFile(
          filePath,
          filename: "recording.m4a",
        ),
      });

      Response response = await _dio.post('/detect-cry', data: formData);
      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Gagal menganalisis suara";
    }
  }
}
