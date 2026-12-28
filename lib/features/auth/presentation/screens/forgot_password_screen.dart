import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api/api_client.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _id = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  bool _sent = false;
  String _info = '';

  Future<void> _submit() async {
    try {
      if (!_sent) {
        final devOtp = await ApiClient.forgotPassword(_id.text.trim());
        if (mounted) {
          setState(() {
            _sent = true;
            _info = devOtp == null ? 'Kode OTP sudah dikirim.' : 'Mode uji, kode OTP: $devOtp';
          });
        }
      } else {
        await ApiClient.recoverPassword(_id.text.trim(), _otp.text.trim(), _password.text);
        if (mounted) context.go('/login');
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _info = e.message);
    }
  }

  @override
  void dispose() {
    _id.dispose();
    _otp.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lupa Password')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        TextField(controller: _id, decoration: const InputDecoration(labelText: 'Nomor HP atau email')),
        if (_sent) ...[
          TextField(controller: _otp, decoration: const InputDecoration(labelText: 'Kode OTP')),
          TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password baru (min. 8 karakter)')),
        ],
        const SizedBox(height: 16),
        Text(_info),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _submit, child: Text(_sent ? 'Simpan password' : 'Kirim kode OTP')),
      ]),
    );
  }
}
