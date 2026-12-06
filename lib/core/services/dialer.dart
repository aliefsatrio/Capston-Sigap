import 'package:url_launcher/url_launcher.dart';

/// Membuka aplikasi telepon dengan nomor yang sudah dibersihkan dari spasi dan tanda baca.
/// Mengembalikan false jika perangkat tidak bisa membuka aplikasi telepon.
Future<bool> dial(String number) async {
  final cleaned = number.replaceAll(RegExp(r'[^0-9+]'), '');
  if (cleaned.isEmpty) return false;
  try {
    return await launchUrl(Uri(scheme: 'tel', path: cleaned));
  } catch (_) {
    return false;
  }
}