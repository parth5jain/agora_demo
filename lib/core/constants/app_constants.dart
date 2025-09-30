/// Core constants for the Video Chat Flutter App
class AppConstants {
  // App Information
  static const String appName = 'Video Chat App';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'https://reqres.in/api';
  static const String loginEndpoint = '/login';
  static const String usersEndpoint = '/users';

  // Agora Configuration - Using Agora's official test App ID for tokenless access
  //TODO: Replace with your own App ID
  static const String agoraAppId = '';
  static const String agoraToken =
      ''; // Try empty token first for tokenless access
  static const String defaultChannelName = 'test_channel';

  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String usersCacheKey = 'users_cache';

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 10);

  // Pagination
  static const int defaultPageSize = 10;
  static const int maxRetryAttempts = 3;

  // Video Call Settings
  static const int videoWidth = 640;
  static const int videoHeight = 480;
  static const int frameRate = 15;
  static const int bitrate = 400;

  // Permissions
  static const List<String> requiredPermissions = [
    'camera',
    'microphone',
    'internet',
  ];
}
