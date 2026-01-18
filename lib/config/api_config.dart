/// API Configuration
///
/// This file contains the API base URL configuration.
/// Update this file based on your environment:
///
/// - Development: Use your local IP address or localhost
/// - Production: Use your deployed backend URL (AWS, etc.)
class ApiConfig {
  // Development URLs
  static const String localhost = 'http://localhost:3000';
  static const String localhostIPv4 = 'http://127.0.0.1:3000';

  // Production URLs (update these when deploying to AWS)
  // Option 1: Direct URL (update this with your actual backend URL)
  // Examples:
  // - EC2 Public IP: 'http://13.126.123.456:3000'
  // - EC2 Public DNS: 'http://ec2-xx-xx-xx-xx.ap-south-1.compute.amazonaws.com:3000'
  // - ALB with domain: 'https://api.yourdomain.com'
  // - Elastic Beanstalk: 'http://your-app.ap-south-1.elasticbeanstalk.com'
  static const String production = 'https://api.yourdomain.com';

  // Option 2: Use environment variable at build time
  // Build with: flutter build web --dart-define=BACKEND_URL=https://api.yourdomain.com
  static String get productionUrl {
    const String url = String.fromEnvironment(
      'BACKEND_URL',
      defaultValue: production,
    );
    return url;
  }

  // Detect if running on web
  static bool get isWeb => const bool.fromEnvironment('dart.library.html');

  // Get the appropriate API URL based on environment
  static String get baseUrl {
    // Check if running in production mode
    const bool isProduction = bool.fromEnvironment('dart.vm.product');

    // Check for custom backend URL from environment
    const String customUrl = String.fromEnvironment(
      'BACKEND_URL',
      defaultValue: '',
    );

    if (customUrl.isNotEmpty) {
      return customUrl;
    }

    if (isProduction) {
      return productionUrl;
    }

    // For web, use localhost (works in browser)
    if (isWeb) {
      return localhost;
    }

    // For mobile/desktop, you need to use your computer's IP address
    // Replace 'YOUR_LOCAL_IP' with your actual local IP address
    // Find it using: ipconfig (Windows) or ifconfig (Mac/Linux)
    // Example: 'http://192.168.1.100:3000'
    return localhost; // Default to localhost for mobile development
  }

  // Alternative: Use environment variable or platform-specific config
  // For now, return localhost and let user configure
  static String get defaultUrl => localhost;
}
