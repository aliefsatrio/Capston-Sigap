import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/sigap_bottom_nav.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _selectedCategory = 'Semua';

  final List<String> _categories = [
    'Semua',
    'Kecelakaan',
    'Kebakaran',
    'Bencana Alam',
    'Medis Darurat',
    'Kriminalitas',
  ];

  late List<_FeedPost> _posts;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _posts = [
      _FeedPost(
        id: '1',
        author: 'Warga Tegal',
        avatarText: 'W',
        avatarBg: const Color(0xFFEAEDFF),
        avatarTextColor: AppColors.bluePrimary,
        timeLocation: '2 jam yang lalu • 1,2 km',
        category: 'Kecelakaan',
        categoryColor: AppColors.redPrimary,
        categoryBg: const Color(0xFFFFEBEA),
        title: 'Kecelakaan di Jl. Pancasila',
        description:
            'Terjadi kecelakaan motor dan mobil di Jl. Pancasila arah kota. Mohon hindari jalur ini sementara waktu.',
        hasImage: true,
        upvotes: 120,
        downvotes: 15,
        reports: 2,
        comments: [
          _CommentItem(
            author: 'Ahmad Fauzi',
            avatarText: 'A',
            avatarBg: const Color(0xFFFEF3C7),
            time: '1 jam yang lalu',
            text: 'Polisi dan ambulans RSUD sudah tiba di lokasi belum ya?',
          ),
          _CommentItem(
            author: 'Budi Santoso',
            avatarText: 'B',
            avatarBg: const Color(0xFFD1FAE5),
            time: '45 menit yang lalu',
            text: 'Sudah ada petugas kepolisian mengamankan arus lalu lintas.',
          ),
        ],
      ),
      _FeedPost(
        id: '2',
        author: 'Rizky_07',
        avatarText: 'R',
        avatarBg: const Color(0xFFD1FAE5),
        avatarTextColor: const Color(0xFF059669),
        timeLocation: '4 jam yang lalu • 2,5 km',
        category: 'Bencana Alam',
        categoryColor: const Color(0xFFD97706),
        categoryBg: const Color(0xFFFEF3C7),
        title: 'Banjir di Perumahan Taman Indah',
        description:
            'Air sudah mulai naik sekitar 30 cm. Hati-hati yang melintas bagi kendaraan roda dua.',
        hasImage: false,
        upvotes: 45,
        downvotes: 2,
        reports: 0,
        comments: [
          _CommentItem(
            author: 'Siti Rahma',
            avatarText: 'S',
            avatarBg: const Color(0xFFFFEBEA),
            time: '2 jam yang lalu',
            text: 'Tim Damkar sedang bersiap bantu perahu karet untuk evakuasi warga lansia.',
          ),
        ],
      ),
      _FeedPost(
        id: '3',
        author: 'Damkar Peduli',
        avatarText: 'D',
        avatarBg: const Color(0xFFFFEBEA),
        avatarTextColor: AppColors.redPrimary,
        timeLocation: '5 jam yang lalu • 3,1 km',
        category: 'Kebakaran',
        categoryColor: AppColors.redPrimary,
        categoryBg: const Color(0xFFFFEBEA),
        title: 'Kebakaran Ruko di Jl. Gajah Mada',
        description:
            'Muncul kobaran api dan asap tebal dari ruko elektronik. 3 unit mobil Damkar sedang melakukan pemadaman.',
        hasImage: true,
        upvotes: 88,
        downvotes: 1,
        reports: 0,
        comments: [
          _CommentItem(
            author: 'Hendra_W',
            avatarText: 'H',
            avatarBg: const Color(0xFFEAEDFF),
            time: '3 jam yang lalu',
            text: 'Semoga api lekas padam dan tidak merambat ke bangunan lain.',
          ),
        ],
      ),
      _FeedPost(
        id: '4',
        author: 'Klinik Sehat',
        avatarText: 'K',
        avatarBg: const Color(0xFFDCFCE7),
        avatarTextColor: const Color(0xFF16A34A),
        timeLocation: '6 jam yang lalu • 0,8 km',
        category: 'Medis Darurat',
        categoryColor: const Color(0xFF16A34A),
        categoryBg: const Color(0xFFDCFCE7),
        title: 'Bantuan Ambulans Lansia Sakit Menurun',
        description:
            'Warga membutuhkan rujukan darurat ke IGD Rumah Sakit terdekat di Jl. Ki Gede Sebayu.',
        hasImage: false,
        upvotes: 34,
        downvotes: 0,
        reports: 0,
        comments: [
          _CommentItem(
            author: 'dr. Satrio',
            avatarText: 'D',
            avatarBg: const Color(0xFFFEF3C7),
            time: '5 jam yang lalu',
            text: 'Ambulans Rumah Sakit Kardinah sudah meluncur ke titik penjemputan.',
          ),
        ],
      ),
      _FeedPost(
        id: '5',
        author: 'Patroli Warga',
        avatarText: 'P',
        avatarBg: const Color(0xFFEAEDFF),
        avatarTextColor: AppColors.bluePrimary,
        timeLocation: '8 jam yang lalu • 4,0 km',
        category: 'Kriminalitas',
        categoryColor: const Color(0xFF2563EB),
        categoryBg: const Color(0xFFDBEAFE),
        title: 'Percobaan Pencurian Motor Digagalkan',
        description:
            'Warga bersama Babinkamtibmas berhasil mengamankan pelaku curanmor di parkiran minimarket.',
        hasImage: false,
        upvotes: 95,
        downvotes: 3,
        reports: 0,
        comments: [
          _CommentItem(
            author: 'Yusuf_Tgl',
            avatarText: 'Y',
            avatarBg: const Color(0xFFD1FAE5),
            time: '7 jam yang lalu',
            text: 'Mantap respon cepat dari warga dan polisi setempat.',
          ),
        ],
      ),
    ];
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<_FeedPost> get _filteredPosts {
    if (_selectedCategory == 'Semua') {
      return _posts;
    }
    return _posts.where((p) => p.category == _selectedCategory).toList();
  }

  void _handleUpvote(int index) {
    setState(() {
      final post = _posts[index];
      if (post.isUpvoted) {
        post.isUpvoted = false;
        post.upvotes--;
      } else {
        post.isUpvoted = true;
        post.upvotes++;
        if (post.isDownvoted) {
          post.isDownvoted = false;
          post.downvotes--;
        }
      }
    });
  }

  void _handleDownvote(int index) {
    setState(() {
      final post = _posts[index];
      if (post.isDownvoted) {
        post.isDownvoted = false;
        post.downvotes--;
      } else {
        post.isDownvoted = true;
        post.downvotes++;
        if (post.isUpvoted) {
          post.isUpvoted = false;
          post.upvotes--;
        }
      }
    });
  }

  void _handleReport(int index) {
    String selectedReason = 'Informasi Palsu / Hoax';
    final reasons = [
      'Informasi Palsu / Hoax',
      'Lokasi Tidak Sesuai',
      'Foto / Bukti Tidak Valid',
      'Spam atau Provokasi',
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.report_problem_outlined,
                      color: AppColors.redPrimary, size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    'Laporkan Postingan',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Laporan warga membantu SIGAP memverifikasi keaslian info dan menandai laporan palsu.',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: AppColors.textSecondarySlate,
                ),
              ),
              const SizedBox(height: 16),
              ...reasons.map((r) {
                final isSelected = selectedReason == r;
                return InkWell(
                  onTap: () => setSheetState(() => selectedReason = r),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: isSelected
                              ? AppColors.redPrimary
                              : AppColors.textMuted,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          r,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      final post = _posts[index];
                      post.reports++;
                      post.isReported = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Laporan "$selectedReason" terkirim. Postingan ditandai untuk verifikasi.'),
                        backgroundColor: AppColors.redPrimary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.redPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Kirim Laporan',
                    style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCommentsSheet(int index) {
    final post = _posts[index];
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10, bottom: 6),
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.chat_bubble_outline_rounded,
                          size: 20, color: AppColors.bluePrimary),
                      const SizedBox(width: 8),
                      Text(
                        'Komentar (${post.comments.length})',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                // Comments list
                Flexible(
                  child: post.comments.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36),
                          child: Column(
                            children: [
                              Icon(Icons.forum_outlined,
                                  size: 40, color: AppColors.textMuted),
                              SizedBox(height: 10),
                              Text(
                                'Belum ada komentar',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Jadilah warga pertama yang menanggapi laporan ini.',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: post.comments.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (_, cIdx) {
                            final c = post.comments[cIdx];
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: c.avatarBg,
                                  child: Text(
                                    c.avatarText,
                                    style: const TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      color: AppColors.bluePrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              c.author,
                                              style: const TextStyle(
                                                fontFamily: 'PlusJakartaSans',
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              c.time,
                                              style: const TextStyle(
                                                fontFamily: 'PlusJakartaSans',
                                                fontSize: 11,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          c.text,
                                          style: const TextStyle(
                                            fontFamily: 'LiberationSans',
                                            fontSize: 13,
                                            color: AppColors.textPrimary,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                // Input bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: commentController,
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Tulis komentar sebagai Warga...',
                            hintStyle: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF1F5F9),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.send_rounded,
                            color: AppColors.bluePrimary),
                        onPressed: () {
                          final text = commentController.text.trim();
                          if (text.isNotEmpty) {
                            setSheetState(() {
                              post.comments.add(_CommentItem(
                                author: 'Saya',
                                avatarText: 'S',
                                avatarBg: const Color(0xFFEAEDFF),
                                time: 'Baru saja',
                                text: text,
                              ));
                              commentController.clear();
                            });
                            setState(() {});
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleShare(int index) {
    final post = _posts[index];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tautan postingan "${post.title}" disalin ke clipboard.'),
        backgroundColor: AppColors.bluePrimary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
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
                  const Text(
                    'Komunitas',
                    style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 14),
                  TabBar(
                    controller: _tabController,
                    labelStyle: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                    unselectedLabelStyle: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w400),
                    labelColor: AppColors.bluePrimary,
                    unselectedLabelColor: AppColors.textMuted,
                    indicatorColor: AppColors.bluePrimary,
                    indicatorWeight: 2.5,
                    tabs: const [Tab(text: 'Feed'), Tab(text: 'Peta')],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildFeedTab(),
                  _buildMapTab(),
                ],
              ),
            ),
            SigapBottomNav(
              currentIndex: 3,
              onTap: (i) {
                if (i == 0) {
                  context.go('/home');
                } else if (i == 1) {
                  context.push('/first-aid');
                } else if (i == 2) {
                  context.push('/camera');
                } else if (i == 4) {
                  context.push('/history');
                }
              },
              variant: SigapNavVariant.home,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Row(
        children: [
          const Text(
            'Kategori',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategory = cat),
                      borderRadius: BorderRadius.circular(8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color:
                              isSelected ? AppColors.redPrimary : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.redPrimary
                                : const Color(0xFFE2E8F0),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: isSelected ? 0.08 : 0.03),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedTab() {
    final filteredPosts = _filteredPosts;

    return Column(
      children: [
        // Category filter bubbles (like image 3)
        _buildCategoryFilter(),

        Expanded(
          child: filteredPosts.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inbox_outlined,
                            size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada laporan untuk "$_selectedCategory"',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih kategori lain atau tunggu laporan terbaru dari warga.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
                  itemCount: filteredPosts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (ctx, i) {
                    final post = filteredPosts[i];
                    final originalIndex = _posts.indexOf(post);
                    return _buildPostCard(originalIndex);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPostCard(int index) {
    final post = _posts[index];
    final isHoaxSuspected = post.isHoaxSuspected;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: post.avatarBg,
                  child: Text(
                    post.avatarText,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontWeight: FontWeight.w700,
                      color: post.avatarTextColor,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author,
                        style: const TextStyle(
                            fontFamily: 'LiberationSans',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary),
                      ),
                      Text(
                        post.timeLocation,
                        style: const TextStyle(
                            fontFamily: 'LiberationSans',
                            fontSize: 12,
                            color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                // Badge Status Hoax / Bukan Hoax
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isHoaxSuspected
                        ? const Color(0xFFFFEBEA)
                        : const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    isHoaxSuspected ? 'Diduga Hoax' : 'Bukan Hoax',
                    style: TextStyle(
                      fontFamily: 'LiberationSans',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isHoaxSuspected
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF059669),
                    ),
                  ),
                ),
                Tooltip(
                  message: 'Laporkan Postingan',
                  child: GestureDetector(
                    onTap: () => _handleReport(index),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Icon(
                        post.isReported ? Icons.error : Icons.error_outline,
                        size: 22,
                        color: AppColors.redPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Title & Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.title,
                  style: const TextStyle(
                      fontFamily: 'LiberationSans',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  post.description,
                  style: const TextStyle(
                      fontFamily: 'LiberationSans',
                      fontSize: 13,
                      color: AppColors.textSecondarySlate,
                      height: 1.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Photo preview (if has image)
          if (post.hasImage)
            Container(
              height: 160,
              width: double.infinity,
              color: const Color(0xFF64748B),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.two_wheeler,
                      size: 54, color: Colors.white54),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.camera_alt,
                              size: 12, color: Colors.white70),
                          SizedBox(width: 4),
                          Text('Foto Kejadian',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Action bar (Upvote, Downvote, Komentar, dan Share)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Row(
              children: [
                // Upvote Button
                InkWell(
                  onTap: () => _handleUpvote(index),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          post.isUpvoted
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_upward_outlined,
                          size: 18,
                          color: post.isUpvoted
                              ? AppColors.bluePrimary
                              : AppColors.textSecondarySlate,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.upvotes}',
                          style: TextStyle(
                            fontFamily: 'LiberationSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: post.isUpvoted
                                ? AppColors.bluePrimary
                                : AppColors.textSecondarySlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // Downvote Button
                InkWell(
                  onTap: () => _handleDownvote(index),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          post.isDownvoted
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_downward_outlined,
                          size: 18,
                          color: post.isDownvoted
                              ? AppColors.redPrimary
                              : AppColors.textSecondarySlate,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.downvotes}',
                          style: TextStyle(
                            fontFamily: 'LiberationSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: post.isDownvoted
                                ? AppColors.redPrimary
                                : AppColors.textSecondarySlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // Komentar Button
                InkWell(
                  onTap: () => _showCommentsSheet(index),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 17,
                          color: AppColors.textSecondarySlate,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${post.comments.length}',
                          style: const TextStyle(
                            fontFamily: 'LiberationSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondarySlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // Share Button
                InkWell(
                  onTap: () => _handleShare(index),
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.share_outlined,
                        size: 20, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapTab() {
    return Stack(
      children: [
        // Map background
        Positioned.fill(
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 14, 20, 90),
            decoration: BoxDecoration(
              color: const Color(0xFFE8EEF5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              child: CustomPaint(painter: _CommunityMapPainter()),
            ),
          ),
        ),

        // Filter pills
        Positioned(
          top: 24,
          left: 32,
          right: 32,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Semua', 'Bencana', 'Kecelakaan', 'Lainnya'].map((f) {
                final isSelected = f == 'Semua';
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.bluePrimary : Colors.white,
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 6)
                      ],
                    ),
                    child: Text(
                      f,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondarySlate,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Bottom card
        Positioned(
          bottom: 100,
          left: 32,
          right: 32,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                      color: const Color(0xFF607D8B),
                      borderRadius: BorderRadius.circular(10)),
                  child:
                      const Icon(Icons.image, color: Colors.white38, size: 24),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kecelakaan',
                          style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.redPrimary)),
                      Text('Jl. Pancasila, Tegal',
                          style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      Text('2 jam yang lalu',
                          style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11,
                              color: AppColors.textMuted)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CommentItem {
  final String author;
  final String avatarText;
  final Color avatarBg;
  final String time;
  final String text;

  _CommentItem({
    required this.author,
    required this.avatarText,
    required this.avatarBg,
    required this.time,
    required this.text,
  });
}

class _FeedPost {
  final String id;
  final String author;
  final String avatarText;
  final Color avatarBg;
  final Color avatarTextColor;
  final String timeLocation;
  final String category;
  final Color categoryColor;
  final Color categoryBg;
  final String title;
  final String description;
  final bool hasImage;
  int upvotes;
  int downvotes;
  int reports;
  bool isUpvoted;
  bool isDownvoted;
  bool isReported;
  List<_CommentItem> comments;

  _FeedPost({
    required this.id,
    required this.author,
    required this.avatarText,
    required this.avatarBg,
    required this.avatarTextColor,
    required this.timeLocation,
    required this.category,
    required this.categoryColor,
    required this.categoryBg,
    required this.title,
    required this.description,
    this.hasImage = false,
    this.upvotes = 0,
    this.downvotes = 0,
    this.reports = 0,
    this.isUpvoted = false,
    this.isDownvoted = false,
    this.isReported = false,
    List<_CommentItem>? comments,
  }) : comments = comments ?? [];

  bool get isHoaxSuspected => downvotes >= 10 || reports >= 1;
}

//gamabr isi peta
class _CommunityMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = const Color(0xFFE8F0FE));

    // Roads
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 10;
    canvas.drawLine(Offset(0, size.height * 0.4),
        Offset(size.width, size.height * 0.4), road);
    canvas.drawLine(Offset(0, size.height * 0.7),
        Offset(size.width, size.height * 0.7), road);
    canvas.drawLine(Offset(size.width * 0.3, 0),
        Offset(size.width * 0.3, size.height), road);
    canvas.drawLine(Offset(size.width * 0.65, 0),
        Offset(size.width * 0.65, size.height), road);

    final block = Paint()..color = const Color(0xFFCFD8DC);
    canvas.drawRect(
        Rect.fromLTWH(10, 60, size.width * 0.25, size.height * 0.3), block);
    canvas.drawRect(
        Rect.fromLTWH(
            size.width * 0.35, 60, size.width * 0.25, size.height * 0.3),
        block);
    canvas.drawRect(
        Rect.fromLTWH(
            size.width * 0.7, 60, size.width * 0.28, size.height * 0.3),
        block);

    // Markers
    _drawCircleMarker(canvas, Offset(size.width * 0.2, size.height * 0.4),
        const Color(0xFFE53935));
    _drawCircleMarker(canvas, Offset(size.width * 0.5, size.height * 0.3),
        const Color(0xFF2563EB));
    _drawCircleMarker(canvas, Offset(size.width * 0.75, size.height * 0.6),
        const Color(0xFF10B981));
    _drawCircleMarker(canvas, Offset(size.width * 0.35, size.height * 0.75),
        const Color(0xFFF59E0B));

    // User
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.55), 25,
        Paint()..color = AppColors.bluePrimary.withValues(alpha: 0.15));
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.55), 10,
        Paint()..color = AppColors.bluePrimary);
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.55), 6,
        Paint()..color = Colors.white);
  }

  void _drawCircleMarker(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(center, 14, Paint()..color = color);
    canvas.drawCircle(center, 8, Paint()..color = Colors.white);
    canvas.drawCircle(center, 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
