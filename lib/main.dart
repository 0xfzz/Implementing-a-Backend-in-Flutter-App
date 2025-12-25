import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/screens/auth/create_account_screen.dart';
import 'package:uts_kelompok1/screens/auth/signin_screen.dart';
import 'package:uts_kelompok1/screens/account/profile_screen.dart';
import 'package:uts_kelompok1/screens/cart/cart_screen.dart';
import 'package:uts_kelompok1/screens/cart/checkout_screen.dart';
import 'package:uts_kelompok1/screens/home/home_screen.dart';
import 'package:uts_kelompok1/screens/onboarding/onboarding_page_view.dart';
import 'package:uts_kelompok1/screens/reviews/write_review_screen.dart';
import 'package:uts_kelompok1/services/appwrite_service.dart';
import 'package:uts_kelompok1/providers/auth_provider.dart';
import 'package:uts_kelompok1/providers/product_provider.dart';
import 'package:uts_kelompok1/providers/cart_provider.dart';
import 'package:uts_kelompok1/providers/order_provider.dart';
import 'package:uts_kelompok1/providers/review_provider.dart';
import 'package:uts_kelompok1/providers/notification_provider.dart';
import 'package:uts_kelompok1/providers/wishlist_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Appwrite
  AppwriteService().init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kede - Grocery App',
      routes: {
        '/welcome': (context) => const OnboardingPageView(),
        '/signin': (context) => const SignInScreen(),
        '/create-account': (context) => const CreateAccountScreen(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/write-review': (context) => const WriteReviewScreen(),
      },
      theme: ThemeData(
        primaryColor: const Color(0xFF6BBE3D),
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF6BBE3D),
          secondary: const Color(0xFF2C3E50),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6BBE3D),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            minimumSize: const Size(double.infinity, 56),
          ),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            color: Color(0xFF7F8C8D),
            fontSize: 16,
          ),
          labelLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _didCheck = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.checkAuthStatus();
      if (mounted) setState(() => _didCheck = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!_didCheck || auth.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (auth.isAuthenticated) {
          final user = auth.currentUser;
          return const HomeScreen();
        }

        return const OnboardingPageView();
      },
    );
  }
}
