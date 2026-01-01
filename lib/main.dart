import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';

// Common screens
import 'screens/splash_screen.dart';
import 'screens/language_screen.dart';
import 'screens/login_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/profile_screen.dart';

// Buyer screens
import 'screens/buyer/buyer_dashboard.dart';
import 'screens/buyer/my_orders.dart';
import 'screens/buyer/browse_categories.dart';
import 'screens/buyer/buyer_analytics_screen.dart';
import 'screens/buyer/view_items.dart';

// Seller screens
import 'screens/seller/seller_dashboard.dart';
import 'screens/seller/sell_waste.dart';
import 'screens/seller/seller_listings.dart';
import 'screens/seller/seller_accept.dart';
import 'screens/seller/seller_analytics_screen.dart';
import 'screens/seller/seller_diy.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase with platform-specific options
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Set persistence for web platform
    if (kIsWeb) {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    }
    
    // Initialize AuthService
    await AuthService.initialize();
    debugPrint('Firebase Auth and AuthService initialized successfully');

    // Verify Firebase Auth is properly initialized
    final auth = FirebaseAuth.instance;
    if (auth.app != null) {
      debugPrint('Firebase Auth app initialized: ${auth.app!.name}');
    }
  } catch (e) {
    debugPrint('Error initializing Firebase: $e');
    // Rethrow to prevent app from starting with broken Firebase
    rethrow;
  }
  runApp(const KisanSetuApp());
}

class KisanSetuApp extends StatelessWidget {
  const KisanSetuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kisan Setu',
      debugShowCheckedModeBanner: false,

      // Splash screen is the initial route
      initialRoute: "/",

      routes: {
        // Common routes
        "/": (context) => SplashScreen(),
        "/language": (context) => LanguageScreen(),
        "/login": (context) => LoginScreen(),
        "/role": (context) => const RoleSelectionScreen(),
  "/profile": (context) => const ProfileScreen(),

        // Buyer routes
        "/buyer": (context) => const BuyerDashboard(),
        "/myOrders": (context) => const MyOrders(),
        "/buyWaste": (context) => const BrowseCategories(),
        "/viewItem": (context) => const ViewItemScreen(),
        "/buyerAnalytics": (context) =>
            const BuyerAnalyticsScreen(), // ✅ Added route
        // Seller routes
        "/seller": (context) => const SellerDashboard(),
        "/sellWaste": (context) => const SellWaste(),
        "/listings": (context) => const SellerListings(),
        "/acceptOrders": (context) => const SellerAccept(),
        "/sellerAnalytics": (context) => const SellerAnalyticsScreen(),
        "/sellerDIY": (context) => const SellerDIYScreen(),
      },
    );
  }
}
