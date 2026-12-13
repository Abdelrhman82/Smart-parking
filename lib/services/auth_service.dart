// Firebase Authentication logic
// Student: ____________
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get userChanges => _auth.authStateChanges();
  String get email => _auth.currentUser?.email ?? '';

  /// Returns null on success, otherwise a message for the user
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          return 'That email address is not valid.';
        case 'invalid-credential':
        case 'user-not-found':
        case 'wrong-password':
          return 'Wrong email or password.';
        case 'network-request-failed':
          return 'No internet connection.';
        default:
          return 'Login failed (${e.code}).';
      }
    }
  }

  Future<void> signOut() => _auth.signOut();
}
