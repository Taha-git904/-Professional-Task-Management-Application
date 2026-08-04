class AppUser {
  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;
}

abstract class AuthService {
  Future<AppUser?> signIn(String email, String password);
  Future<AppUser?> signUp(String email, String password, String displayName);
  Future<void> signOut();
}

class DemoAuthService implements AuthService {
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser?> signIn(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (email.trim().isEmpty || password.trim().isEmpty) {
      throw Exception('Please enter both email and password.');
    }
    if (!email.contains('@')) {
      throw Exception('Please provide a valid email address.');
    }

    _currentUser = AppUser(
      id: 'demo-${email.hashCode}',
      email: email.trim(),
      displayName: email.split('@').first.capitalize(),
    );
    return _currentUser;
  }

  @override
  Future<AppUser?> signUp(String email, String password, String displayName) async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (displayName.trim().isEmpty) {
      throw Exception('Please enter your full name.');
    }
    if (!email.contains('@')) {
      throw Exception('Please provide a valid email address.');
    }
    if (password.length < 6) {
      throw Exception('Password should be at least 6 characters.');
    }

    _currentUser = AppUser(
      id: 'demo-${email.hashCode}',
      email: email.trim(),
      displayName: displayName.trim(),
    );
    return _currentUser;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) {
      return this;
    }
    return this[0].toUpperCase() + substring(1);
  }
}
