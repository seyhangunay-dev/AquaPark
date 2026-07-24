import 'dart:async';
import 'package:rxdart/rxdart.dart';
import '../../service_locator.dart';
import 'login_service.dart';
import 'package:easy_localization/easy_localization.dart';

/// Represents the complete state for authentication
class LoginState {
  final bool isLoading;
  final String? idError;
  final String? usernameError;
  final String? passwordError;
  final String message;
  final bool isSuccess;

  LoginState({
    this.isLoading = false,
    this.idError,
    this.usernameError,
    this.passwordError,
    this.message = '',
    this.isSuccess = false,
  });

  /// Create a copy of current state with updated fields
  LoginState copyWith({
    bool? isLoading,
    String? idError,
    String? usernameError,
    String? passwordError,
    String? message,
    bool? isSuccess,
    bool clearErrors = false,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      idError: clearErrors ? null : (idError ?? this.idError),
      usernameError: clearErrors ? null : (usernameError ?? this.usernameError),
      passwordError: clearErrors ? null : (passwordError ?? this.passwordError),
      message: message ?? this.message,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class LoginProvider {
  final loginService = getIt<LoginService>();

  final state$ = BehaviorSubject<LoginState>.seeded(LoginState());

  LoginState get _state => state$.value;

  /// One-shot event for page navigation on login success
  final loginSuccess$ = PublishSubject<void>();

  Future<void> login(String id, String username, String password) async {
    state$.add(
      _state.copyWith(clearErrors: true, message: '', isSuccess: false),
    );

    bool hasError = false;
    String? idError;
    String? usernameError;
    String? passwordError;

    if (id.isEmpty) {
      idError = 'This field cannot be empty'.tr();
      hasError = true;
    }
    if (username.isEmpty) {
      usernameError = 'This field cannot be empty'.tr();
      hasError = true;
    }
    if (password.isEmpty) {
      passwordError = 'This field cannot be empty'.tr();
      hasError = true;
    }

    if (hasError) {
      state$.add(
        _state.copyWith(
          idError: idError,
          usernameError: usernameError,
          passwordError: passwordError,
          isSuccess: false,
        ),
      );
      return;
    }

    state$.add(_state.copyWith(isLoading: true));

    try {
      // Step 1: Fetch tenant API address from master endpoint
      final masterOk = await loginService.masterLogin(id);
      if (!masterOk) {
        state$.add(
          _state.copyWith(
            message: 'Tenant not found or server unreachable'.tr(),
            isLoading: false,
            isSuccess: false,
          ),
        );
        return;
      }

      // Step 2: Main authentication request
      final success = await loginService.login(id, username, password);
      if (success) {
        state$.add(
          _state.copyWith(
            message: 'Login successful'.tr(),
            isLoading: false,
            isSuccess: true,
          ),
        );
        loginSuccess$.add(null);
      } else {
        state$.add(
          _state.copyWith(
            message: 'Incorrect username or password'.tr(),
            isLoading: false,
            isSuccess: false,
          ),
        );
      }
    } on TimeoutException catch (_) {
      state$.add(
        _state.copyWith(
          message: 'Request timed out'.tr(),
          isLoading: false,
          isSuccess: false,
        ),
      );
    } catch (e) {
      state$.add(
        _state.copyWith(
          message: 'Connection error'.tr(),
          isLoading: false,
          isSuccess: false,
        ),
      );
    }
  }

  void dispose() {
    state$.close();
    loginSuccess$.close();
  }
}
