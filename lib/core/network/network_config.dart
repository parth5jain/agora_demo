import 'package:chopper/chopper.dart';
import '../constants/app_constants.dart';
import 'interceptors/http_logging_interceptor.dart';
import 'interceptors/default_headers_interceptor.dart';
import '../../features/user_list/data/datasources/user_api_service.dart';

/// Network configuration and setup
class NetworkConfig {
  static late ChopperClient _client;

  /// Initialize the network client
  static void initialize() {
    _client = ChopperClient(
      baseUrl: Uri.parse(AppConstants.baseUrl),
      services: [
        // Register services using the official pattern from pub.dev example
        UserApiService.create(),
      ],
      interceptors: [
        DefaultHeadersInterceptor(),
        CustomHttpLoggingInterceptor(),
        // AuthInterceptor(), // Temporarily disabled for debugging
        // ErrorInterceptor(), // Temporarily disabled for debugging
      ],
      converter: const JsonConverter(),
    );
  }

  /// Get the configured client
  static ChopperClient get client => _client;
}
