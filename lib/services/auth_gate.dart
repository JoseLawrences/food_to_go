import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../viewmodels/food_to_go_viewmodel.dart';
import '../views/home_screen.dart';
import '../views/login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return _SignedInShell(
            key: ValueKey(snapshot.data!.uid),
            uid: snapshot.data!.uid,
          );
        }
        return const LoginScreen();
      },
    );
  }
}

class _SignedInShell extends StatefulWidget {
  final String uid;
  const _SignedInShell({super.key, required this.uid});

  @override
  State<_SignedInShell> createState() => _SignedInShellState();
}

class _SignedInShellState extends State<_SignedInShell> {
  late final FoodToGoViewModel _viewModel;
  late final Future<UserProfile?> _setup;

  @override
  void initState() {
    super.initState();
    _viewModel = FoodToGoViewModel();
    _setup = _load();
  }

  Future<UserProfile?> _load() async {
    final profile = await UserService().fetchProfile(widget.uid);
    _viewModel.profile = profile;
    await _viewModel.initialize(widget.uid);
    return profile;
  }
  
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _setup,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to load your profile.'),
                  TextButton(
                    onPressed: () => AuthService().logout(),
                    child: const Text('Logout'),
                  ),
                ],
              ),
            ),
          );
        }
        return HomeScreen(
          viewModel: _viewModel,
          profile: snapshot.data!,
        );
      },
    );
  }
}