import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../utils/constants.dart';

class AuthResult {
  const AuthResult({
    required this.isSuccess,
    this.message,
    this.requiresEmailVerification = false,
  });

  final bool isSuccess;
  final String? message;
  final bool requiresEmailVerification;

  factory AuthResult.success([String? message]) => AuthResult(
        isSuccess: true,
        message: message,
      );

  factory AuthResult.failure(
    String message, {
    bool requiresEmailVerification = false,
  }) =>
      AuthResult(
        isSuccess: false,
        message: message,
        requiresEmailVerification: requiresEmailVerification,
      );
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  ActionCodeSettings _passwordResetActionCodeSettings() {
    final projectId = _auth.app.options.projectId;
    return ActionCodeSettings(
      url: 'https://$projectId.firebaseapp.com/password-reset',
      handleCodeInApp: true,
      iOSBundleId: _auth.app.options.iosBundleId,
      androidPackageName: 'com.example.sharehub',
      androidInstallApp: true,
    );
  }

  Future<AuthResult> register({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return AuthResult.failure(AppAuthStrings.registrationFailed);
      }
      await user.sendEmailVerification();
      return AuthResult.success(AppAuthStrings.verificationEmailSent);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_mapFirebaseAuthException(e));
    } on SocketException {
      return AuthResult.failure(AppAuthStrings.noInternet);
    } catch (_) {
      return AuthResult.failure(AppAuthStrings.unknownError);
    }
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      await credential.user?.reload();
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult.failure(AppAuthStrings.signInFailed);
      }
      if (!user.emailVerified) {
        return AuthResult.failure(
          AppAuthStrings.unverifiedEmail,
          requiresEmailVerification: true,
        );
      }
      return AuthResult.success();
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_mapFirebaseAuthException(e));
    } on SocketException {
      return AuthResult.failure(AppAuthStrings.noInternet);
    } catch (_) {
      return AuthResult.failure(AppAuthStrings.unknownError);
    }
  }

  Future<AuthResult> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email.trim().toLowerCase(),
        actionCodeSettings: _passwordResetActionCodeSettings(),
      );
      return AuthResult.success(AppAuthStrings.passwordResetSent);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_mapFirebaseAuthException(e));
    } on SocketException {
      return AuthResult.failure(AppAuthStrings.noInternet);
    } catch (_) {
      return AuthResult.failure(AppAuthStrings.unknownError);
    }
  }

  Future<AuthResult> resendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult.failure(AppAuthStrings.signInFirstToResend);
      }
      await user.sendEmailVerification();
      return AuthResult.success(AppAuthStrings.verificationEmailResent);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_mapFirebaseAuthException(e));
    } on SocketException {
      return AuthResult.failure(AppAuthStrings.noInternet);
    } catch (_) {
      return AuthResult.failure(AppAuthStrings.unknownError);
    }
  }

  Future<bool> reloadAndCheckEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> signOut() => _auth.signOut();

  Future<AuthResult> verifyPasswordResetCode(String code) async {
    try {
      await _auth.verifyPasswordResetCode(code);
      return AuthResult.success(AppAuthStrings.passwordResetReady);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_mapFirebaseAuthException(e));
    } on SocketException {
      return AuthResult.failure(AppAuthStrings.noInternet);
    } catch (_) {
      return AuthResult.failure(AppAuthStrings.unknownError);
    }
  }

  Future<AuthResult> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    try {
      await _auth.confirmPasswordReset(
        code: code,
        newPassword: newPassword,
      );
      return AuthResult.success(AppAuthStrings.passwordResetCompleted);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_mapFirebaseAuthException(e));
    } on SocketException {
      return AuthResult.failure(AppAuthStrings.noInternet);
    } catch (_) {
      return AuthResult.failure(AppAuthStrings.passwordResetConfirmFailed);
    }
  }

  String _mapFirebaseAuthException(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return AppAuthStrings.invalidEmail;
      case 'weak-password':
        return AppAuthStrings.weakPassword;
      case 'email-already-in-use':
        return AppAuthStrings.emailAlreadyUsed;
      case 'user-not-found':
        return AppAuthStrings.userNotFound;
      case 'wrong-password':
      case 'invalid-credential':
        return AppAuthStrings.wrongPassword;
      case 'too-many-requests':
        return AppAuthStrings.tooManyRequests;
      case 'network-request-failed':
        return AppAuthStrings.noInternet;
      case 'operation-not-allowed':
        return AppAuthStrings.providerDisabled;
      case 'expired-action-code':
        return AppAuthStrings.passwordResetExpiredCode;
      case 'invalid-action-code':
        return AppAuthStrings.passwordResetInvalidCode;
      default:
        return exception.message ?? AppAuthStrings.unknownError;
    }
  }
}
