import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';
import '../../data/models/login_request.dart';
import '../../data/datasources/auth_service.dart';

/// Authentication Cubit for managing login state
class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit({AuthService? authService})
    : _authService = authService ?? AuthService(),
      super(const AuthState());

  /// Login with email and password
  Future<void> login(String email, String password) async {
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));

    try {
      final request = LoginRequest(email: email, password: password);
      final response = await _authService.login(request);

      if (response.success && response.user != null) {
        emit(
          state.copyWith(status: AuthStatus.authenticated, user: response.user),
        );
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            errorMessage: response.message ?? 'Login failed',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: 'Network error: ${e.toString()}',
        ),
      );
    }
  }

  /// Logout user
  void logout() {
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Clear error message
  void clearError() {
    if (state.hasError) {
      emit(state.copyWith(errorMessage: null));
    }
  }
}
