import 'package:flutter/material.dart';
import 'shared/ams_screen.dart';

class LoginScreen extends StatefulWidget {
  final Future<void> Function(String username, String password)? onLogin;
  const LoginScreen({super.key, this.onLogin});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true, _busy = false;
  @override
  void dispose() { _username.dispose(); _password.dispose(); super.dispose(); }
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.onLogin == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login API will be connected in the services integration step.'))); return; }
    setState(() => _busy = true);
    try { await widget.onLogin!(_username.text.trim(), _password.text); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor: amsBg, body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [const SizedBox(height: 22), Center(child: Container(width: 72, height: 72, decoration: BoxDecoration(color: amsBlue, borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.fact_check_rounded, color: Colors.white, size: 38))), const SizedBox(height: 22), const Text('Welcome back', textAlign: TextAlign.center, style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: amsNavy)), const SizedBox(height: 7), const Text('Sign in to your attendance account', textAlign: TextAlign.center, style: TextStyle(color: amsMuted)), const SizedBox(height: 30), AmsCard(child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [const Text('Username', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8), TextFormField(controller: _username, decoration: _decoration('Enter your username', Icons.person_outline), validator: (v) => v == null || v.trim().isEmpty ? 'Username is required' : null), const SizedBox(height: 18), const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8), TextFormField(controller: _password, obscureText: _hide, decoration: _decoration('Enter your password', Icons.lock_outline).copyWith(suffixIcon: IconButton(onPressed: () => setState(() => _hide = !_hide), icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined))), validator: (v) => v == null || v.isEmpty ? 'Password is required' : null), const SizedBox(height: 24), SizedBox(height: 50, child: FilledButton(onPressed: _busy ? null : _submit, style: FilledButton.styleFrom(backgroundColor: amsBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: _busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Sign In', style: TextStyle(fontWeight: FontWeight.w700))))]))), const SizedBox(height: 18), const Text('Secure access for Admin, Teacher and Student', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: amsMuted))]))))));
  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: amsMuted), filled: true, fillColor: amsBg, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15));
}
