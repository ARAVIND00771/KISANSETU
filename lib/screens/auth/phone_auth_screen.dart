import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import 'complete_profile_screen.dart';

class PhoneAuthScreen extends StatefulWidget {
  final String? role;

  const PhoneAuthScreen({super.key, this.role});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isLoading = false;
  bool _codeSent = false;
  String? _verificationId;
  String? _error;
  final AuthService _authService = AuthService.instance;

  @override
  void initState() {
    super.initState();
  }


  Future<void> _verifyPhone() async {
    if (_phoneController.text.isEmpty) {
      setState(() => _error = 'Please enter a phone number');
      return;
    }

    // Basic phone number validation
    final phoneNumber = _phoneController.text.trim();
    if (phoneNumber.length != 10 || !RegExp(r'^[0-9]{10}$').hasMatch(phoneNumber)) {
      setState(() => _error = 'Please enter a valid 10-digit phone number');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    String fullPhoneNumber = '+91$phoneNumber'; // Assuming Indian numbers
    print('Attempting to verify phone number: $fullPhoneNumber');
    await _authService.verifyPhoneNumber(
      phoneNumber: fullPhoneNumber,
        onCodeSent: (String verificationId) {
          print('Verification ID received: $verificationId');
            if (mounted) {
            setState(() {
              _verificationId = verificationId;
              _codeSent = true;
              _isLoading = false;
              _error = null;
            });
            final messenger = ScaffoldMessenger.maybeOf(context);
            if (messenger != null) {
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('OTP sent successfully! Please wait for the SMS.'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 5),
                ),
              );
            }
          }
        },
      onError: (String error) {
        print('Error received from auth service: $error');
        if (mounted) {
          setState(() {
            _error = error;
            _isLoading = false;
          });
          final messenger = ScaffoldMessenger.maybeOf(context);
          if (messenger != null) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(error),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      },
    );
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.isEmpty) {
      setState(() => _error = 'Please enter the OTP');
      return;
    }

    if (_verificationId == null) {
      setState(() => _error = 'Please request OTP first');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final userCredential = await _authService.verifyOTPAndSignIn(
        verificationId: _verificationId!,
        smsCode: _otpController.text,
      );

      // The firebase_auth platform can occasionally throw a TypeError while
      // decoding the returned UserCredential even though native sign-in
      // succeeded. In that case verifyOTPAndSignIn returns `null` and we
      // fall back to the currentUser.
      var user = userCredential?.user ?? _authService.currentUser;
      // ignore: avoid_print
      print('PhoneAuthScreen: resolved user uid=${user?.uid}');
      if (user == null) {
        setState(() => _error = 'Failed to sign in. Please try again.');
        return;
      }

      // Prefer an existence check in Firestore for the user's profile rather
      // than relying solely on the platform-provided additionalUserInfo.
      bool exists = false;
      try {
        exists = await FirestoreService.instance.userExists(user.uid);
      } catch (e) {
        // If Firestore is unavailable, fall back to the extra info when
        // available, otherwise assume existing user to avoid blocking sign-in.
        exists = userCredential?.additionalUserInfo?.isNewUser == false;
      }

      if (!exists) {
        // New user - navigate to profile completion (signup) flow
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => CompleteProfileScreen(user: user, role: widget.role),
          ),
        );
        return;
      }

      // Existing user - check role matches the role selected at login
      try {
        final profile = await FirestoreService.instance.getUserProfile(user.uid);
        final storedRole = (profile != null && profile['role'] is String) ? profile['role'] as String : null;
        if (storedRole != null && widget.role != null && storedRole != widget.role) {
          // Role mismatch — sign out and notify the user to pick the correct role
          await AuthService.instance.signOut();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('This account is registered as "$storedRole". Please choose the correct role.'),
                backgroundColor: Colors.red,
              ),
            );
            // Navigate back to role selection so they can pick the right role
            Navigator.of(context).pushReplacementNamed('/role');
          }
          return;
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Authentication successful!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        // If role check failed for some reason, allow sign in to continue but
        // notify the user. This reduces the chance of blocking due to transient
        // Firestore errors while preserving security checks when available.
        if (mounted) {
          final messenger = ScaffoldMessenger.maybeOf(context);
          if (messenger != null) {
            messenger.showSnackBar(
              const SnackBar(
                content: Text('Authentication successful (role check failed).'),
                backgroundColor: Colors.orange,
              ),
            );
          }
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Failed to verify OTP');
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
        if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone Authentication'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            if (!_codeSent) ...[
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  hintText: 'Enter your phone number',
                  prefixText: '+91 ', // India country code
                ),
              ),
              const SizedBox(height: 16),
              if (kIsWeb) Container(
                key: const Key('recaptcha'),
                margin: const EdgeInsets.only(bottom: 16),
                height: 100,
              ),
              ElevatedButton(
                onPressed: _isLoading ? null : _verifyPhone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                ),
                child: Text(_isLoading ? 'Sending code...' : 'Send OTP'),
              ),
            ] else ...[
              const Text(
                'Enter the 6-digit code sent to your phone',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              PinCodeTextField(
                appContext: context,
                length: 6,
                controller: _otpController,
                onChanged: (_) {
                  if (mounted) setState(() => _error = null);
                },
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(5),
                  fieldHeight: 50,
                  fieldWidth: 40,
                  activeFillColor: Colors.white,
                  inactiveFillColor: Colors.white,
                  selectedFillColor: Colors.white,
                ),
                keyboardType: TextInputType.number,
                enableActiveFill: true,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _verifyOTP,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                ),
                child: Text(_isLoading ? 'Verifying...' : 'Verify OTP'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }
}
