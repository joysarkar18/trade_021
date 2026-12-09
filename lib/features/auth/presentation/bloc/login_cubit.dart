import 'package:flutter_bloc/flutter_bloc.dart';
import 'login_state.dart';

/// Manages UI-only interactions and navigation flow for the login screen.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginState());

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void completeLogin() {
    emit(state.copyWith(isLoginCompleted: true));
  }

  void resetFlow() {
    emit(state.copyWith(isLoginCompleted: false));
  }
}
