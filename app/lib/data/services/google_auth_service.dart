import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthResult {
  const GoogleAuthResult({
    this.email,
    this.fullName,
    this.idToken,
    this.error,
  });

  final String? email;
  final String? fullName;
  final String? idToken;
  final String? error;

  bool get isSuccess => error == null && email != null && idToken != null;
}

/// Real Firebase + Google Sign-In service (google_sign_in v7.x API).
/// Never falls back to fake/demo accounts when Firebase isn't configured.
class GoogleAuthService {
  GoogleAuthService._();

  static bool _firebaseReady = false;
  static bool _googleInitialized = false;

  static bool get isFirebaseReady => _firebaseReady;

  /// Call once in `main()` before `runApp`. Safe even before
  /// `google-services.json` / `firebase_options.dart` are added.
  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseReady = Firebase.apps.isNotEmpty;
    } catch (e) {
      debugPrint('[firebase] Not configured yet: $e');
      _firebaseReady = false;
    }
  }

  static Future<GoogleAuthResult> signIn() async {
    if (!_firebaseReady) {
      return const GoogleAuthResult(
        error:
            'Real Google Sign-In requires Firebase setup (google-services.json, SHA-1, and Google provider enabled in Firebase Console).',
      );
    }

    try {
      final google = GoogleSignIn.instance;
      if (!_googleInitialized) {
        await google.initialize(
          serverClientId:
              '810118489514-7sf651mioduknjolifi17p3tl6m96f3d.apps.googleusercontent.com',
        );
        _googleInitialized = true;
      }

      final account = await google.authenticate();
      final googleAuth = account.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null || idToken.isEmpty) {
        return const GoogleAuthResult(
          error: 'Could not retrieve Google ID token. Check SHA-1 & OAuth config in Firebase.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final firebaseUser = userCred.user;
      final firebaseIdToken = await firebaseUser?.getIdToken();

      if (firebaseUser == null || firebaseIdToken == null) {
        return const GoogleAuthResult(
          error: 'Firebase authentication failed. Please try again.',
        );
      }

      return GoogleAuthResult(
        email: firebaseUser.email ?? account.email,
        fullName: firebaseUser.displayName ?? account.displayName ?? 'Kinetic User',
        idToken: firebaseIdToken,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const GoogleAuthResult(error: 'Google sign-in was cancelled.');
      }
      return GoogleAuthResult(error: 'Google sign-in failed: ${e.description ?? e.code.name}');
    } catch (e) {
      return GoogleAuthResult(error: 'Google sign-in error: $e');
    }
  }

  static Future<void> signOut() async {
    if (!_firebaseReady) return;
    try {
      await GoogleSignIn.instance.signOut();
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }
}
