import 'package:firebase_auth/firebase_auth.dart';

/// Result of Firebase authentication
class FirebaseAuthResult {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;

  const FirebaseAuthResult({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
  });

  factory FirebaseAuthResult.fromUser(User user) {
    return FirebaseAuthResult(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? user.email?.split('@').first ?? '',
      photoUrl: user.photoURL,
    );
  }
}

/// Firebase authentication service with Mock fallback
class FirebaseAuthService {
  static bool _isFirebaseInitialized = false;
  static FirebaseAuthService? _instance;

  static void configure({required bool isFirebaseInitialized}) {
    _isFirebaseInitialized = isFirebaseInitialized;
  }

  static FirebaseAuthService get instance =>
      _instance ??= FirebaseAuthService._();

  FirebaseAuthService._();

  FirebaseAuth get _auth {
    if (!_isFirebaseInitialized) {
      throw StateError('Firebase is not initialized. Use mock operations.');
    }
    return FirebaseAuth.instance;
  }

  bool get isMock => !_isFirebaseInitialized;

  // Local static fields to mock state when Firebase is missing
  static bool _mockLoggedIn = false;
  static String? _mockEmail;
  static String? _mockFullName;
  static String? _mockUid;

  /// Get current user
  FirebaseAuthResult? get currentUser {
    if (isMock || _mockLoggedIn) {
      if (_mockLoggedIn) {
        return FirebaseAuthResult(
          uid: _mockUid ?? 'mock-uid-123',
          email: _mockEmail ?? 'mock@example.com',
          displayName: _mockFullName ?? 'Mock User',
        );
      }
      return null;
    }

    try {
      final user = _auth.currentUser;
      return user != null ? FirebaseAuthResult.fromUser(user) : null;
    } catch (_) {
      return null;
    }
  }

  /// Check login status
  bool get isLoggedIn {
    if (isMock || _mockLoggedIn) return _mockLoggedIn;
    try {
      return _auth.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  /// Sign in with email & password
  Future<FirebaseAuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (isMock || email == 'demo@expensemanager.com') {
      // Simulate delay
      await Future.delayed(const Duration(milliseconds: 500));
      _mockLoggedIn = true;
      _mockEmail = email;
      _mockFullName = email == 'demo@expensemanager.com' ? 'Người Dùng Demo' : email.split('@').first;
      _mockUid = email == 'demo@expensemanager.com' ? 'demo_firebase_uid_001' : 'mock-uid-${email.hashCode}';
      return FirebaseAuthResult(
        uid: _mockUid!,
        email: _mockEmail!,
        displayName: _mockFullName!,
      );
    }

    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'User is null after sign in',
      );
    }

    return FirebaseAuthResult.fromUser(user);
  }

  /// Register with email & password
  Future<FirebaseAuthResult> registerWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (isMock) {
      // Simulate delay
      await Future.delayed(const Duration(milliseconds: 500));
      _mockLoggedIn = true;
      _mockEmail = email;
      _mockFullName = fullName;
      _mockUid = 'mock-uid-${email.hashCode}';
      return FirebaseAuthResult(
        uid: _mockUid!,
        email: _mockEmail!,
        displayName: _mockFullName!,
      );
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'User is null after register',
      );
    }

    // Update display name
    await user.updateDisplayName(fullName);
    await user.reload();

    final updatedUser = _auth.currentUser!;
    return FirebaseAuthResult.fromUser(updatedUser);
  }

  /// Sign out
  Future<void> signOut() async {
    _mockLoggedIn = false;
    _mockEmail = null;
    _mockFullName = null;
    _mockUid = null;
    if (!isMock) {
      await _auth.signOut();
    }
  }

  /// Get current session user (fresh from Firebase)
  Future<FirebaseAuthResult?> getCurrentUser() async {
    return currentUser;
  }
}