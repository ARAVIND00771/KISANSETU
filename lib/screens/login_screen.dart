import 'package:flutter/material.dart';
import 'auth/phone_auth_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _selectedRole = "buyer"; // default role
  final bool _isInitialized = true;

  @override
  void initState() {
    super.initState();
    // No heavy initialization required; keep _isInitialized true so UI shows
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final role = ModalRoute.of(context)?.settings.arguments as String?;
    if (role != null && (role == "buyer" || role == "seller")) {
      setState(() {
        _selectedRole = role;
      });
    }
  }

  Future<void> _handlePhoneAuth() async {
    final authenticated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => PhoneAuthScreen(role: _selectedRole)),
    );

    if (authenticated == true && mounted) {
      // Navigate directly to the role-appropriate dashboard
      if (_selectedRole == "seller") {
        Navigator.pushReplacementNamed(context, '/seller');
      } else {
        Navigator.pushReplacementNamed(context, '/buyer');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade100, Colors.green.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 60),
              Icon(Icons.agriculture, size: 80, color: Colors.green.shade800),
              const SizedBox(height: 20),

              Text(
                _selectedRole == "seller" ? "Farmer Login" : "Buyer Login",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 10),

              Text(
                "Welcome to Kisan Setu",
                style: TextStyle(fontSize: 18, color: Colors.green.shade800),
              ),
              const SizedBox(height: 40),

              const SizedBox(height: 40),
              Text(
                'Welcome to KisanSetu',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Login to continue',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.green.shade600,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: MediaQuery.of(context).size.width,
                child: ElevatedButton(
                  onPressed: _handlePhoneAuth,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Login with Phone',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Selected Role: ',
                    style: TextStyle(color: Colors.green.shade800),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/role');
                    },
                    child: Text(
                      _selectedRole == "buyer" ? 'Buyer' : 'Farmer',
                      style: TextStyle(
                        color: Colors.green.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
