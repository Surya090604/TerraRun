import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Wraps the platform-native Google/Apple sign-in SDKs and Firebase Auth.
/// Returns the Firebase ID token — nothing above this layer ever sees a
/// Google or Apple credential directly, only the Firebase-issued token that
/// the backend verifies (see backend/app/infrastructure/auth/firebase.py).
class FirebaseAuthDataSource {
  FirebaseAuthDataSource({fb.FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
      : _firebaseAuth = firebaseAuth ?? fb.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(scopes: const ['email']);

  final fb.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  Future<String> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw const SignInCancelledException();
    }
    final googleAuth = await googleUser.authentication;
    final credential = fb.GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    return _requireIdToken(userCredential);
  }

  Future<String> signInWithApple() async {
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
    );
    final oauthCredential = fb.OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      accessToken: appleCredential.authorizationCode,
    );
    final userCredential = await _firebaseAuth.signInWithCredential(oauthCredential);
    return _requireIdToken(userCredential);
  }

  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut().catchError((_) {}), // no-op if never signed in with Google
    ]);
  }

  Future<String> _requireIdToken(fb.UserCredential credential) async {
    final idToken = await credential.user?.getIdToken();
    if (idToken == null) {
      throw StateError('Firebase sign-in succeeded but returned no ID token.');
    }
    return idToken;
  }
}

/// Thrown when the user dismisses the native sign-in sheet — not an error,
/// just an intentional cancellation the UI should treat as a no-op.
class SignInCancelledException implements Exception {
  const SignInCancelledException();
}
