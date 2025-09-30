import 'package:chopper/chopper.dart';

part 'user_api_service.chopper.dart';

/// User API Service using Chopper for HTTP requests
@ChopperApi(baseUrl: '') // Empty base URL - will use client's base URL
abstract class UserApiService extends ChopperService {
  static UserApiService create([ChopperClient? client]) =>
      _$UserApiService(client);

  /// Fetch users from JSONPlaceholder API
  @Get(path: '/users')
  Future<Response> getUsers();
}
