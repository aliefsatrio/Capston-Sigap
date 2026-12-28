import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/sigap_bottom_nav.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _months = [];
  List<Map<String, dynamic>> _locations = [];
  String? _error;
  bool _loading = true;

  Future<void> _load() async {
    try {
      final reports = await ApiClient.myReports();
      final stats = await ApiClient.statsSummary();
      if (!mounted) return;
      setState(() {
        _reports = reports;
        _months = List<Map<String, dynamic>>.from(stats['months'] as List);
        _locations = List<Map<String, dynamic>>.from(stats['locations'] as List);
        _error = null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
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
    const status = {
      'pending_verification': 'Menunggu verifikasi',
      'published': 'Terverifikasi',
      'rejected': 'Ditolak',
    };
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        if (_error != null) Text(_error!),
        if (_error == null && _reports.isEmpty) const Text('Belum ada riwayat laporan.'),
        for (final r in _reports)
          Card(
            child: ListTile(
              leading: Image.network('${r['image_url']}',
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image)),
              title: Text('${r['category']}'),
              subtitle: Text(
                  '${r['description']}\n${'${r['created_at']}'.split('T').first} • ${status[r['status']] ?? r['status']}',
                  maxLines: 3),
            ),
          ),
      ]),
    );
  }

  Widget _buildStatistikTab() {
    const names = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
    final chartData = [
      for (final m in _months)
        _ChartBar(
            month: names[int.parse('${m['month']}'.substring(5, 7)) - 1], value: m['total'] as int),
    ];
    final maxVal = chartData.fold<int>(1, (max, d) => d.value > max ? d.value : max);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Jumlah Kejadian per Bulan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: chartData.map((d) => _buildBar(d, maxVal: maxVal)).toList(),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Lokasi Kejadian', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        if (_locations.isEmpty) const Text('Belum ada data.'),
        for (final l in _locations) _buildLocationRow('${l['address']}', '${l['total']} kejadian'),
      ]),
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
}

class _ChartBar {
  final String month;
  final int value;
  _ChartBar({required this.month, required this.value});
}
