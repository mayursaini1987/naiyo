import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:naiyo/core/utils/auth_logger.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Supported federated social login providers.
enum SocialAuthProvider {
  apple('apple', 'Apple'),
  google('google', 'Google'),
  facebook('facebook', 'Facebook');

  const SocialAuthProvider(this.id, this.displayName);

  final String id;
  final String displayName;

  static SocialAuthProvider? tryFromString(String value) {
    final normalized = value.trim().toLowerCase();
    for (final provider in values) {
      if (provider.id == normalized) {
        return provider;
      }
    }
    return null;
  }
}

/// Authenticated user payload returned by a [SocialAuthService].
class SocialAuthAccount {
  const SocialAuthAccount({
    required this.uid,
    required this.provider,
    this.email,
    this.displayName,
    this.phoneNumber,
    this.photoUrl,
    this.idToken,
  });

  final String uid;
  final SocialAuthProvider provider;
  final String? email;
  final String? displayName;
  final String? phoneNumber;
  final String? photoUrl;
  final String? idToken;
}

/// Thrown when a social sign-in attempt fails due to configuration or provider error.
class SocialAuthException implements Exception {
  const SocialAuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'SocialAuthException($code): $message';
}

/// Thrown when the user explicitly dismisses or cancels the social sign-in prompt.
class SocialAuthCancelledException extends SocialAuthException {
  const SocialAuthCancelledException([super.message = 'Sign-in was cancelled.'])
      : super(code: 'cancelled');
}

/// Contract for federated social sign-in providers backed by Firebase Auth.
abstract interface class SocialAuthService {
  Future<SocialAuthAccount> signIn(SocialAuthProvider provider);

  Future<void> signOut();
}

/// Production [SocialAuthService] integrating Google, Apple, and Facebook with [FirebaseAuth].
final class FirebaseSocialAuthService implements SocialAuthService {
  FirebaseSocialAuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    FacebookAuth? facebookAuth,
  })  : _firebaseAuthOverride = firebaseAuth,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
        _facebookAuth = facebookAuth ?? FacebookAuth.instance;

  final FirebaseAuth? _firebaseAuthOverride;
  final GoogleSignIn _googleSignIn;
  final FacebookAuth _facebookAuth;

  Future<void>? _googleInitFuture;
  bool _googleInitialized = false;

  FirebaseAuth get _firebaseAuth {
    final override = _firebaseAuthOverride;
    if (override != null) return override;
    if (Firebase.apps.isEmpty) {
      logAuth('Social', 'Firebase.apps is empty; cannot obtain FirebaseAuth');
      throw const SocialAuthException(
        'Firebase is not initialized on this platform yet.',
        code: 'firebase-not-initialized',
      );
    }
    return FirebaseAuth.instance;
  }

  Future<void> _ensureGoogleInitialized() {
    if (_googleInitialized) return Future<void>.value();
    logAuth('Social', 'Google: initializing GoogleSignIn SDK');
    return _googleInitFuture ??= _googleSignIn.initialize().then((_) {
      _googleInitialized = true;
      logAuth('Social', 'Google: GoogleSignIn SDK initialized');
    }).catchError((Object error) {
      _googleInitFuture = null;
      logAuth('Social', 'Google: GoogleSignIn initialization failed | error=$error');
      throw error;
    });
  }

  @override
  Future<SocialAuthAccount> signIn(SocialAuthProvider provider) async {
    logAuth('Social', 'Starting ${provider.displayName} sign-in');
    try {
      return switch (provider) {
        SocialAuthProvider.google => await _signInWithGoogle(),
        SocialAuthProvider.apple => await _signInWithApple(),
        SocialAuthProvider.facebook => await _signInWithFacebook(),
      };
    } on SocialAuthException catch (e) {
      logAuth(
        'Social',
        '${provider.displayName} SocialAuthException | code=${e.code}, message=${e.message}',
      );
      rethrow;
    } on FirebaseAuthException catch (e) {
      logAuth(
        'Social',
        '${provider.displayName} FirebaseAuthException | code=${e.code}, message=${e.message}',
      );
      throw _mapFirebaseAuthException(e, provider);
    } catch (e) {
      logAuth(
        'Social',
        '${provider.displayName} unexpected error: $e',
      );
      throw SocialAuthException(
        '${provider.displayName} sign-in failed: $e',
      );
    }
  }

  Future<SocialAuthAccount> _signInWithGoogle() async {
    if (kIsWeb) {
      logAuth('Social', 'Google: starting web popup sign-in');
      final credential =
          await _firebaseAuth.signInWithPopup(GoogleAuthProvider());
      return _toAccount(credential, SocialAuthProvider.google);
    }

    try {
      await _ensureGoogleInitialized();
      logAuth('Social', 'Google: calling GoogleSignIn.authenticate()');
      final googleUser = await _googleSignIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      logAuth(
        'Social',
        'Google: authenticated user | email=${googleUser.email}, hasIdToken=${idToken != null && idToken.isNotEmpty}',
      );
      if (idToken == null || idToken.isEmpty) {
        throw const SocialAuthException(
          'Google Sign-In did not return an ID token. Verify Google Sign-In and SHA-1 are configured in Firebase.',
          code: 'missing-id-token',
        );
      }

      logAuth('Social', 'Google: signing in to FirebaseAuth with credential');
      final credential = await _firebaseAuth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return await _toAccount(
        credential,
        SocialAuthProvider.google,
        fallbackEmail: googleUser.email,
        fallbackName: googleUser.displayName,
        fallbackPhotoUrl: googleUser.photoUrl,
      );
    } on GoogleSignInException catch (e) {
      logAuth(
        'Social',
        'GoogleSignInException | code=${e.code.name}, description=${e.description}',
      );
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        throw const SocialAuthCancelledException();
      }
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError) {
        throw const SocialAuthException(
          'Google Sign-In is not configured for this app. Enable Google Sign-In in Firebase Console and add your SHA-1 / iOS URL scheme.',
          code: 'client-configuration-error',
        );
      }
      throw SocialAuthException(
        e.description ?? 'Google Sign-In failed (${e.code.name}).',
        code: e.code.name,
      );
    }
  }

  Future<SocialAuthAccount> _signInWithApple() async {
    final isApplePlatform = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);

    if (!isApplePlatform) {
      logAuth(
        'Social',
        'Apple: using Firebase OAuth provider (kIsWeb=$kIsWeb, platform=$defaultTargetPlatform)',
      );
      final appleProvider = AppleAuthProvider()
        ..addScope('email')
        ..addScope('name');
      final credential = kIsWeb
          ? await _firebaseAuth.signInWithPopup(appleProvider)
          : await _firebaseAuth.signInWithProvider(appleProvider);
      return _toAccount(credential, SocialAuthProvider.apple);
    }

    try {
      logAuth('Social', 'Apple: requesting native Apple ID credential');
      final rawNonce = _generateNonce();
      final hashedNonce = _sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final identityToken = appleCredential.identityToken;
      logAuth(
        'Social',
        'Apple: credential received | hasEmail=${appleCredential.email != null}, hasIdentityToken=${identityToken != null && identityToken.isNotEmpty}',
      );
      if (identityToken == null || identityToken.isEmpty) {
        throw const SocialAuthException(
          'Apple Sign-In did not return an identity token.',
          code: 'missing-identity-token',
        );
      }

      final oauthCredential = AppleAuthProvider.credentialWithIDToken(
        identityToken,
        rawNonce,
        AppleFullPersonName(
          givenName: appleCredential.givenName,
          familyName: appleCredential.familyName,
        ),
      );

      logAuth('Social', 'Apple: signing in to FirebaseAuth with credential');
      final userCredential =
          await _firebaseAuth.signInWithCredential(oauthCredential);

      final fullName = [
        appleCredential.givenName?.trim(),
        appleCredential.familyName?.trim(),
      ].where((part) => part != null && part.isNotEmpty).join(' ');

      if (fullName.isNotEmpty &&
          (userCredential.user?.displayName?.trim().isEmpty ?? true)) {
        await userCredential.user?.updateDisplayName(fullName);
      }

      return await _toAccount(
        userCredential,
        SocialAuthProvider.apple,
        fallbackEmail: appleCredential.email,
        fallbackName: fullName.isNotEmpty ? fullName : null,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      logAuth(
        'Social',
        'SignInWithAppleAuthorizationException | code=${e.code.name}, message=${e.message}',
      );
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const SocialAuthCancelledException();
      }
      throw SocialAuthException(e.message, code: e.code.name);
    } on SignInWithAppleNotSupportedException catch (e) {
      logAuth(
        'Social',
        'SignInWithAppleNotSupportedException | message=${e.message}',
      );
      throw SocialAuthException(e.message, code: 'not-supported');
    }
  }

  Future<SocialAuthAccount> _signInWithFacebook() async {
    final rawNonce = _generateNonce();
    final hashedNonce = _sha256ofString(rawNonce);

    logAuth('Social', 'Facebook: invoking FacebookAuth.login()');
    final result = await _facebookAuth.login(
      permissions: const ['email', 'public_profile'],
      nonce: hashedNonce,
    );
    logAuth(
      'Social',
      'Facebook: login status=${result.status.name}, message=${result.message}',
    );

    switch (result.status) {
      case LoginStatus.cancelled:
        throw const SocialAuthCancelledException();
      case LoginStatus.operationInProgress:
        throw const SocialAuthException(
          'Facebook login is already in progress.',
          code: 'operation-in-progress',
        );
      case LoginStatus.failed:
        throw SocialAuthException(
          result.message ?? 'Facebook sign-in failed.',
          code: 'facebook-login-failed',
        );
      case LoginStatus.success:
        final accessToken = result.accessToken;
        if (accessToken == null) {
          throw const SocialAuthException(
            'Facebook sign-in succeeded without returning an access token.',
            code: 'missing-access-token',
          );
        }

        final OAuthCredential credential;
        String? fallbackName;
        String? fallbackEmail;

        if (accessToken is LimitedToken) {
          logAuth('Social', 'Facebook: using LimitedToken OAuth credential');
          credential = OAuthProvider('facebook.com').credential(
            idToken: accessToken.tokenString,
            rawNonce: rawNonce,
          );
          fallbackName = accessToken.userName;
          fallbackEmail = accessToken.userEmail;
        } else {
          logAuth('Social', 'Facebook: using standard AccessToken credential');
          credential = FacebookAuthProvider.credential(accessToken.tokenString);
        }

        logAuth('Social', 'Facebook: signing in to FirebaseAuth with credential');
        final userCredential =
            await _firebaseAuth.signInWithCredential(credential);

        return _toAccount(
          userCredential,
          SocialAuthProvider.facebook,
          fallbackEmail: fallbackEmail,
          fallbackName: fallbackName,
        );
    }
  }

  Future<SocialAuthAccount> _toAccount(
    UserCredential credential,
    SocialAuthProvider provider, {
    String? fallbackEmail,
    String? fallbackName,
    String? fallbackPhotoUrl,
  }) async {
    final user = credential.user;
    if (user == null) {
      throw SocialAuthException(
        '${provider.displayName} sign-in did not return a Firebase user.',
        code: 'missing-firebase-user',
      );
    }

    final idToken = await user.getIdToken();
    final resolvedEmail = _firstNonEmpty(user.email, fallbackEmail);
    final resolvedName = _firstNonEmpty(user.displayName, fallbackName);
    final resolvedPhoto = _firstNonEmpty(user.photoURL, fallbackPhotoUrl);

    logAuth(
      'Social',
      'Firebase user resolved | provider=${provider.id}, uid=${user.uid}, email=$resolvedEmail, name=$resolvedName, hasIdToken=${idToken != null && idToken.isNotEmpty}',
    );

    return SocialAuthAccount(
      uid: user.uid,
      provider: provider,
      email: resolvedEmail,
      displayName: resolvedName,
      phoneNumber: user.phoneNumber,
      photoUrl: resolvedPhoto,
      idToken: idToken,
    );
  }

  SocialAuthException _mapFirebaseAuthException(
    FirebaseAuthException e,
    SocialAuthProvider provider,
  ) {
    switch (e.code) {
      case 'web-context-canceled':
      case 'canceled':
        return const SocialAuthCancelledException();
      case 'account-exists-with-different-credential':
        return const SocialAuthException(
          'An account already exists with this email using a different sign-in method.',
          code: 'account-exists-with-different-credential',
        );
      case 'operation-not-allowed':
        return SocialAuthException(
          '${provider.displayName} sign-in is not enabled in Firebase Authentication.',
          code: e.code,
        );
      case 'invalid-credential':
        return SocialAuthException(
          '${provider.displayName} credential was rejected. Check your provider setup in Firebase.',
          code: e.code,
        );
      case 'user-disabled':
        return const SocialAuthException(
          'This account has been disabled.',
          code: 'user-disabled',
        );
      case 'network-request-failed':
        return const SocialAuthException(
          'Network error. Check your internet connection and try again.',
          code: 'network-request-failed',
        );
      default:
        return SocialAuthException(
          e.message ?? '${provider.displayName} sign-in failed (${e.code}).',
          code: e.code,
        );
    }
  }

  @override
  Future<void> signOut() async {
    logAuth('Social', 'Signing out from social providers');
    if (!kIsWeb && _googleInitialized) {
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        logAuth('Social', 'Google signOut warning: $e');
      }
    }
    try {
      await _facebookAuth.logOut();
    } catch (e) {
      logAuth('Social', 'Facebook logOut warning: $e');
    }
    if (_firebaseAuthOverride != null || Firebase.apps.isNotEmpty) {
      try {
        await _firebaseAuth.signOut();
      } catch (e) {
        logAuth('Social', 'FirebaseAuth signOut warning: $e');
      }
    }
  }

  static String? _firstNonEmpty(String? primary, String? fallback) {
    if (primary != null && primary.trim().isNotEmpty) return primary.trim();
    if (fallback != null && fallback.trim().isNotEmpty) return fallback.trim();
    return null;
  }

  static String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  static String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
