import 'package:chopper/chopper.dart';
import '../../errors/exceptions.dart';

/// Error handling interceptor
class ErrorInterceptor implements ResponseInterceptor {
  @override
  Future<Response> onResponse(Response response) async {
    if (response.statusCode >= 400) {
      // Handle HTTP errors
      throw ServerException(
        'Server error: ${response.statusCode}',
        code: response.statusCode.toString(),
      );
    }
    return response;
  }
}
