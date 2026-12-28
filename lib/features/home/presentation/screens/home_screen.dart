import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/services/dialer.dart';
import '../../../../core/services/gps.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/sigap_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final int _navIndex = 0;

  // Layanan terdekat per kategori (dari backend) untuk tombol telepon cepat.
  Map<String, dynamic> _nearest = {};
  bool _nearestLoaded = false;
  List<Map<String, dynamic>> _feed = [];

  // Nomor nasional cadangan jika belum ada layanan terdekat.
  static const Map<String, String> _nationalByCategory = {
    'police': '110',
    'fire': '113',
    'hospital': '118',
    'ambulance': '119',
  };

  @override
  void initState() {
    super.initState();
    _loadNearest();
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    try {
      final gps = await getGps();
      final data = await ApiClient.feed(
          lat: gps.position?.latitude, lng: gps.position?.longitude, limit: 20);
      if (mounted) setState(() => _feed = data);
    } on ApiException {
      // beranda tetap bisa dipakai tanpa daftar laporan
    }
  }

    Future<void> _loadNearest() async {
    final gps = await getGps();
    try {
      final res = await ApiClient.nearestServices(
        lat: gps.position?.latitude,
        lng: gps.position?.longitude,
      );
      if (!mounted) return;
      setState(() {
        _nearest = Map<String, dynamic>.from(res['data'] as Map);
        _nearestLoaded = true;
      });
    } on ApiException {
      if (mounted) setState(() => _nearestLoaded = true);
    }
  }

  // Membuka aplikasi telepon dengan nomor layanan terdekat (atau nomor nasional).
  Future<void> _callNearest(String category) async {
    final svc = _nearest[category] as Map<String, dynamic>?;
    final own = (svc?['phone_number'] as String?) ?? '';
    final number = own.isNotEmpty ? own : _nationalByCategory[category]!;
    final ok = await dial(number);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat membuka aplikasi telepon. Nomor: $number')),
      );
    }
  }

  void _onNavTap(int i) {
    switch (i) {
      case 0:
        break; // already home
      case 1:
        context.push('/first-aid');
        break;
      case 2:
        context.push('/camera');
        break;
      case 3:
        context.push('/community');
        break;
      case 4:
        context.push('/history');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLavender,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    _buildLocationBar(),
                    _buildEmergencyBanner(),
                    _buildNearbyServices(),
                    _buildEmergencyContact(),
                    _buildSosCard(),
                    _buildReportsSection(),
                    _buildMapPreview(),
                    if (_feed.isEmpty)
                      const Padding(
                          padding: EdgeInsets.all(20), child: Text('Belum ada laporan.')),
                    for (final post in _feed.take(3)) _buildFeedCard(post),
                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SigapBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
        variant: SigapNavVariant.home,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SIGAP',
                  style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.bluePrimary)),
              Text('Beranda',
                  style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      color: AppColors.textMuted)),
            ],
          ),
          const Spacer(),
          Stack(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: AppColors.bgGrey,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.notifications_outlined,
                    size: 20, color: AppColors.textSecondarySlate),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: AppColors.redPrimary, shape: BoxShape.circle)),
              ),
            ],
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFFFDDBB),
              child: Text('S',
                  style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7C4A00))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                color: AppColors.green, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          RichText(
            text: const TextSpan(
              style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 12),
              children: [
                TextSpan(
                    text: 'GPS Aktif (± 3m): ',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.green)),
                TextSpan(
                    text: 'Jl. Pemuda No. 42, Tegal',
                    style: TextStyle(color: AppColors.textSecondarySlate)),
              ],
            ),
          ),
          const Spacer(),
          const Icon(Icons.gps_fixed, size: 16, color: AppColors.bluePrimary),
        ],
      ),
    );
  }

  Widget _buildEmergencyBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.redPrimary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.warning_amber_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dalam keadaan darurat?',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  SizedBox(height: 2),
                  Text(
                      'Gunakan fitur darurat berikut untuk memanggil bantuan secepatnya.',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
                          color: Colors.white70,
                          height: 1.4)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbyServices() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Layanan Terdekat',
                  style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              GestureDetector(
                onTap: () => context.push('/emergency-services'),
                child: const Text('Lihat semua ›',
                    style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        color: AppColors.bluePrimary,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildServiceIcon(Icons.local_police, 'Polisi', 'police',
                  const Color(0xFF0051D5), const Color(0xFFEAEDFF)),
              _buildServiceIcon(Icons.local_fire_department, 'Damkar', 'fire',
                  const Color(0xFFE53935), const Color(0xFFFFEBEA)),
              _buildServiceIcon(Icons.local_hospital, 'Rumah\nSakit', 'hospital',
                  const Color(0xFF059669), const Color(0xFFD1FAE5)),
              _buildServiceIcon(Icons.medical_services, 'Ambulans', 'ambulance',
                  const Color(0xFFD97706), const Color(0xFFFEF3C7)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceIcon(
      IconData icon, String name, String category, Color color, Color bg) {
    final svc = _nearest[category] as Map<String, dynamic>?;
    final String dist;
    if (!_nearestLoaded) {
      dist = '...';
    } else if (svc == null) {
      dist = 'Nomor ${_nationalByCategory[category]}';
    } else {
      dist =
          '${(svc['distance_km'] as num).toStringAsFixed(1).replaceAll('.', ',')} km';
    }
    return GestureDetector(
      onTap: () => _callNearest(category),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          Text(dist,
              style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 10,
                  color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildEmergencyContact() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: GestureDetector(
        onTap: () => context.push('/emergency-contacts'),
        child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: AppColors.blueSurface1,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.person_outline,
                  color: AppColors.bluePrimary, size: 20),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hubungi Kontak Terdekat',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  SizedBox(height: 2),
                  Text('Orang terdekat Anda siap membantu kapan saja.',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
                          color: AppColors.textMuted,
                          height: 1.4),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 20, color: AppColors.textMuted),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSosCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: GestureDetector(
        onTap: () => context.push('/sos'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.redPrimary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.notifications_active,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Tombol Darurat',
                            style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        SizedBox(width: 8),
                        _SosBadge(),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text('Kirim pesan lokasi langsung ke kontak Anda',
                        style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 11,
                            color: Colors.white70,
                            height: 1.4)),
                  ],
                ),
              ),
              const Icon(Icons.send, color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          const Icon(Icons.radar, size: 16, color: AppColors.bluePrimary),
          const SizedBox(width: 6),
          const Text('Laporan Sekitar Anda',
              style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                color: AppColors.bgGrey,
                borderRadius: BorderRadius.circular(100)),
            child: const Text('Terbaru',
                style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10,
                    color: AppColors.textSecondarySlate)),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPreview() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          color: const Color(0xFFE8F0FE),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFCFD8DC)),
        ),
        child: Stack(
          children: [
            // Map background
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CustomPaint(
                  size: const Size(double.infinity, 130),
                  painter: _MapPainter()),
            ),
            // Overlay
            Positioned(
              bottom: 10,
              left: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 6)
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, size: 14, color: AppColors.green),
                    const SizedBox(width: 4),
                    Text('${_feed.where((p) => p['status'] == 'published').length} Laporan Terverifikasi',
                        style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => context.push('/community'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.bluePrimary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Buka Peta',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedCard(Map<String, dynamic> p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: GestureDetector(
        onTap: () => context.push('/community'),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Image.network('${p['image_url']}',
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${p['author_name']} • ${p['time_ago']} • ${p['distance'] ?? '-'}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                const SizedBox(height: 6),
                Text('${p['title']}',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text('${p['description']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondarySlate)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _SosBadge extends StatelessWidget {
  const _SosBadge();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text('SOS',
          style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: AppColors.redPrimary)),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFE8EDF5);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Roads
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 8;
    canvas.drawLine(Offset(0, size.height * 0.5),
        Offset(size.width, size.height * 0.5), roadPaint);
    canvas.drawLine(Offset(size.width * 0.4, 0),
        Offset(size.width * 0.4, size.height), roadPaint);

    // Blocks
    final blockPaint = Paint()..color = const Color(0xFFD0D8E8);
    canvas.drawRect(
        Rect.fromLTWH(10, 10, 100, size.height * 0.4 - 14), blockPaint);
    canvas.drawRect(
        Rect.fromLTWH(10, size.height * 0.5 + 8, 100, size.height * 0.5 - 18),
        blockPaint);
    canvas.drawRect(
        Rect.fromLTWH(size.width * 0.4 + 8, 10, size.width * 0.6 - 18,
            size.height * 0.4 - 14),
        blockPaint);

    // Marker
    final markerPaint = Paint()..color = const Color(0xFFE53935);
    canvas.drawCircle(
        Offset(size.width * 0.4, size.height * 0.5), 10, markerPaint);
    canvas.drawCircle(Offset(size.width * 0.4, size.height * 0.5), 7,
        Paint()..color = Colors.white);

    // User dot
    canvas.drawCircle(Offset(size.width * 0.65, size.height * 0.3), 20,
        Paint()..color = AppColors.bluePrimary.withValues(alpha: 0.15));
    canvas.drawCircle(Offset(size.width * 0.65, size.height * 0.3), 7,
        Paint()..color = AppColors.bluePrimary);
    canvas.drawCircle(Offset(size.width * 0.65, size.height * 0.3), 4,
        Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
