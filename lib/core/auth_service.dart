import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;
  
  // 🔗 Connection to the NEW Realtime Database
  static final _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://castleblack-e10b4-default-rtdb.firebaseio.com/',
  ).ref();

  static Stream<User?> get userStream => _auth.authStateChanges();

  static Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) { 
      return _formatError(e.code); 
    } catch (e) {
      return 'Unexpected error: $e';
    }
  }

  static Future<String?> signUp(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final uid = credential.user?.uid;
      
      if (uid != null) {
        // Initialize user database node
        await _db.child('users').child(uid).child('profile').set({
          'email': email,
          'createdAt': DateTime.now().toIso8601String(),
          'status': 'active',
          'role': 'standard',
        });
      }
      return null;
    } on FirebaseAuthException catch (e) { 
      return _formatError(e.code); 
    } catch (e) {
      return 'Registration Error: ${e.toString()}';
    }
  }

  static Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) { 
      return _formatError(e.code); 
    } catch (e) {
      return e.toString();
    }
  }

  static Future<void> signOut() => _auth.signOut();

  static Future<String?> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null || user.email == null) return 'User not found';

      // Re-authenticate user before changing password
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      return _formatError(e.code);
    } catch (e) {
      return e.toString();
    }
  }


  static String _formatError(String code) {
    switch (code) {
      case 'user-not-found': return 'No account found with this email.';
      case 'wrong-password': return 'Incorrect password.';
      case 'email-already-in-use': return 'This email is already registered.';
      case 'weak-password': return 'Password is too weak.';
      case 'invalid-email': return 'Email address is invalid.';
      case 'permission-denied': return 'Database Permission Denied. Check rules.';
      default: return 'Authentication failed: $code';
    }
  }
}
