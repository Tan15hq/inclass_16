import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

final _accent = Color(0xFF486581);

typedef OnRegistered = void Function(User user);

class RegisterForm extends StatefulWidget {
  final OnRegistered onRegistered;
  const RegisterForm({super.key, required this.onRegistered});
  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _auth = FirebaseAuth.instance;
  bool _loading = false;
  bool _ob = true;

  String _friendlyMessageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'That email is already registered. Try signing in.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Password too weak. Use 6+ characters.';
      default:
        return e.message ?? 'Registration failed.';
    }
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: _email.text.trim(), password: _pass.text);
      widget.onRegistered(cred.user!);
    } on FirebaseAuthException catch (e) {
      final msg = _friendlyMessageFor(e);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: _loading,
      child: Form(
        key: _form,
        child: Column(
          children: [
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter email';
                if (!v.contains('@')) return 'Enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pass,
              obscureText: _ob,
              decoration: InputDecoration(
                labelText: 'Password (min 6)',
                suffixIcon: IconButton(onPressed: () => setState(() => _ob = !_ob), icon: Icon(_ob ? Icons.visibility : Icons.visibility_off)),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter password';
                if (v.length < 6) return 'Password must be 6+ chars';
                return null;
              },
            ),
            const SizedBox(height: 18),
            _loading ? const CircularProgressIndicator() : ElevatedButton(onPressed: _register, child: const Text('Register')),
          ],
        ),
      ),
    );
  }
}
