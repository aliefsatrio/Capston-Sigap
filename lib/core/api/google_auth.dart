import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'api_client.dart';

/// Client ID "Web application" dari Google Cloud, diberikan lewat:
/// flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=xxxx.apps.googleusercontent.com
class GoogleAuth {
  static const String _webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  static final GoogleSignIn _gsi = GoogleSignIn(
    scopes: const ['email', 'profile'],
    clientId: kIsWeb && _webClientId.isNotEmpty ? _webClientId : null,
    serverClientId: !kIsWeb && _webClientId.isNotEmpty ? _webClientId : null,
  );

  // Token terakhir, dipakai lagi saat pengguna mengonfirmasi password untuk menghubungkan akun.
  static String? _idToken;
  static String? _accessToken;
  static String? _displayName;

  /// Mengembalikan true jika pengguna sudah punya kontak darurat.
  static Future<bool> signIn() async {
    if (_webClientId.isEmpty) {
      throw ApiException(
          'Login Google belum dikonfigurasi (GOOGLE_WEB_CLIENT_ID kosong).');
    }
    final account = await _gsi.signIn();
    if (account == null) throw ApiException('Login Google dibatalkan.');
    final auth = await account.authentication;
    _idToken = auth.idToken;
    _accessToken = auth.accessToken;
    _displayName = account.displayName;
    return ApiClient.loginWithGoogle(
      idToken: _idToken,
      accessToken: _accessToken,
      displayName: _displayName,
    );
  }

  static Future<bool> confirmLink(String password) {
    if (_idToken == null && _accessToken == null) {
      throw ApiException('Sesi Google habis. Silakan ulangi masuk dengan Google.');
    }
    return ApiClient.loginWithGoogle(
      idToken: _idToken,
      accessToken: _accessToken,
      displayName: _displayName,
      linkPassword: password,
    );
  }

  /// Alur lengkap. Mengembalikan null jika pengguna membatalkan dialog password.
  static Future<bool?> run(BuildContext context) async {
    try {
      return await signIn();
    } on ApiException catch (e) {
      if (e.code != 'LINK_REQUIRES_PASSWORD') rethrow;
      if (!context.mounted) return null;
      final password = await _askPassword(context);
      if (password == null || password.isEmpty) return null;
      return confirmLink(password);
    }
  }

  static Future<String?> _askPassword(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hubungkan akun Google'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'Email ini sudah terdaftar di SIGAP. Masukkan password akun SIGAP untuk menghubungkannya dengan Google.'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Password SIGAP'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Hubungkan'),
          ),
        ],
      ),
    );
  }

  static Future<void> signOut() async {
    try {
      await _gsi.signOut();
    } catch (_) {}
  }
}