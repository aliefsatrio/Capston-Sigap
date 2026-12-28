import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/services/dialer.dart';
import '../../../../core/services/gps.dart';
import '../../../../core/theme/app_colors.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  List<Map<String, dynamic>> _contacts = [];
  String? _location;
  String _status = 'Memuat kontak darurat...';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    getGps().then((gps) {
      final p = gps.position;
      if (p != null && mounted) {
        setState(() => _location = 'https://maps.google.com/?q=${p.latitude},${p.longitude}');
      }
    });
    try {
      final data = await ApiClient.emergencyContacts();
      if (!mounted) return;
      setState(() {
        _contacts = data;
        _status = data.isEmpty ? 'Belum ada kontak darurat.' : '';
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _status = e.message);
    }
  }

  String get _message =>
      'DARURAT! Saya butuh bantuan. ${_location == null ? 'Lokasi belum terbaca.' : 'Lokasi saya: $_location'}';

  Future<void> _open(Uri uri) async {
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Aplikasi pesan tidak dapat dibuka.')));
    }
  }

  void _sms() {
    final numbers = _contacts.map((c) => c['phone_number']).join(',');
    _open(Uri.parse('sms:$numbers?body=${Uri.encodeComponent(_message)}'));
  }

  void _whatsapp(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    _open(Uri.parse('https://wa.me/$digits?text=${Uri.encodeComponent(_message)}'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.redBright,
      appBar: AppBar(
        backgroundColor: AppColors.redBright,
        foregroundColor: Colors.white,
        title: const Text('Tombol Darurat'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Center(
            child: GestureDetector(
              onTap: _contacts.isEmpty ? null : _sms,
              child: const CircleAvatar(
                radius: 70,
                backgroundColor: Color(0xFFB01818),
                child: Icon(Icons.send, color: Colors.white, size: 48),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _location == null
                ? 'Mencari lokasi... Tekan tombol untuk membuka SMS.'
                : 'Lokasi terbaca. Tekan tombol, lalu kirim SMS yang sudah terisi.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 24),
          if (_status.isNotEmpty)
            Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
          if (_contacts.isEmpty)
            TextButton(
              onPressed: () async {
                await context.push('/emergency-contacts');
                _load();
              },
              child: const Text('Tambah kontak darurat', style: TextStyle(color: Colors.white)),
            ),
          for (final c in _contacts)
            Card(
              child: ListTile(
                title: Text('${c['name']}'),
                subtitle: Text('${c['phone_number']}'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      tooltip: 'WhatsApp',
                      icon: const Icon(Icons.chat),
                      onPressed: () => _whatsapp('${c['phone_number']}')),
                  IconButton(
                      tooltip: 'Telepon',
                      icon: const Icon(Icons.phone),
                      onPressed: () => dial('${c['phone_number']}')),
                ]),
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => dial('112'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Hubungi 112'),
          ),
        ]),
      ),
    );
  }
}
