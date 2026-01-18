import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'config/api_config.dart';
import 'config/theme.dart';
import 'pages/login_page.dart';
import 'pages/landing_page.dart';
import 'widgets/electrospot_loader.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize API service
  // The API URL is automatically determined based on environment:
  // - Production builds: Uses BACKEND_URL from build args or ApiConfig.production
  // - Development: Uses localhost
  //
  // For AWS deployment, build with:
  // flutter build web --release --dart-define=BACKEND_URL=https://api.yourdomain.com
  //
  // Or update ApiConfig.production in lib/config/api_config.dart

  // API URL - Uses localhost via `adb reverse` on Android
  final String apiUrl = ApiConfig.baseUrl;

  try {
    await ApiService().initialize(apiUrl);
  } catch (e) {
    // API initialization failed - will be handled by API service
  }

  runApp(const ElectrospotApp());
}

class ElectrospotApp extends StatelessWidget {
  const ElectrospotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ElectroSpot',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 900;

        if (isMobile) {
          // Redirect mobile users to login page
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const LoginPage()),
            );
          });
          return const ElectroSpotLoadingScreen(
            message: 'Opening Mobile App...',
            isFullScreen: true,
          );
        }

        // Desktop users see the landing page
        return const LandingPage();
      },
    );
  }
}
