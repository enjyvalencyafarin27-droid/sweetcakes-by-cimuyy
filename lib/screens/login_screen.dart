import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(); final _password = TextEditingController();
  bool _loading = false; bool _register = false; String? _error;
  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      if (_register) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(email: _email.text.trim(), password: _password.text);
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: _email.text.trim(), password: _password.text);
      }
    } on FirebaseAuthException catch (e) { setState(() => _error = e.message ?? 'Autentikasi gagal.'); }
    catch (_) { setState(() => _error = 'Terjadi kesalahan. Periksa koneksi internet.'); }
    finally { if (mounted) setState(() => _loading = false); }
  }
  @override void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Icon(Icons.cake_rounded, size: 76, color: Color(0xFFE98BAA)), const SizedBox(height: 12),
    const Text('Sweetcakes Order', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
    const Text('Pesan kue manis dengan mudah', textAlign: TextAlign.center), const SizedBox(height: 28),
    TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email))),
    const SizedBox(height: 12), TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Kata sandi', prefixIcon: Icon(Icons.lock))),
    if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: const TextStyle(color: Colors.red))),
    const SizedBox(height: 20), FilledButton(onPressed: _loading ? null : _submit, child: _loading ? const CircularProgressIndicator() : Text(_register ? 'Daftar' : 'Login')),
    TextButton(onPressed: () => setState(() { _register = !_register; _error = null; }), child: Text(_register ? 'Sudah punya akun? Login' : 'Belum punya akun? Daftar')),
  ])))));
}
