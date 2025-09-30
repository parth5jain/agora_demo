import 'package:chopper/chopper.dart';

/// Request interceptor to add default headers
class DefaultHeadersInterceptor implements RequestInterceptor {
  @override
  Future<Request> onRequest(Request request) async {
    final headers = <String, String>{
      ...request.headers,
      'Accept': 'application/json',
    };

    // Only add Content-Type for requests with body (POST, PUT, PATCH)
    if (request.method != 'GET' && request.method != 'DELETE') {
      headers['Content-Type'] = 'application/json';
    }

    return request.copyWith(headers: headers);
  }
}
