import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Current user
  User? get currentUser => _auth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  //  Sign Up 
  Future<UserCredential?> signUp({
    required String email,
    required String password,
    String name = 'User',
    String role = 'Admin',  
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // ✅ After Signup Firestore document create
      if (credential.user != null) {
        await _createUserDoc(
          user: credential.user!,
          name: name,
          role: role,
        );
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  //  Sign In 
  Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (credential.user != null) {
        await _createUserDocIfNotExists(credential.user!);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  //  Forgot Password 
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  //  Sign Out 
  Future<void> signOut() async {
    await _auth.signOut();
  }

  //  Create user doc — for Signup
  Future<void> _createUserDoc({
    required User user,
    required String name,
    required String role,
  }) async {
    await _db.collection('users').doc(user.uid).set({
      'name': name.trim().isNotEmpty ? name.trim() : 'User',
      'email': user.email ?? '',
      'role': role,
      'plantAlertsEnabled': true,
      'dailyReminderEnabled': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  //  Create user doc — for Login
  Future<void> _createUserDocIfNotExists(User user) async {
    final doc = _db.collection('users').doc(user.uid);
    final snap = await doc.get();

    if (!snap.exists) {
      await doc.set({
        'name': user.displayName ?? 'User',
        'email': user.email ?? '',
        'role': 'Admin',
        'plantAlertsEnabled': true,
        'dailyReminderEnabled': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  //  Error Handler 
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}

//  Providers 
final authServiceProvider =
    Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});