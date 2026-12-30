import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() => runApp(const SecureVaultApp());

class SecureVaultApp extends StatelessWidget {
  const SecureVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Salauddin Secure Vault',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0A0E17),
      ),
      home: const AuthScreen(),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final LocalAuthentication _auth = LocalAuthentication();
  String _status = 'অ্যাপ আনলক করতে নিচের বাটনে চাপুন';

  Future<void> _authenticate() async {
    try {
      final bool canCheck = await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
      if (!canCheck) {
        if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VaultHomeScreen()));
        return;
      }
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: 'Salauddin Secure Vault আনলক করতে ফিঙ্গারপ্রিন্ট বা পিন দিন',
      );
      if (didAuthenticate && mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VaultHomeScreen()));
      }
    } catch (e) {
      setState(() => _status = 'ভেরিফিকেশন ব্যর্থ হয়েছে, আবার চেষ্টা করুন');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0E17), Color(0xFF132238)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00E5FF).withValues(alpha: 0.1),
                border: Border.all(color: const Color(0xFF00E5FF), width: 2),
              ),
              child: const Icon(Icons.fingerprint, size: 72, color: Color(0xFF00E5FF)),
            ),
            const SizedBox(height: 24),
            const Text('SALAUDDIN VAULT', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 8),
            Text(_status, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 36),
            FilledButton.icon(
              onPressed: _authenticate,
              icon: const Icon(Icons.lock_open),
              label: const Text('Unlock with Biometrics'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

class VaultHomeScreen extends StatefulWidget {
  const VaultHomeScreen({super.key});

  @override
  State<VaultHomeScreen> createState() => _VaultHomeScreenState();
}

class _VaultHomeScreenState extends State<VaultHomeScreen> {
  final _storage = const FlutterSecureStorage();
  final _controller = TextEditingController();
  String _savedNote = 'কোনো গোপন তথ্য এখনো সেভ করা হয়নি';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final val = await _storage.read(key: 'secret_note');
    if (val != null && val.isNotEmpty) setState(() => _savedNote = val);
  }

  Future<void> _saveData() async {
    if (_controller.text.trim().isEmpty) return;
    await _storage.write(key: 'secret_note', value: _controller.text.trim());
    _controller.clear();
    await _loadData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('AES-256 এনক্রিপশনে নিরাপদে সেভ হয়েছে!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Encrypted Secure Vault'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: const Color(0xFF161F30),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.shield, color: Color(0xFF00E5FF)),
                        SizedBox(width: 8),
                        Text('সুরক্ষিত ও এনক্রিপ্টেড তথ্য:', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00E5FF))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(_savedNote, style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'নতুন গোপন নোট বা পাসওয়ার্ড লিখুন',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saveData,
              icon: const Icon(Icons.save),
              label: const Text('Encrypt & Save'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
