// ignore_for_file: curly_braces_in_flow_control_structures

import 'dart:typed_data';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/services/dialer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/sigap_bottom_nav.dart';

// Satu gelembung percakapan: pesan pengguna, jawaban panduan, atau pesan teks dari asisten.
class _ChatItem {
  final bool fromUser;
  final String text;
  final String time;
  final Map<String, dynamic>? guidance;
  final String? note;

  Uint8List? image;

  _ChatItem._(this.fromUser, this.text, this.time, this.guidance, this.note);

  factory _ChatItem.user(String text) =>
      _ChatItem._(true, text, _now(), null, null);

  factory _ChatItem.bot(String text) =>
      _ChatItem._(false, text, _now(), null, null);

  factory _ChatItem.guidance(Map<String, dynamic> guidance, String? note) =>
      _ChatItem._(false, '', _now(), guidance, note);

  static String _now() {
    final t = DateTime.now();
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m WIB';
  }
}

class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  static const List<String> _topics = [
    'Pendarahan Hebat',
    'Resusitasi Jantung (CPR)',
    'Patah Tulang',
    'Korban Tidak Sadar',
    'Keracunan / Sengatan',
  ];

  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_ChatItem> _items = [];
  late final String _openedAt = _ChatItem.bot('').time;
  bool _sending = false;
  String? _activeTopic;

  final _speech = SpeechToText();
  final _tts = FlutterTts();
  final List<Map<String, String>> _history = [];
  Uint8List? _image;
  bool _listening = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _speech.cancel();
    _tts.stop();
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String raw, {String? topic, bool speakReply = false}) async {
    var text = raw.trim();
    if (_sending) return;
    final image = _image;
    if (image != null && text.length < 3) text = 'Apa yang harus dilakukan untuk kondisi di foto ini?';
    if (text.length < 3) {
      _snack('Tuliskan kondisi korban (minimal 3 huruf).');
      return;
    }
    setState(() {
      _items.add(_ChatItem.user(text)..image = image);
      _activeTopic = topic;
      _sending = true;
      _image = null;
      _input.clear();
    });
    _scrollDown();
    try {
      final res = await ApiClient.firstAidChat(text, history: _history, image: image);
      if (!mounted) return;
      final guidance = Map<String, dynamic>.from(res['guidance'] as Map);
      final spoken = _spokenText(guidance);
      _history
        ..add({'role': 'user', 'text': text})
        ..add({'role': 'model', 'text': spoken});
      if (_history.length > 6) _history.removeRange(0, _history.length - 6);
      setState(() => _items.add(_ChatItem.guidance(guidance, res['note'] as String?)));
      if (speakReply) _speak(spoken);
    } on ApiException catch (e) {
      if (mounted) setState(() => _items.add(_ChatItem.bot(e.message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
    _scrollDown();
  }

  String _spokenText(Map<String, dynamic> g) {
    final steps = List<Map<String, dynamic>>.from(g['steps'] as List);
    return [
      (g['answer'] as String?) ?? (g['topic'] as String),
      for (final s in steps) 'Langkah ${s['step']}. ${s['title']}. ${s['description']}',
    ].join('. ');
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.setLanguage('id-ID');
    await _tts.setSpeechRate(0.5);
    await _tts.speak(text);
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    await _tts.stop();
    final ready = await _speech.initialize(
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') && mounted) {
          setState(() => _listening = false);
        }
      },
      onError: (_) {
        if (!mounted) return;
        setState(() => _listening = false);
        _snack('Suara tidak terdengar. Coba lagi atau ketik.');
      },
    );
    if (!mounted) return;
    if (!ready) {
      _snack('Pengenalan suara tidak tersedia. Periksa izin mikrofon.');
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      localeId: 'id_ID',
      onResult: (result) {
        if (!mounted) return;
        _input.text = result.recognizedWords;
        if (result.finalResult) {
          setState(() => _listening = false);
          _send(result.recognizedWords, speakReply: true);
        }
      },
    );
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil foto'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera)),
          ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Foto dikirim ke layanan AI (Google) untuk dianalisis.',
                  style: TextStyle(fontSize: 11))),
        ]),
      ),
    );
    if (source == null) return;
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1280, imageQuality: 75);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 4 * 1024 * 1024) {
        _snack('Foto terlalu besar (maksimal 4 MB).');
        return;
      }
      if (mounted) setState(() => _image = bytes);
    } catch (_) {
      _snack('Tidak dapat membuka kamera atau galeri.');
    }
  }

  Future<void> _call112() async {
    final ok = await dial('112');
    if (!ok && mounted) _snack('Tidak dapat membuka aplikasi telepon. Hubungi 112 / 119.');
  }

  @override
  Widget build(BuildContext context) {
    final name = (Session.user?['full_name'] as String?) ?? 'S';
    final initial = name.isEmpty ? 'S' : name.substring(0, 1).toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.bgLavender,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            Padding(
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
                  Stack(children: [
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
                                color: AppColors.redPrimary,
                                shape: BoxShape.circle))),
                  ]),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFFFFDDBB),
                      child: Text(initial,
                          style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF7C4A00))),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kartu asisten
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                                color: AppColors.blueSurface1,
                                borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.smart_toy_outlined,
                                color: AppColors.bluePrimary, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text('Asisten P3K SIGAP',
                                        style: TextStyle(
                                            fontFamily: 'PlusJakartaSans',
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary)),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                          color: AppColors.redPrimary,
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                      child: const Text('112',
                                          style: TextStyle(
                                              fontFamily: 'PlusJakartaSans',
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                    'Panduan pertolongan pertama • Hubungi 112/119 untuk keadaan darurat',
                                    style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 11,
                                        color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Topik
                    const Row(
                      children: [
                        Expanded(
                          child: Text('TOPIK DARURAT MEDIS CEPAT (P3K)',
                              style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMuted)),
                        ),
                        Text('Geser',
                            style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 11,
                                color: AppColors.bluePrimary)),
                        SizedBox(width: 4),
                        Icon(Icons.chevron_right,
                            size: 14, color: AppColors.bluePrimary),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final t in _topics)
                            _buildTopic(t, _activeTopic == t),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Percakapan
                    _buildBotMessage(
                      'Halo! Saya asisten P3K SIGAP. Jelaskan kondisi korban atau pilih topik di atas. Dalam keadaan darurat, hubungi 112/119 lebih dulu.',
                      _openedAt,
                    ),
                    for (final item in _items) ...[
                      const SizedBox(height: 10),
                      if (item.fromUser)
                        ...[
                        if (item.image != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.memory(item.image!, width: 180, fit: BoxFit.cover),
                              ),
                            ),
                          ),
                        _buildUserMessage(item.text, item.time),
                      ]
                      else if (item.guidance != null)
                        _buildGuidanceCard(item)
                      else
                        _buildBotMessage(item.text, item.time),
                    ],
                    if (_sending) ...[
                      const SizedBox(height: 10),
                      _buildBotMessage('Menyiapkan panduan...', ''),
                    ],

                    const SizedBox(height: 14),

                    _buildComposer(),

                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),

            SigapBottomNav(
              currentIndex: 1,
              onTap: (i) {
                if (i == 0) {
                  context.go('/home');
                } else if (i == 2)
                  context.push('/camera');
                else if (i == 3)
                  context.push('/community');
                else if (i == 4) context.push('/history');
              },
              variant: SigapNavVariant.home,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopic(String label, bool isActive) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => _send(label, topic: label),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? AppColors.redPrimary : Colors.white,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
                color:
                    isActive ? AppColors.redPrimary : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isActive) ...[
                const Icon(Icons.check, size: 12, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Text(label,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? Colors.white : AppColors.textSecondarySlate,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBotMessage(String text, String time) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
                color: AppColors.blueSurface1, shape: BoxShape.circle),
            child: const Icon(Icons.smart_toy_outlined,
                color: AppColors.bluePrimary, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                      bottomRight: Radius.circular(14),
                    ),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(text,
                      style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          height: 1.5)),
                ),
                if (time.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(time,
                      style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10,
                          color: AppColors.textMuted)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserMessage(String text, String time) {
    return Align(
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 280),
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: AppColors.bluePrimary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
            ),
            child: Text(text,
                style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13,
                    color: Colors.white,
                    height: 1.5)),
          ),
          const SizedBox(height: 4),
          Text('$time • Terkirim',
              style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 10,
                  color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildGuidanceCard(_ChatItem item) {
    final g = item.guidance!;
    final priority = g['priority'] as int;
    final steps = List<Map<String, dynamic>>.from(g['steps'] as List);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: priority == 1
                          ? AppColors.redSurface1
                          : AppColors.blueSurface1,
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(
                      priority == 1
                          ? 'Tindakan Darurat Prioritas 1'
                          : 'Panduan Umum',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: priority == 1
                              ? AppColors.redPrimary
                              : AppColors.bluePrimary)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: AppColors.blueSurface1,
                      borderRadius: BorderRadius.circular(6)),
                  child: const Text('Pertolongan Pertama',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.bluePrimary)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              g['topic'] as String,
              style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
          ),
          if (g['answer'] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Text(g['answer'] as String,
                  style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.5)),
            ),
          Row(children: [
            TextButton.icon(
                onPressed: () => _speak(_spokenText(g)),
                icon: const Icon(Icons.volume_up, size: 16),
                label: const Text('Bacakan')),
            TextButton.icon(
                onPressed: () => _tts.stop(),
                icon: const Icon(Icons.stop, size: 16),
                label: const Text('Berhenti')),
          ]),
          for (final s in steps)
            _buildStep(
                s['step'] as int, s['title'] as String, s['description'] as String),
          Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: _call112,
                icon: const Icon(Icons.phone, size: 16),
                label: const Text('Hubungi 112',
                    style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.redPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100)),
                  elevation: 0,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(Icons.info_outline,
                      size: 12, color: AppColors.textMuted),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                      '${item.time} • ${item.note ?? 'Panduan umum, bukan pengganti tenaga medis.'}',
                      style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10,
                          color: AppColors.textMuted)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(int number, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
                color: AppColors.redPrimary, shape: BoxShape.circle),
            child: Center(
              child: Text('$number',
                  style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(desc,
                    style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        color: AppColors.textSecondarySlate,
                        height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer() {
    return Column(
      children: [
        if (_image != null)
          Row(children: [
            Image.memory(_image!, width: 56, height: 56, fit: BoxFit.cover),
            const SizedBox(width: 8),
            const Expanded(child: Text('Foto siap dikirim', style: TextStyle(fontSize: 12))),
            IconButton(onPressed: () => setState(() => _image = null), icon: const Icon(Icons.close)),
          ]),
        if (_listening)
          const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text('Mendengarkan... bicaralah', style: TextStyle(fontSize: 12))),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    const Icon(Icons.edit_outlined,
                        size: 18, color: AppColors.textMuted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _input,
                        enabled: !_sending,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (v) => _send(v),
                        style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'Ketik gejala atau situasi...',
                          hintStyle: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 13,
                              color: AppColors.textMuted),
                          filled: false,
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Kirim foto',
              onPressed: _sending ? null : _pickImage,
              icon: const Icon(Icons.add_a_photo_outlined, color: AppColors.textSecondarySlate),
            ),
            GestureDetector(
              onTap: _sending ? null : _toggleMic,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE2E8F0))),
                child: Icon(_listening ? Icons.stop : Icons.mic,
                    color: _listening ? AppColors.redPrimary : AppColors.textSecondarySlate,
                    size: 22),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _sending ? null : () => _send(_input.text),
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                    color: AppColors.redPrimary, shape: BoxShape.circle),
                child: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Panduan ini bersifat umum. Dalam keadaan darurat, hubungi 112/119.',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              color: AppColors.textMuted),
        ),
      ],
    );
  }
}