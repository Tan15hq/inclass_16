import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

final _accent = Color(0xFF486581);
final _mutedText = Color(0xFF5B5B5B);

typedef OnSignedIn = void Function(User user);

class SignInForm extends StatefulWidget {
  final OnSignedIn onSignedIn;
  const SignInForm({super.key, required this.onSignedIn});
  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _form = GlobalKey<FormState>();
  final _emailCtl = TextEditingController();
  final _passCtl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  final _auth = FirebaseAuth.instance;

  String _friendlyMessageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found. Sign up to continue.';
      case 'wrong-password':
        return 'Incorrect password. Try again.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return e.message ?? 'Sign-in failed.';
    }
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: _emailCtl.text.trim(), password: _passCtl.text);
      widget.onSignedIn(cred.user!);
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
    _emailCtl.dispose();
    _passCtl.dispose();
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
              controller: _emailCtl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter email';
                if (!v.contains('@')) return 'Enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passCtl,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off)),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter password';
                return null;
              },
            ),
            const SizedBox(height: 18),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _signIn,
                    child: const Text('Sign In'),
                  ),
            const SizedBox(height: 12),
            TextButton(
                onPressed: () async {
                  final email = _emailCtl.text.trim();
                  if (email.isEmpty || !email.contains('@')) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Enter a valid email to reset password')));
                    return;
                  }
                  await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset email sent')));
                },
                child: const Text('Forgot password?')),
          ],
        ),
      ),
    );
  }
}
