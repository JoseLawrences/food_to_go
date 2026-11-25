import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../viewmodels/food_to_go_viewmodel.dart';
import '../views/login_screen.dart';
import '../views/home_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return _SignedInShell(
            key: ValueKey(snapshot.data!.uid), // new user = new state
          );
        }
        return const LoginScreen();
      },
    );
  }
}

class _SignedInShell extends StatefulWidget {
  const _SignedInShell({super.key});

  @override
  State<_SignedInShell> createState() => _SignedInShellState();
}

class _SignedInShellState extends State<_SignedInShell> {
  late final FoodToGoViewModel _viewModel;
  late final Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _viewModel = FoodToGoViewModel();
    _initialization = _viewModel.initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Unable to load saved app data.')),
          );
        }
        return HomeScreen(viewModel: _viewModel);
      },
    );
  }
}

