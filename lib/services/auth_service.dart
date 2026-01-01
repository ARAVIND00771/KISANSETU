import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  // Singleton
  static final AuthService _instance = AuthService._internal();
  static AuthService get instance => _instance; // backward-compatible getter
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  ConfirmationResult? _webConfirmationResult;

  // ---------------------- Initialization ----------------------
  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
        debugPrint('AuthService: Firebase initialized');
      }
    } catch (e) {
      debugPrint('AuthService: Firebase initialization failed: $e');
      rethrow;
    }
  }

  // ---------------------- State + Current User ----------------------
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // ---------------------- Phone Verification ----------------------
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String errorMessage) onError,
  }) async {
    debugPrint('AuthService: Starting phone verification for $phoneNumber');

    try {
      if (kIsWeb) {
        // Web uses ConfirmationResult
        try {
          _webConfirmationResult = await _auth.signInWithPhoneNumber(phoneNumber);
          debugPrint('AuthService: Web confirmation result created');
          onCodeSent('web-verification-id');
        } catch (e) {
          debugPrint('AuthService: Web phone auth error: $e');
          onError('Web authentication error: ${e.toString()}');
        }
        return;
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 120),
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('AuthService: Auto-verification completed');
          try {
            await _auth.signInWithCredential(credential);
            debugPrint('AuthService: Auto sign-in successful');
          } catch (e) {
            debugPrint('AuthService: Auto-verification sign-in failed: $e');
            onError('Auto-verification failed: ${e.toString()}');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('AuthService: Verification failed (${e.code})');
          String message;
          switch (e.code) {
            case 'invalid-phone-number':
              message = 'Invalid phone number format. Please check again.';
              break;
            case 'too-many-requests':
              message = 'Too many attempts. Please try again later.';
              break;
            case 'operation-not-allowed':
              message = 'Phone authentication is disabled.';
              break;
            case 'network-request-failed':
              message = 'Network error. Check your connection.';
              break;
            default:
              message = e.message ?? 'Unknown error occurred.';
          }
          onError(message);
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('AuthService: Verification code sent.');
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('AuthService: Auto retrieval timeout.');
        },
      );
    } catch (e) {
      debugPrint('AuthService: Error sending OTP: $e');
      onError('Error sending OTP: ${e.toString()}');
    }
  }

  // ---------------------- OTP Verification ----------------------
  Future<UserCredential?> verifyOTPAndSignIn({
    required String verificationId,
    required String smsCode,
  }) async {
    debugPrint('AuthService: Verifying OTP...');
    try {
      if (kIsWeb && _webConfirmationResult != null) {
        return await _webConfirmationResult!.confirm(smsCode);
      } else {
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: smsCode,
        );
        try {
          final result = await _auth.signInWithCredential(credential);
          debugPrint('AuthService: signInWithCredential result: ${result.runtimeType}');
          return result;
        } on TypeError catch (e, st) {
          // Platform returned an unexpected format that Dart couldn't decode.
          // However, the native side may have completed sign-in successfully
          // (we've seen id/token listeners notified). Fall back to currentUser.
          debugPrint('AuthService: TypeError decoding UserCredential: $e');
          debugPrintStack(label: 'AuthService: TypeError stacktrace', stackTrace: st);
          if (_auth.currentUser != null) {
            debugPrint('AuthService: Fallback - user is signed in on native side. Returning null UserCredential.');
            return null;
          }
          rethrow;
        }
      }
    } catch (e, st) {
      debugPrint('AuthService: OTP verification failed: ${e.runtimeType} -> $e');
      debugPrintStack(label: 'AuthService: OTP stacktrace', stackTrace: st);
      rethrow;
    }
  }

  // ---------------------- Sign Out ----------------------
  Future<void> signOut() async {
    await _auth.signOut();
    debugPrint('AuthService: Signed out.');
  }
}
