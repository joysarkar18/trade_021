import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'sign_up_state.dart';

/// Manages sign-up interactions and persists login status via [AuthSessionService].
class SignUpCubit extends Cubit<SignUpState> {
  final AuthSessionService? authSession;

  SignUpCubit({this.authSession}) : super(const SignUpState());

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void toggleConfirmPasswordVisibility() {
    emit(
      state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword),
    );
  }

  Future<void> completeSignUp({String? email}) async {
    await authSession?.login(email: email);
    if (!isClosed) {
      emit(state.copyWith(isSignUpCompleted: true));
    }
  }
}
