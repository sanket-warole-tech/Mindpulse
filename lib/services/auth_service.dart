import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<Map<String, dynamic>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await result.user?.updateDisplayName(name.trim());
      await result.user?.reload();

      await _saveUserLocally(
        result.user?.displayName ?? name,
        email,
      );

      return {'success': true, 'user': result.user};
    } on FirebaseAuthException catch (e) {
      print('Signup error: ${e.code} - ${e.message}');
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      print('Signup general error: $e');
      return {'success': false, 'error': 'Signup failed: $e'};
    }
  }

  // Sign in with email and password
  Future<Map<String, dynamic>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final name = result.user?.displayName ?? email.split('@')[0];
      await _saveUserLocally(name, email);

      return {'success': true, 'user': result.user};
    } on FirebaseAuthException catch (e) {
      print('Login error: ${e.code} - ${e.message}');
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      print('Login general error: $e');
      return {'success': false, 'error': 'Login failed: $e'};
    }
  }

  // Sign in with Google
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      await _googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return {'success': false, 'error': 'Google sign in cancelled'};
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await _auth.signInWithCredential(credential);

      final name = result.user?.displayName ?? 'User';
      final email = result.user?.email ?? '';
      await _saveUserLocally(name, email);

      return {'success': true, 'user': result.user};
    } on FirebaseAuthException catch (e) {
      print('Google auth error: ${e.code} - ${e.message}');
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      print('Google general error: $e');
      return {'success': false, 'error': 'Google sign in failed: $e'};
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Reset password
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return {'success': true};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _getErrorMessage(e.code)};
    }
  }

  // Save user locally
  Future<void> _saveUserLocally(String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userName', name);
    await prefs.setString('userEmail', email);
  }

  // Get user name
  Future<String> getUserName() async {
    final user = _auth.currentUser;
    if (user != null) {
      return user.displayName ?? user.email?.split('@')[0] ?? 'User';
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userName') ?? 'User';
  }

  // Firebase error messages
  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'invalid-credential':
        return 'Invalid credentials. Check email and password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Error: $code. Please try again.';
    }
  }
}
