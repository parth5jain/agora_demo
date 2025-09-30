import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/user.dart';

/// Simple Authentication API service with demo credentials
class AuthService {
  // Demo credentials for testing
  static const Map<String, String> _demoCredentials = {
    'demo@example.com': 'password123',
    'test@test.com': '123456',
    'admin@admin.com': 'admin123',
    'user@user.com': 'user123',
  };

  /// Simple login endpoint with demo credentials
  Future<LoginResponse> login(LoginRequest request) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Check demo credentials
      final storedPassword = _demoCredentials[request.email.toLowerCase()];

      if (storedPassword != null && storedPassword == request.password) {
        // Successful login
        return LoginResponse(
          success: true,
          message: 'Login successful!',
          user: User(
            id: '1',
            email: request.email,
            firstName: _getFirstName(request.email),
            lastName: 'User',
            avatar: 'https://reqres.in/img/faces/1-image.jpg',
          ),
        );
      } else {
        // Invalid credentials
        return const LoginResponse(
          success: false,
          message: 'Invalid email or password',
        );
      }
    } catch (e) {
      return LoginResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  /// Extract first name from email for demo purposes
  String _getFirstName(String email) {
    final name = email.split('@')[0];
    return name[0].toUpperCase() + name.substring(1);
  }

  /// Get available demo credentials for display
  static List<String> getDemoCredentials() {
    return _demoCredentials.keys.toList();
  }
}
