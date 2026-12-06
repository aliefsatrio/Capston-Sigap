import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/services/dialer.dart';
import '../../../../core/services/gps.dart';
import '../../../../core/theme/app_colors.dart';

class EmergencyServicesScreen extends StatefulWidget {
  const EmergencyServicesScreen({super.key});

  @override
  State<EmergencyServicesScreen> createState() =>
      _EmergencyServicesScreenState();
}

class _EmergencyServicesScreenState extends State<EmergencyServicesScreen> {
  // ASUMSI: radius pencarian 10 km (belum diputuskan tim).
  static const double _radiusKm = 10;
  // Tampilan awal peta jika GPS belum ada (pusat Kota Tegal).
  static const LatLng _defaultCenter = LatLng(-6.8694, 109.1402);

  static const List<(String?, String)> _filters = [
    (null, 'Semua'),
    ('police', 'Polisi'),
    ('fire', 'Damkar'),
    ('hospital', 'Rumah Sakit'),
    ('ambulance', 'Ambulans/PMI'),
    ('disaster', 'BPBD'),
    ('sar', 'SAR'),
  ];

  final MapController _map = MapController();
  bool _mapReady = false;

  bool _loading = true;
  Position? _pos;
  String? _error;
  String? _message;
  String? _filter;
  String? _selectedId;
  String? _gpsReason;
  LatLng? _manual; // lokasi pilihan pengguna (ketuk peta) jika GPS tidak terbaca
  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _national = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool get _gpsOn => _pos != null;

  // Titik acuan pencarian: GPS, lalu titik yang dipilih manual, lalu pusat Kota Tegal.
  LatLng get _origin => _pos != null
      ? LatLng(_pos!.latitude, _pos!.longitude)
      : (_manual ?? _defaultCenter);

  List<Map<String, dynamic>> get _visible => _filter == null
      ? _services
      : _services.where((s) => s['category'] == _filter).toList();

  Map<String, dynamic>? get _selected {
    for (final s in _services) {
      if (s['id'] == _selectedId) return s;
    }
    return null;
  }

    Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _selectedId = null;
    });
    final gps = await getGps();
    if (!mounted) return;
    _pos = gps.position;
    _gpsReason = gps.reason;
    if (_pos != null) _manual = null;
    await _fetch();
  }

  // Meminta layanan terdekat dari backend untuk titik acuan saat ini.
  Future<void> _fetch() async {
    final o = _origin;
    try {
      final res = await ApiClient.nearbyServices(
        lat: o.latitude,
        lng: o.longitude,
        radiusKm: _radiusKm,
      );
      if (!mounted) return;
      setState(() {
        _services = List<Map<String, dynamic>>.from(res['data'] as List);
        _national = res['national_numbers'] == null
            ? []
            : List<Map<String, dynamic>>.from(res['national_numbers'] as List);
        _message = res['message'] as String?;
        _loading = false;
      });
      _recenter();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  // Dipakai saat GPS tidak terbaca: pengguna mengetuk peta untuk memilih lokasinya.
  void _setManual(LatLng point) {
    setState(() {
      _manual = point;
      _loading = true;
      _selectedId = null;
    });
    _fetch();
  }

  double _zoomFor(double km) {
    if (km < 1.5) return 15;
    if (km < 4) return 14;
    if (km < 9) return 13;
    return 12;
  }

  // Pusatkan peta di lokasi pengguna; zoom menyesuaikan jarak layanan terdekat.
  void _recenter() {
    if (!_mapReady) return;
    final list = _visible;
    final zoom = list.isEmpty
        ? 14.0
        : _zoomFor((list.first['distance_km'] as num).toDouble());
    _map.move(_origin, zoom);
  }

  void _select(Map<String, dynamic> s) {
    setState(() => _selectedId = s['id'] as String);
    if (_mapReady) {
      _map.move(
        LatLng((s['latitude'] as num).toDouble(),
            (s['longitude'] as num).toDouble()),
        15,
      );
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Telepon nomor layanan itu sendiri; jika belum ada, pakai nomor nasional sesuai kategorinya.
  Future<void> _callService(Map<String, dynamic> s) async {
    final own = (s['phone_number'] as String?) ?? '';
    final number = own.isNotEmpty ? own : (s['fallback_number'] as String);
    if (own.isEmpty) {
      _snack('Nomor layanan ini belum terverifikasi. Menghubungi nomor nasional $number.');
    }
    final ok = await dial(number);
    if (!ok && mounted) {
      _snack('Tidak dapat membuka aplikasi telepon. Nomor: $number');
    }
  }

  Future<void> _callNumber(String number) async {
    final ok = await dial(number);
    if (!ok && mounted) {
      _snack('Tidak dapat membuka aplikasi telepon. Nomor: $number');
    }
  }

  ({IconData icon, Color color}) _style(String category) {
    switch (category) {
      case 'police':
        return (icon: Icons.shield, color: const Color(0xFF2563EB));
      case 'fire':
        return (
          icon: Icons.local_fire_department,
          color: const Color(0xFFDC2626)
        );
      case 'hospital':
        return (icon: Icons.local_hospital, color: const Color(0xFF059669));
      case 'disaster':
        return (
          icon: Icons.warning_amber_rounded,
          color: const Color(0xFF7C3AED)
        );
      case 'sar':
        return (icon: Icons.support, color: const Color(0xFF0891B2));
      default:
        return (icon: Icons.medical_services, color: const Color(0xFFF59E0B));
    }
  }

  // Keterangan di bawah nama layanan: jarak, nomor (jika terverifikasi), dan catatan lokasi.
  String _sub(Map<String, dynamic> s) {
    final own = (s['phone_number'] as String?) ?? '';
    final approx = s['coord_quality'] == 'approx' ? ' • lokasi perkiraan' : '';
    return '${_km(s)} km • ${own.isEmpty ? 'Nomor belum terverifikasi' : own}$approx';
  }

  String _km(Map<String, dynamic> s) =>
      (s['distance_km'] as num).toStringAsFixed(1).replaceAll('.', ',');

  // Nomor nasional seperti "118/119" dipecah menjadi dua baris agar bisa ditelepon satu per satu.
  List<Map<String, String>> get _nationalRows {
    final rows = <Map<String, String>>[];
    for (final n in _national) {
      final name = n['name'] as String;
      for (final number in (n['phone_number'] as String).split('/')) {
        rows.add({'name': '$name (${number.trim()})', 'number': number.trim()});
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // AppBar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: Icon(Icons.arrow_back_ios_new,
                          size: 20, color: Color(0xFF1E293B)),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Nomor Layanan Terdekat',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _load,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: Icon(Icons.refresh,
                          size: 22, color: AppColors.bluePrimary),
                    ),
                  ),
                ],
              ),
            ),

            // GPS status
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.gps_fixed,
                      size: 14,
                      color: _gpsOn
                          ? const Color(0xFF10B981)
                          : const Color(0xFFF59E0B)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                            fontFamily: 'PlusJakartaSans', fontSize: 12),
                        children: [
                          TextSpan(
                            text: _gpsOn ? 'GPS aktif' : 'GPS tidak aktif',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _gpsOn
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFFF59E0B)),
                          ),
                          TextSpan(
                            text: _gpsOn
                                ? ' • Lokasi Anda saat ini'
                                : ' • ${_gpsReason ?? 'Lokasi belum terdeteksi'}',
                            style: const TextStyle(color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Peta asli (OpenStreetMap)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(height: 260, child: _buildMap()),
              ),
            ),

            const SizedBox(height: 10),

            // Filter kategori
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final f in _filters) _buildFilterChip(f.$1, f.$2),
                ],
              ),
            ),

            const SizedBox(height: 6),

            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    final markers = <Marker>[];
    for (final s in _visible) {
      final style = _style(s['category'] as String);
      final selected = s['id'] == _selectedId;
      final size = selected ? 46.0 : 36.0;
      markers.add(Marker(
        point: LatLng((s['latitude'] as num).toDouble(),
            (s['longitude'] as num).toDouble()),
        width: size,
        height: size,
        child: GestureDetector(
          onTap: () => _select(s),
          child: Container(
            decoration: BoxDecoration(
              color: style.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: selected ? 3 : 2),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25), blurRadius: 6),
              ],
            ),
            child: Icon(style.icon, color: Colors.white, size: selected ? 24 : 18),
          ),
        ),
      ));
    }
    if (_pos != null) {
      markers.add(Marker(
        point: LatLng(_pos!.latitude, _pos!.longitude),
        width: 28,
        height: 28,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.4),
                  blurRadius: 10,
                  spreadRadius: 4),
            ],
          ),
        ),
      ));
    }

    if (_pos == null && _manual != null) {
      markers.add(Marker(
        point: _manual!,
        width: 36,
        height: 36,
        child: const Icon(Icons.place, color: Color(0xFFEA580C), size: 36),
      ));
    }

    if (_pos == null && _manual != null) {
      markers.add(Marker(
        point: _manual!,
        width: 36,
        height: 36,
        child: const Icon(Icons.place, color: Color(0xFFEA580C), size: 36),
      ));
    }

    final selected = _selected;
    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: _origin,
            initialZoom: 14,
            onTap: (tapPosition, point) {
              if (_pos == null) _setManual(point);
            },
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onMapReady: () {
              _mapReady = true;
              _recenter();
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.pertemuan4',
            ),
            MarkerLayer(markers: markers),
          ],
        ),
        // Atribusi OpenStreetMap (wajib)
        Positioned(
          top: 6,
          left: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(4)),
            child: const Text('© OpenStreetMap contributors',
                style: TextStyle(fontSize: 10, color: Color(0xFF475569))),
          ),
        ),
        // Tombol lokasi saya
        Positioned(
          top: 10,
          right: 10,
          child: GestureDetector(
            onTap: _gpsOn ? _recenter : _load,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15), blurRadius: 8),
                ],
              ),
              child: const Icon(Icons.my_location,
                  size: 20, color: Color(0xFF2563EB)),
            ),
          ),
        ),
        // Kartu layanan terpilih
        if (selected != null)
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18), blurRadius: 10),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(selected['name'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B))),
                        Text(
                            _sub(selected),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 11,
                                color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _callService(selected),
                    icon: const Icon(Icons.phone, color: Color(0xFF2563EB)),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _selectedId = null),
                    icon: const Icon(Icons.close,
                        size: 18, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFilterChip(String? value, String label) {
    final active = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _filter = value;
            _selectedId = null;
          });
          _recenter();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: active ? AppColors.bluePrimary : Colors.white,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
                color: active ? AppColors.bluePrimary : const Color(0xFFE2E8F0)),
          ),
          child: Text(label,
              style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : const Color(0xFF475569))),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      color: Color(0xFF64748B))),
              const SizedBox(height: 12),
              TextButton(onPressed: _load, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }

    final children = <Widget>[];
    if (!_gpsOn) {
      children.add(Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Lokasi Anda belum terdeteksi. Menampilkan layanan di sekitar ${_manual != null ? 'titik yang Anda pilih' : 'pusat Kota Tegal'}. Ketuk peta untuk memilih lokasi lain.',
          style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              color: Color(0xFF92400E)),
        ),
      ));
    }
    if (_message != null && _services.isEmpty) {
      children.add(Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(_message!,
            style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                color: Color(0xFF92400E))),
      ));
    }

    final list = _visible;
    for (var i = 0; i < list.length; i++) {
      final s = list[i];
      final style = _style(s['category'] as String);
      if (i > 0) children.add(_buildDivider());
      children.add(_buildServiceRow(
        icon: style.icon,
        iconBg: style.color,
        name: s['name'] as String,
        sub: _sub(s),
        selected: s['id'] == _selectedId,
        onTap: () => _select(s),
        onCall: () => _callService(s),
      ));
    }
    if (_services.isNotEmpty && list.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Tidak ada layanan untuk kategori ini dalam radius pencarian.',
            style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                color: Color(0xFF64748B))),
      ));
    }

    final nat = _nationalRows;
    if (nat.isNotEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.only(top: 8, bottom: 4),
        child: Text('NOMOR DARURAT NASIONAL',
            style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF94A3B8))),
      ));
      for (var i = 0; i < nat.length; i++) {
        if (i > 0) children.add(_buildDivider());
        children.add(_buildServiceRow(
          icon: Icons.call,
          iconBg: const Color(0xFF475569),
          name: nat[i]['name']!,
          sub: 'Layanan nasional',
          selected: false,
          onTap: () => _callNumber(nat[i]['number']!),
          onCall: () => _callNumber(nat[i]['number']!),
        ));
      }
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: children,
    );
  }

  Widget _buildServiceRow({
    required IconData icon,
    required Color iconBg,
    required String name,
    required String sub,
    required bool selected,
    required VoidCallback onTap,
    required VoidCallback onCall,
  }) {
    return Container(
      color: selected ? const Color(0xFFEFF6FF) : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration:
                          BoxDecoration(color: iconBg, shape: BoxShape.circle),
                      child: Icon(icon, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sub,
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 12,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onCall,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.phone, color: Color(0xFF2563EB), size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 1, color: const Color(0xFFF1F5F9));
  }
}