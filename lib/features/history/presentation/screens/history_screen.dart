import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/sigap_bottom_nav.dart';
import '../../../../core/api/api_client.dart';
// TAMBAHKAN import ApiClient di sini (lihat petunjuk: klik ApiClient, Ctrl+. , Import library)

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> _reports = [];
  bool _loading = true;
  String? _error;

  Future<void> _loadReports({bool showSpinner = true}) async {
    if (showSpinner) setState(() => _loading = true);
    try {
      final data = await ApiClient.myReports();
      if (!mounted) return;
      setState(() {
        _reports = data;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 0);
    _loadReports();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLavender,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Riwayat & Statistik',
                      style: TextStyle(
                          fontFamily: 'LiberationSans',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 14),
                  TabBar(
                    controller: _tabController,
                    labelStyle: const TextStyle(
                        fontFamily: 'LiberationSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                    unselectedLabelStyle: const TextStyle(
                        fontFamily: 'LiberationSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w400),
                    labelColor: AppColors.bluePrimary,
                    unselectedLabelColor: AppColors.textMuted,
                    indicatorColor: AppColors.bluePrimary,
                    indicatorWeight: 2.5,
                    tabs: const [Tab(text: 'Riwayat'), Tab(text: 'Statistik')],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildRiwayatTab(),
                  _buildStatistikTab(),
                ],
              ),
            ),
            SigapBottomNav(
              currentIndex: 4,
              onTap: (i) {
                if (i == 0) {
                  context.go('/home');
                  // ignore: curly_braces_in_flow_control_structures
                } else if (i == 1)
                  context.push('/first-aid');
                // ignore: curly_braces_in_flow_control_structures
                else if (i == 2)
                  context.push('/camera');
                // ignore: curly_braces_in_flow_control_structures
                else if (i == 3) context.push('/community');
              },
              variant: SigapNavVariant.home,
            ),
          ],
        ),
      ),
    );
  }

    Widget _buildRiwayatTab() {
    if (_loading) return const Center(child: CircularProgressIndicator());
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
                      fontSize: 14,
                      color: AppColors.textMuted)),
              const SizedBox(height: 12),
              TextButton(onPressed: _loadReports, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => _loadReports(showSpinner: false),
      child: _reports.isEmpty
          ? ListView(children: const [
              SizedBox(height: 120),
              Center(
                child: Text('Belum ada riwayat laporan.',
                    style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        color: AppColors.textMuted)),
              ),
            ])
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 90),
              itemCount: _reports.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _buildReportCard(_reports[i]),
            ),
    );
  }

  (String, Color) _statusInfo(String? s) {
    switch (s) {
      case 'published':
        return ('Terverifikasi', const Color(0xFF15803D));
      case 'rejected':
        return ('Ditolak', AppColors.redPrimary);
      default:
        return ('Menunggu Verifikasi', const Color(0xFFB45309));
    }
  }

  String _formatDate(String? iso) {
    final d = DateTime.tryParse(iso ?? '')?.toLocal();
    if (d == null) return '';
    const bln = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.day} ${bln[d.month - 1]} ${d.year}, ${two(d.hour)}.${two(d.minute)}';
  }

  Widget _buildReportCard(Map<String, dynamic> r) {
    final (label, color) = _statusInfo(r['status']?.toString());
    final img = r['image_url']?.toString();
    final address = r['address']?.toString();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (img != null && img.isNotEmpty)
            Image.network(img,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(
                    height: 160, child: Center(child: Icon(Icons.broken_image)))),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(r['category']?.toString() ?? '',
                        style: const TextStyle(
                            fontFamily: 'LiberationSans',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                  ),
                  Text(label,
                      style: TextStyle(
                          fontFamily: 'LiberationSans',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: color)),
                ]),
                const SizedBox(height: 6),
                Text(r['description']?.toString() ?? '',
                    style: const TextStyle(
                        fontFamily: 'LiberationSans',
                        fontSize: 13,
                        color: AppColors.textPrimary)),
                if (address != null && address.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(address,
                      style: const TextStyle(
                          fontFamily: 'LiberationSans',
                          fontSize: 12,
                          color: AppColors.textMuted)),
                ],
                const SizedBox(height: 6),
                Text(_formatDate(r['created_at']?.toString()),
                    style: const TextStyle(
                        fontFamily: 'LiberationSans',
                        fontSize: 11,
                        color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistikTab() {
    // Data: Jun 12, Jul 15, Agt 18, Sep 20, Okt 16, Nov 14
    final chartData = [
      _ChartBar(month: 'Jun', value: 12),
      _ChartBar(month: 'Jul', value: 15),
      _ChartBar(month: 'Agt', value: 18),
      _ChartBar(month: 'Sep', value: 20),
      _ChartBar(month: 'Okt', value: 16),
      _ChartBar(month: 'Nov', value: 14),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Jumlah Kejadian per Bulan',
                    style: TextStyle(
                        fontFamily: 'LiberationSans',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 160,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children:
                        chartData.map((d) => _buildBar(d, maxVal: 20)).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Lokasi Kejadian',
                    style: TextStyle(
                        fontFamily: 'LiberationSans',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 14),
                _buildLocationRow('Jl. Pancasila', '8 kejadian'),
                _buildDivider(),
                // NOTE: "5 keig lalu" is a typo in the original Figma. Preserved as-is per spec.
                _buildLocationRow('Jl. Melati', '5 keig lalu'),
                _buildDivider(),
                _buildLocationRow('Jl. Sudirman', '4 kejadian'),
                _buildDivider(),
                _buildLocationRow('Perum. Taman Indah', '3 kejadian'),
                _buildDivider(),
                _buildLocationRow('Lainnya', '2 kejadian'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(_ChartBar data, {required int maxVal}) {
    final heightFraction = data.value / maxVal;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${data.value}',
          style: const TextStyle(
              fontFamily: 'LiberationSans',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary),
        ),
        const SizedBox(height: 4),
        Container(
          width: 36,
          height: 110 * heightFraction,
          decoration: const BoxDecoration(
            color: AppColors.bluePrimary,
            borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 6),
        Text(data.month,
            style: const TextStyle(
                fontFamily: 'LiberationSans',
                fontSize: 11,
                color: AppColors.textMuted)),
      ],
    );
  }

  Widget _buildLocationRow(String location, String count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.location_on, size: 16, color: AppColors.redPrimary),
          const SizedBox(width: 8),
          Expanded(
              child: Text(location,
                  style: const TextStyle(
                      fontFamily: 'LiberationSans',
                      fontSize: 13,
                      color: AppColors.textPrimary))),
          Text(count,
              style: const TextStyle(
                  fontFamily: 'LiberationSans',
                  fontSize: 12,
                  color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildDivider() =>
      Container(height: 1, color: const Color(0xFFF1F5F9));
}

class _ChartBar {
  final String month;
  final int value;
  _ChartBar({required this.month, required this.value});
}