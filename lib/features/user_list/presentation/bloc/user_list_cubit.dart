import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import '../../data/models/simple_user.dart';
import '../../data/models/user_list_response.dart';
import '../../data/datasources/user_api_service.dart';
import '../../data/datasources/user_cache_service.dart';
import '../../../../core/network/network_config.dart';
import 'user_list_state.dart';

/// User List Cubit for managing user list state and operations
class UserListCubit extends Cubit<UserListState> {
  final UserApiService _apiService;

  UserListCubit({UserApiService? apiService})
    : _apiService =
          apiService ?? NetworkConfig.client.getService<UserApiService>(),
      super(const UserListState()) {
    _initializeWithCache();
  }

  /// Initialize with cached data if available
  Future<void> _initializeWithCache() async {
    try {
      final hasCache = await UserCacheService.hasValidCache();
      if (hasCache) {
        await _loadFromCache();
      }
    } catch (e) {
      debugPrint('Error initializing with cache: $e');
    }
  }

  /// Load users from API
  Future<void> loadUsers({bool refresh = false}) async {
    try {
      if (refresh) {
        emit(
          state.copyWith(status: UserListStatus.refreshing, errorMessage: null),
        );
      } else {
        emit(
          state.copyWith(status: UserListStatus.loading, errorMessage: null),
        );
      }

      final response = await _apiService.getUsers();

      if (response.isSuccessful && response.body != null) {
        // Handle the case where response.body is a List instead of UserListResponse
        UserListResponse userListResponse;
        try {
          if (response.body is Map<String, dynamic>) {
            // Manual deserialization for reqres.in API (returns wrapped object)
            userListResponse = UserListResponse.fromJson(
              response.body as Map<String, dynamic>,
            );
          } else if (response.body is List<dynamic>) {
            // Manual deserialization for JSONPlaceholder API (returns array directly)
            userListResponse = UserListResponse.fromJson(
              response.body as List<dynamic>,
            );
          } else {
            // Use the already deserialized object
            userListResponse = response.body as UserListResponse;
          }
        } catch (e) {
          debugPrint('Error in UserListResponse.fromJson: $e');
          rethrow;
        }

        final apiUsers = userListResponse.data;
        final simpleUsers =
            apiUsers.map((apiUser) => SimpleUser.fromApiUser(apiUser)).toList();

        emit(
          state.copyWith(
            status: UserListStatus.loaded,
            users: simpleUsers,
            isOfflineMode: false,
            errorMessage: null,
          ),
        );

        // Save to cache
        await UserCacheService.saveUsers(simpleUsers);
      } else {
        throw Exception('Failed to fetch users: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error loading users: $e');

      // Try to load from cache if available
      await _loadFromCache();

      emit(
        state.copyWith(
          status: UserListStatus.error,
          errorMessage: 'Failed to load users: ${e.toString()}',
          isOfflineMode: true,
        ),
      );
    }
  }

  /// Refresh users list
  Future<void> refreshUsers() async {
    await loadUsers(refresh: true);
  }

  /// Load users from cache (offline mode)
  Future<void> _loadFromCache() async {
    try {
      final cachedUsers = await UserCacheService.loadUsers();
      if (cachedUsers != null && cachedUsers.isNotEmpty) {
        emit(
          state.copyWith(
            status: UserListStatus.loaded,
            users: cachedUsers,
            isOfflineMode: true,
            errorMessage: null,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error loading from cache: $e');
    }
  }

  /// Clear error message
  void clearError() {
    if (state.hasError) {
      emit(state.copyWith(errorMessage: null));
    }
  }
}
