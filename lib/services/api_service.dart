import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// API Service for communicating with backend that connects to RDS MySQL
///
/// This service handles all HTTP requests to your backend API.
/// The backend API connects to AWS RDS MySQL database.
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Dio? _dio;
  String? _authToken;

  // Check if initialized
  bool get _isInitialized => _dio != null;

  /// Initialize the API service
  ///
  /// [baseUrl] - Your backend API base URL (e.g., 'https://api.yourdomain.com')
  ///
  /// Example:
  /// ```dart
  /// await ApiService().initialize('https://api.electrospot.com');
  /// ```
  Future<void> initialize(String baseUrl) async {
    if (baseUrl.isEmpty) {
      throw Exception('API base URL cannot be empty');
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        // Web-specific: Enable credentials for CORS
        followRedirects: true,
        validateStatus: (status) => status! < 500,
      ),
    );

    // Load saved auth token
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');

    // Add interceptors
    _dio!.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );
    _dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add auth token if available
          if (_authToken != null) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          // Handle errors globally
          if (error.response?.statusCode == 401) {
            // Token expired, clear and redirect to login
            _authToken = null;
            SharedPreferences.getInstance().then((prefs) {
              prefs.remove('auth_token');
            });
          }
          return handler.next(error);
        },
      ),
    );
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw Exception(
        'API service not initialized. Call ApiService().initialize(baseUrl) first.',
      );
    }
  }

  /// Set authentication token
  Future<void> setAuthToken(String token) async {
    _ensureInitialized();
    _authToken = token;
    _dio!.options.headers['Authorization'] = 'Bearer $token';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  /// Clear authentication token
  Future<void> clearAuthToken() async {
    _ensureInitialized();
    _authToken = null;
    _dio!.options.headers.remove('Authorization');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // ==================== Authentication Endpoints ====================

  /// Login user
  ///
  /// Example:
  /// ```dart
  /// final response = await ApiService().login('user@example.com', 'password');
  /// await ApiService().setAuthToken(response['token']);
  /// ```
  Future<Map<String, dynamic>> login(String email, String password) async {
    _ensureInitialized();
    try {
      final response = await _dio!.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Register new user
  ///
  /// Example:
  /// ```dart
  /// final response = await ApiService().register(
  ///   'John Doe',
  ///   'user@example.com',
  ///   'password123',
  ///   '+1234567890', // required
  /// );
  /// ```
  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    _ensureInitialized();
    try {
      final response = await _dio!.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Logout user
  Future<void> logout() async {
    _ensureInitialized();
    try {
      await _dio!.post('/auth/logout');
      await clearAuthToken();
    } catch (e) {
      // Even if request fails, clear local token
      await clearAuthToken();
    }
  }

  // ==================== Charging Stations ====================

  /// Get all charging stations
  ///
  /// Example:
  /// ```dart
  /// final stations = await ApiService().getChargingStations();
  /// ```
  Future<List<Map<String, dynamic>>> getChargingStations() async {
    _ensureInitialized();
    try {
      final response = await _dio!.get('/stations');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get charging station by ID
  ///
  /// Example:
  /// ```dart
  /// final station = await ApiService().getChargingStation('station123');
  /// ```
  Future<Map<String, dynamic>> getChargingStation(String stationId) async {
    _ensureInitialized();
    try {
      final response = await _dio!.get('/stations/$stationId');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Search charging stations by location
  ///
  /// Example:
  /// ```dart
  /// final stations = await ApiService().searchStations(
  ///   latitude: 28.6139,
  ///   longitude: 77.2090,
  ///   radiusKm: 10.0,
  /// );
  /// ```
  Future<List<Map<String, dynamic>>> searchStations({
    required double latitude,
    required double longitude,
    double? radiusKm,
  }) async {
    _ensureInitialized();
    try {
      final response = await _dio!.get(
        '/stations/search',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          if (radiusKm != null) 'radius': radiusKm,
        },
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== Bookings ====================

  /// Create a booking
  ///
  /// Example:
  /// ```dart
  /// final booking = await ApiService().createBooking(
  ///   stationId: 'station123',
  ///   startTime: DateTime.now(),
  ///   duration: 60, // minutes
  /// );
  /// ```
  Future<Map<String, dynamic>> createBooking({
    required String stationId,
    required DateTime startTime,
    int? duration,
  }) async {
    _ensureInitialized();
    try {
      final response = await _dio!.post(
        '/bookings',
        data: {
          'station_id': stationId,
          'start_time': startTime.toIso8601String(),
          if (duration != null) 'duration': duration,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get user bookings
  ///
  /// Example:
  /// ```dart
  /// final bookings = await ApiService().getUserBookings();
  /// ```
  Future<List<Map<String, dynamic>>> getUserBookings() async {
    _ensureInitialized();
    try {
      final response = await _dio!.get('/bookings');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Cancel a booking
  ///
  /// Example:
  /// ```dart
  /// await ApiService().cancelBooking('booking123');
  /// ```
  Future<void> cancelBooking(String bookingId) async {
    _ensureInitialized();
    try {
      await _dio!.delete('/bookings/$bookingId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== User Profile ====================

  /// Get user profile
  ///
  /// Example:
  /// ```dart
  /// final profile = await ApiService().getUserProfile();
  /// ```
  Future<Map<String, dynamic>> getUserProfile() async {
    _ensureInitialized();
    try {
      final response = await _dio!.get('/users/profile');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update user profile
  ///
  /// Example:
  /// ```dart
  /// await ApiService().updateUserProfile(name: 'Jane Doe');
  /// ```
  Future<Map<String, dynamic>> updateUserProfile({
    String? name,
    String? email,
    String? phone,
  }) async {
    _ensureInitialized();
    try {
      final response = await _dio!.put(
        '/users/profile',
        data: {
          if (name != null) 'name': name,
          if (email != null) 'email': email,
          if (phone != null) 'phone': phone,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== Helper Methods ====================

  /// Handle API errors
  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        // Server responded with error
        final message =
            error.response?.data?['message'] ??
            error.response?.data?['error'] ??
            'An error occurred';
        return message.toString();
      } else if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'Connection timeout. Please check your internet connection and ensure the backend server is running.';
      } else if (error.type == DioExceptionType.connectionError) {
        if (kIsWeb) {
          return 'Cannot connect to server. Make sure:\n'
              '1. Backend server is running (cd backend && npm start)\n'
              '2. Server is accessible at http://localhost:3000\n'
              '3. Try opening http://localhost:3000/health in your browser\n'
              '4. Check browser console (F12) for detailed errors';
        } else {
          return 'Cannot connect to server. Please check:\n'
              '1. Backend server is running\n'
              '2. API URL is correct\n'
              '3. Firewall allows the connection';
        }
      } else if (error.type == DioExceptionType.badResponse) {
        return 'Server error occurred';
      } else {
        final errorMsg = error.message ?? 'Unknown error';
        if (errorMsg.contains('Failed host lookup') ||
            errorMsg.contains('Connection refused') ||
            errorMsg.contains('Network is unreachable')) {
          return 'Network error: Cannot reach the server. '
              'Please check if the backend is running and the URL is correct.';
        }
        return 'Network error: $errorMsg';
      }
    }
    return 'An unexpected error occurred: $error';
  }

  /// Check if API service is initialized
  bool get isInitialized => _isInitialized;

  /// Get current base URL
  String? get baseUrl => _isInitialized ? _dio!.options.baseUrl : null;

  /// Make a custom GET request
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    _ensureInitialized();
    try {
      final response = await _dio!.get(path, queryParameters: queryParameters);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Make a custom POST request
  Future<dynamic> post(String path, {dynamic data}) async {
    _ensureInitialized();
    try {
      final response = await _dio!.post(path, data: data);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Make a custom PUT request
  Future<dynamic> put(String path, {dynamic data}) async {
    _ensureInitialized();
    try {
      final response = await _dio!.put(path, data: data);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Make a custom DELETE request
  Future<dynamic> delete(String path) async {
    _ensureInitialized();
    try {
      final response = await _dio!.delete(path);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }
}
