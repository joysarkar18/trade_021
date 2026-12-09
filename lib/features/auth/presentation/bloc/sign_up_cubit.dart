import 'package:flutter_bloc/flutter_bloc.dart';
import 'sign_up_state.dart';

/// Manages UI-only interactions and navigation flow for the sign-up screen.
class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit() : super(const SignUpState());

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void toggleConfirmPasswordVisibility() {
    emit(
      state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword),
    );
  }

  void completeSignUp() {
    emit(state.copyWith(isSignUpCompleted: true));
  }
}
