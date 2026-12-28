import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Chrome/web  : http://localhost:3000
  /// Emulator    : http://10.0.2.2:3000
  /// HP fisik    : lewat --dart-define=API_BASE_URL=http://IP-LAPTOP:3000
  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    return kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;
  ApiException(this.message, [this.statusCode, this.code]);

  @override
  String toString() => message;
}

/// Data sesi pengguna. Token disimpan di penyimpanan perangkat supaya login bertahan.
class Session {
  static const String _kToken = 'sigap_token';

  static String? token;
  static String? pendingPhone; // nomor HP yang sedang diverifikasi OTP
  static String? devOtp; // hanya terisi jika server memakai OTP_DEV_MODE=true
  static Map<String, dynamic>? user;

  static bool get isLoggedIn => token != null;

  /// Dipanggil sekali saat aplikasi mulai: memulihkan token yang tersimpan.
  static Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString(_kToken);
    } catch (_) {}
  }

  /// Menyimpan (atau menghapus) token di penyimpanan perangkat.
  static Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token == null) {
        await prefs.remove(_kToken);
      } else {
        await prefs.setString(_kToken, token!);
      }
    } catch (_) {}
  }

  static void clear() {
    token = null;
    pendingPhone = null;
    devOtp = null;
    user = null;
    save();
  }
}

class ApiClient {
  static const Duration _timeout = Duration(seconds: 25);

  static Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse('${ApiConfig.baseUrl}/api/v1$path')
        .replace(queryParameters: query);
  }

  static Map<String, String> _headers({bool json = false}) => {
        if (json) 'Content-Type': 'application/json',
        if (Session.token != null) 'Authorization': 'Bearer ${Session.token}',
      };

  static Map<String, dynamic> _parse(http.Response res) {
    Map<String, dynamic> body = <String, dynamic>{};
    try {
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is Map<String, dynamic>) body = decoded;
    } catch (_) {}
    final ok = res.statusCode >= 200 &&
        res.statusCode < 300 &&
        body['success'] != false;
    if (ok) return body;
    if (res.statusCode == 401 && Session.token != null) Session.clear();
    throw ApiException(
      (body['message'] ?? 'Terjadi kesalahan (kode ${res.statusCode}).')
          .toString(),
      res.statusCode,
      body['code']?.toString(),
    );
  }

  static Future<Map<String, dynamic>> _send(
      Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(_timeout);
      return _parse(res);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.');
    }
  }

  static Future<Map<String, dynamic>> get(String path,
          {Map<String, String>? query}) =>
      _send(() => http.get(_uri(path, query), headers: _headers()));

  static Future<Map<String, dynamic>> post(
          String path, Map<String, dynamic> body) =>
      _send(() => http.post(_uri(path),
          headers: _headers(json: true), body: jsonEncode(body)));

  static Future<Map<String, dynamic>> put(
          String path, Map<String, dynamic> body) =>
      _send(() => http.put(_uri(path),
          headers: _headers(json: true), body: jsonEncode(body)));

  static Future<Map<String, dynamic>> patch(
          String path, Map<String, dynamic> body) =>
      _send(() => http.patch(_uri(path),
          headers: _headers(json: true), body: jsonEncode(body)));

  static Future<Map<String, dynamic>> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: _headers()));

  static List<Map<String, dynamic>> _list(Map<String, dynamic> res) =>
      List<Map<String, dynamic>>.from(res['data'] as List);

  // ---------- Akun ----------

  static Future<void> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    final res = await post('/auth/register', {
      'full_name': fullName,
      'phone_number': phone,
      if (email != null && email.isNotEmpty) 'email': email,
      'password': password,
    });
    Session.pendingPhone = phone;
    Session.devOtp = (res['data'] as Map<String, dynamic>)['dev_otp']?.toString();
  }

  static Future<void> verifyOtp(String code) async {
    final phone = Session.pendingPhone;
    if (phone == null) {
      throw ApiException('Nomor HP tidak ditemukan. Silakan daftar ulang.');
    }
    final res =
        await post('/auth/verify-otp', {'phone_number': phone, 'otp_code': code});
    Session.token = res['token'] as String;
    Session.user = Map<String, dynamic>.from(res['user'] as Map);
    await Session.save();
    Session.devOtp = null;
  }

  static Future<void> resendOtp(String channel) async {
    final phone = Session.pendingPhone;
    if (phone == null) {
      throw ApiException('Nomor HP tidak ditemukan. Silakan daftar ulang.');
    }
    final res =
        await post('/auth/resend-otp', {'phone_number': phone, 'channel': channel});
    Session.devOtp = (res['data'] as Map<String, dynamic>)['dev_otp']?.toString();
  }

  static Future<void> login(String identifier, String password) async {
    final res = await post(
        '/auth/login', {'identifier': identifier, 'password': password});
    Session.token = res['token'] as String;
    Session.user = Map<String, dynamic>.from(res['user'] as Map);
    await Session.save();
  }

  /// Mengembalikan true jika akun sudah punya kontak darurat.
  static Future<bool> loginWithGoogle({
    String? idToken,
    String? accessToken,
    String? displayName,
    String? linkPassword,
  }) async {
    final res = await post('/auth/google', {
      if (idToken != null) 'id_token': idToken,
      if (idToken == null && accessToken != null) 'access_token': accessToken,
      if (displayName != null) 'display_name': displayName,
      if (linkPassword != null) 'link_password': linkPassword,
    });
    Session.token = res['token'] as String;
    Session.user = Map<String, dynamic>.from(res['user'] as Map);
    await Session.save();
    return res['has_emergency_contact'] == true;
  }

  static Future<Map<String, dynamic>> me() async =>
      Map<String, dynamic>.from((await get('/me'))['data'] as Map);

  static Future<void> addEmergencyContact({
    required String name,
    required String phone,
    required String relation,
  }) async {
    await post('/me/emergency-contacts',
        {'name': name, 'phone_number': phone, 'relation': relation});
  }

  static Future<List<Map<String, dynamic>>> emergencyContacts() async =>
      _list(await get('/me/emergency-contacts'));

  // ---------- Laporan ----------

  static Future<Map<String, dynamic>> createReport({
    required Uint8List photoBytes,
    required String category,
    required String description,
    required double latitude,
    required double longitude,
    String? address,
    double? accuracy,
    bool anonymous = false,
  }) async {
    try {
      final req = http.MultipartRequest('POST', _uri('/reports'))
        ..headers.addAll(_headers())
        ..fields['category'] = category
        ..fields['description'] = description
        ..fields['latitude'] = latitude.toString()
        ..fields['longitude'] = longitude.toString()
        ..fields['is_anonymous'] = anonymous ? 'true' : 'false';
      if (address != null && address.isNotEmpty) req.fields['address'] = address;
      if (accuracy != null) req.fields['accuracy'] = accuracy.toString();
      req.files.add(http.MultipartFile.fromBytes('photo', photoBytes,
          filename: 'laporan.jpg'));
      final streamed = await req.send().timeout(const Duration(seconds: 60));
      final res = await http.Response.fromStream(streamed);
      return _parse(res);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.');
    }
  }

  static Future<List<Map<String, dynamic>>> myReports() async =>
      _list(await get('/me/reports'));

  static Future<List<Map<String, dynamic>>> monthlyStats({int? year}) async =>
      _list(await get('/stats/monthly', query: {
        if (year != null) 'year': '$year',
      }));

  // ---------- Komunitas ----------

  static Future<List<Map<String, dynamic>>> feed(
      {double? lat, double? lng, int limit = 50}) async {
    final res = await get('/community/feed', query: {
      'limit': '$limit',
      if (lat != null) 'lat': '$lat',
      if (lng != null) 'lng': '$lng',
    });
    return _list(res);
  }

  /// value: 'up', 'down', atau 'none' (batal). Mengembalikan jumlah terbaru.
  static Future<Map<String, dynamic>> vote(String postId, String value) async {
    final res = await post('/community/posts/$postId/vote', {'value': value});
    return Map<String, dynamic>.from(res['data'] as Map);
  }

  static Future<Map<String, dynamic>> reportPost(
      String postId, String reason) async {
    final res = await post('/community/posts/$postId/report', {'reason': reason});
    return Map<String, dynamic>.from(res['data'] as Map);
  }

  static Future<List<Map<String, dynamic>>> comments(String postId) async =>
      _list(await get('/community/posts/$postId/comments'));

  static Future<Map<String, dynamic>> addComment(
      String postId, String text) async {
    final res = await post('/community/posts/$postId/comments', {'text': text});
    return Map<String, dynamic>.from(res['data'] as Map);
  }

  // ---------- Layanan terdekat dan P3K ----------

  static Future<Map<String, dynamic>> nearbyServices(
          {double? lat, double? lng, double radiusKm = 5}) =>
      get('/emergency-services/nearby', query: {
        if (lat != null) 'lat': '$lat',
        if (lng != null) 'lng': '$lng',
        'radius_km': '$radiusKm',
      });

  /// Satu layanan terdekat untuk tiap kategori: police, fire, hospital, ambulance.
  static Future<Map<String, dynamic>> nearestServices(
          {double? lat, double? lng}) =>
      get('/emergency-services/nearest', query: {
        if (lat != null) 'lat': '$lat',
        if (lng != null) 'lng': '$lng',
      });

  /// Chat P3K (RAG). [image] opsional: foto JPEG/PNG maksimal 4 MB.
  static Future<Map<String, dynamic>> firstAidChat(String message,
      {List<Map<String, String>> history = const [], Uint8List? image}) async {
    try {
      final req = http.MultipartRequest('POST', _uri('/first-aid/chat'))
        ..headers.addAll(_headers())
        ..fields['message'] = message
        ..fields['history'] = jsonEncode(history);
      if (image != null) {
        req.files.add(http.MultipartFile.fromBytes('image', image, filename: 'foto.jpg'));
      }
      final streamed = await req.send().timeout(const Duration(seconds: 90));
      return _parse(await http.Response.fromStream(streamed));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server. Untuk keadaan darurat, hubungi 112/119.');
    }
  }

  // ---------- Profil, kontak, statistik, sandi ----------

  static Future<void> updateMe(Map<String, dynamic> data) async {
    final res = await patch('/me', data);
    Session.user = Map<String, dynamic>.from(res['data'] as Map);
  }

  static Future<void> updateEmergencyContact(String id,
          {required String name, required String phone, required String relation}) =>
      put('/me/emergency-contacts/$id', {'name': name, 'phone_number': phone, 'relation': relation});

  static Future<void> deleteEmergencyContact(String id) => delete('/me/emergency-contacts/$id');

  static Future<Map<String, dynamic>> statsSummary() async =>
      Map<String, dynamic>.from((await get('/stats/summary'))['data'] as Map);

  static Future<String?> forgotPassword(String identifier) async {
    final res = await post('/auth/forgot-password', {'identifier': identifier});
    return (res['data'] as Map?)?['dev_otp']?.toString();
  }

  static Future<void> recoverPassword(String identifier, String otp, String newPassword) =>
      patch('/auth/password-recovery',
          {'identifier': identifier, 'otp_code': otp, 'new_password': newPassword});
}