import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../services/auth_service.dart';
import 'email_verification_screen.dart';
import 'login_screen.dart';
import 'main_shell.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<User?>? _subscription;
  User? _user;
  bool _isSyncing = true;

  @override
  void initState() {
    super.initState();
    _user = AuthService.instance.currentUser;
    _subscription = AuthService.instance.authStateChanges.listen(_handleAuth);
    _handleAuth(_user);
  }

  Future<void> _handleAuth(User? user) async {
    if (!mounted) return;
    setState(() {
      _user = user;
      _isSyncing = true;
    });
    if (user != null && user.emailVerified) {
      await AppController.instance.syncSessionFromAuthUser(user);
    } else {
      await AppController.instance.clearSession();
    }
    if (!mounted) return;
    setState(() => _isSyncing = false);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AppController.instance.initialized || _isSyncing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_user == null) {
      return const LoginScreen();
    }
    if (!_user!.emailVerified) {
      return const EmailVerificationScreen();
    }
    return const MainShell();
  }
}
