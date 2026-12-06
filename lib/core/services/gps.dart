import 'dart:async';
import 'package:geolocator/geolocator.dart';

/// Hasil pembacaan lokasi: [position] terisi jika berhasil, jika tidak [reason] menjelaskan sebabnya.
class GpsResult {
  final Position? position;
  final String? reason;
  const GpsResult(this.position, this.reason);
}

/// Membaca lokasi pengguna dengan penjelasan jika gagal.
/// Mencoba akurasi sedang dulu, lalu akurasi rendah (Wi-Fi/IP) yang lebih cepat di laptop tanpa GPS.
Future<GpsResult> getGps() async {
  try {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.deniedForever) {
      return const GpsResult(null,
          'Izin lokasi diblokir. Izinkan lokasi untuk situs ini di pengaturan browser.');
    }
    if (perm == LocationPermission.denied) {
      return const GpsResult(null, 'Izin lokasi ditolak.');
    }
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return GpsResult(p, null);
    } on PermissionDeniedException {
      rethrow;
    } on LocationServiceDisabledException {
      rethrow;
    } catch (_) {
      // Percobaan kedua dengan akurasi rendah.
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return GpsResult(p, null);
  } on PermissionDeniedException {
    return const GpsResult(
        null, 'Izin lokasi ditolak. Izinkan lokasi untuk situs ini di browser.');
  } on LocationServiceDisabledException {
    return const GpsResult(null, 'Layanan lokasi (GPS) di perangkat mati.');
  } on TimeoutException {
    return const GpsResult(
        null, 'Lokasi terlalu lama didapat. Periksa pengaturan lokasi Windows.');
  } catch (e) {
    return GpsResult(null, 'Lokasi tidak bisa dibaca ($e).');
  }
}