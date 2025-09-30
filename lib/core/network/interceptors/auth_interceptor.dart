import 'package:chopper/chopper.dart';

/// Authentication interceptor for adding tokens to requests
class AuthInterceptor implements RequestInterceptor {
  @override
  Future<Request> onRequest(Request request) async {
    // TODO: Add authentication token when available
    // final token = await getStoredToken();
    // if (token != null) {
    //   request = request.copyWith(
    //     headers: {
    //       ...request.headers,
    //       'Authorization': 'Bearer $token',
    //     },
    //   );
    // }
    return request;
  }
}
