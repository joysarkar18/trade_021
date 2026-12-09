import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'login_state.dart';

/// Manages login interactions and persists login status via [AuthSessionService].
class LoginCubit extends Cubit<LoginState> {
  final AuthSessionService? authSession;

  LoginCubit({this.authSession}) : super(const LoginState());

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> completeLogin({String? email}) async {
    await authSession?.login(email: email);
    if (!isClosed) {
      emit(state.copyWith(isLoginCompleted: true));
    }
  }

  void resetFlow() {
    emit(state.copyWith(isLoginCompleted: false));
  }
}
