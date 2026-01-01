import 'package:flutter/material.dart';
import 'language_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _iconController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _iconAnimation;

  @override
  void initState() {
    super.initState();

    // Fade animation for title & tagline
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();

    // Scale animation: Controller stays 0-1, scale applied via Tween
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    );

    // Animation for moving farmer & buyer icons
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _iconAnimation = CurvedAnimation(
      parent: _iconController,
      curve: Curves.easeInOut,
    );

    // Navigate after 6 seconds
    Future.delayed(const Duration(seconds: 10), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LanguageScreen()),
      );
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade800, Colors.green.shade400],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Optional floating farm icons
          const Positioned(
            top: 50,
            left: 30,
            child: Icon(Icons.grass, color: Colors.white24, size: 50),
          ),
          const Positioned(
            top: 150,
            right: 40,
            child: Icon(Icons.eco, color: Colors.white24, size: 60),
          ),

          // Center content
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App title with scale applied via Tween
                  ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.9,
                      end: 1.1,
                    ).animate(_scaleAnimation),
                    child: Text(
                      "KISAN SETU",
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellow.shade600,
                        letterSpacing: 4,
                        shadows: const [
                          Shadow(
                            color: Colors.black87,
                            blurRadius: 8,
                            offset: Offset(3, 3),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tagline
                  const Text(
                    "Waste to Wealth. Farmers to Buyers.",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // Moving farmer & buyer icons
                  SizedBox(
                    height: 60,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: _iconAnimation,
                      builder: (context, child) {
                        final safeValue = _iconAnimation.value.clamp(0.0, 1.0);

                        final iconLeftPos =
                            safeValue * (screenWidth - 50); // 50 = icon size
                        final iconRightPos =
                            (1 - safeValue) * (screenWidth - 50);

                        return Stack(
                          children: [
                            Positioned(
                              left: iconLeftPos,
                              child: Icon(
                                Icons.agriculture,
                                color: Colors.yellow.shade400,
                                size: 40,
                              ),
                            ),
                            Positioned(
                              left: iconRightPos,
                              child: Icon(
                                Icons.shopping_cart,
                                color: Colors.blue.shade300,
                                size: 40,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
