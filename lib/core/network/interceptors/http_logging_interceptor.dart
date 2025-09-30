import 'package:chopper/chopper.dart';
import 'package:flutter/foundation.dart';

/// Custom HTTP logging interceptor for debugging
class CustomHttpLoggingInterceptor
    implements RequestInterceptor, ResponseInterceptor {
  @override
  Future<Request> onRequest(Request request) async {
    // Use debugPrint instead of print for production safety
    debugPrint('${request.method} ${request.url}');
    debugPrint('Request headers: ${request.headers}');
    if (request.body != null) {
      debugPrint('Request body: ${request.body}');
    }
    return request;
  }

  @override
  Future<Response> onResponse(Response response) async {
    debugPrint('${response.statusCode} ${response.base.request?.url}');
    debugPrint('Response headers: ${response.headers}');
    if (response.body != null) {
      debugPrint('Response body: ${response.body}');
    }
    return response;
  }
}
