import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  final _users = UserService();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool isRegistering = false;
  bool isLoading = false;

  Future<void> submit() async {
    final email = _email.text.trim();
    final password = _password.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Email and password are required.');
      return;
    }
    if (!email.contains('@')) {
      showMessage('Enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      showMessage('Password must have at least 6 characters.');
      return;
    }

    setState(() => isLoading = true);

    try {
      if (isRegistering) {
        final credential = await _auth.register(
          email,
          password,
        );
        final user = credential.user!;
        try {
          await _users.createProfile(
            uid: user.uid,
            name: _name.text,
            email: email,
          );
        } catch (_) {
          // Avoid leaving an account without a profile.
          await user.delete();
          rethrow;
        }
      } else {
        await _auth.login(email, password);
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('Auth error: ${e.code} - ${e.message}');
      showMessage('Auth error: ${e.code}');
    } catch (e) {
      debugPrint('Other error: $e');
      showMessage('Error: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isRegistering ? 'Register' : 'Login'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            if (isRegistering) ...[
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                ),
              ),
            ],
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
              ),
            ),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : submit,
              child: Text(
                isLoading
                    ? 'Please wait...'
                    : isRegistering
                        ? 'Create Account'
                        : 'Login',
              ),
            ),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() {
                        isRegistering = !isRegistering;
                      });
                    },
              child: Text(
                isRegistering
                    ? 'Already registered? Login'
                    : 'Create a new account',
              ),
            ),
          ],
        ),
      ),
    );
  }
}