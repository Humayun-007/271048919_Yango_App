import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves only the user's session preference, never their password.
class SessionPreferences {
  static String _key(String uid) => 'remember_session_$uid';

  static Future<void> save(String uid, bool remember) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setBool(_key(uid), remember);
    if (!saved) {
      throw StateError('Could not save session preference.');
    }
  }

  /// Called once on a new app launch, before the AuthGate is mounted.
  static Future<void> restore() async {
    final auth = FirebaseAuth.instance;
    final user = await auth.authStateChanges().first;
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    // Existing sessions retain the previous default of staying signed in.
    if (prefs.getBool(_key(user.uid)) == false) {
      await auth.signOut();
    }
  }
}
