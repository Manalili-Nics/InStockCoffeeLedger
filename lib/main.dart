import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const InventoryApp());
}

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    const espresso = Color(0xFF3E2723);
    const walnut = Color(0xFF6D4C41);
    const parchment = Color(0xFFFAF6F0);
    const cardCream = Color(0xFFF3ECE2);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: espresso,
      primary: espresso,
      onPrimary: Colors.white,
      secondary: walnut,
      onSecondary: Colors.white,
      surface: parchment,
      onSurface: const Color(0xFF241512),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'In Stock Coffee Ledger',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFE6DDD2),
        cardTheme: CardThemeData(
          color: cardCream,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFD7C7B8)),
          ),
        ),
      ),
      // Wraps every pushed route inside the mobile phone bezel on desktop/web
      builder: (context, child) {
        return MobileFrameShell(child: child ?? const SizedBox.shrink());
      },
      home: SplashScreen(),
    );
  }
}

class MobileFrameShell extends StatelessWidget {
  final Widget child;
  const MobileFrameShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 520;
    if (!isWide) return child;

    return Scaffold(
      backgroundColor: const Color(0xFFD7C9BA),
      body: Center(
        child: Container(
          width: 390,
          height: 820,
          margin: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF6F0),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: const Color(0xFF2B1B17), width: 8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33241512),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: child,
          ),
        ),
      ),
    );
  }
}
