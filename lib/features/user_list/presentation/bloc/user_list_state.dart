import 'package:equatable/equatable.dart';
import '../../data/models/simple_user.dart';

/// User list status enum
enum UserListStatus { initial, loading, loaded, error, refreshing }

/// User list state model
class UserListState extends Equatable {
  final UserListStatus status;
  final List<SimpleUser> users;
  final String? errorMessage;
  final bool isOfflineMode;

  const UserListState({
    this.status = UserListStatus.initial,
    this.users = const [],
    this.errorMessage,
    this.isOfflineMode = false,
  });

  /// Check if there's an error
  bool get hasError => errorMessage != null;

  /// Check if users list is empty
  bool get isEmpty => users.isEmpty;

  /// Copy with method for immutable updates
  UserListState copyWith({
    UserListStatus? status,
    List<SimpleUser>? users,
    String? errorMessage,
    bool? isOfflineMode,
  }) {
    return UserListState(
      status: status ?? this.status,
      users: users ?? this.users,
      errorMessage: errorMessage ?? this.errorMessage,
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
    );
  }

  @override
  List<Object?> get props => [status, users, errorMessage, isOfflineMode];

  @override
  String toString() {
    return 'UserListState('
        'status: $status, '
        'users: ${users.length}, '
        'errorMessage: $errorMessage, '
        'isOfflineMode: $isOfflineMode'
        ')';
  }
}
