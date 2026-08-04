import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import 'auth_service.dart';

class FirebaseAuthService implements AuthService {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;

  @override
  Future<AppUser?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _createAppUser(credential.user);
    } on fb_auth.FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    }
  }

  @override
  Future<AppUser?> signUp(String email, String password, String displayName) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) return null;
      await user.updateDisplayName(displayName);
      return _createAppUser(user);
    } on fb_auth.FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  AppUser? _createAppUser(fb_auth.User? user) {
    if (user == null) return null;
    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? user.email?.split('@').first ?? 'User',
    );
  }

  /// Converts a [FirebaseAuthException] code into a user-friendly message.
  String _handleAuthException(fb_auth.FirebaseAuthException e) {
    switch (e.code) {
      // ── Email / format errors ──────────────────────────────────────────────
      case 'invalid-email':
        return 'The email address is not valid. Please check and try again.';

      // ── Sign-in errors ─────────────────────────────────────────────────────
      case 'user-not-found':
      case 'invalid-credential':
        // Firebase consolidates "user not found" and "wrong password" into
        // 'invalid-credential' in newer SDK versions for security reasons.
        return 'No account found with these credentials. '
            'Please check your email and password, or create a new account.';
      case 'wrong-password':
        return 'Incorrect password. Please try again or reset your password.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please wait a moment and try again.';

      // ── Sign-up errors ─────────────────────────────────────────────────────
      case 'email-already-in-use':
        return 'An account already exists with this email. '
            'Please sign in instead.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters '
            'with a mix of letters and numbers.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled. '
            'Please contact support.';

      // ── Network errors ─────────────────────────────────────────────────────
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';

      // ── Fallback ───────────────────────────────────────────────────────────
      default:
        return 'Something went wrong. Please try again. (${e.code})';
    }
  }
}
