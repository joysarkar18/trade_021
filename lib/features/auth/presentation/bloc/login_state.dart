import 'package:equatable/equatable.dart';

/// UI state for the login screen flow.
final class LoginState extends Equatable {
  final bool obscurePassword;
  final bool isLoginCompleted;

  const LoginState({
    this.obscurePassword = true,
    this.isLoginCompleted = false,
  });

  LoginState copyWith({
    bool? obscurePassword,
    bool? isLoginCompleted,
  }) {
    return LoginState(
      obscurePassword: obscurePassword ?? this.obscurePassword,
      isLoginCompleted: isLoginCompleted ?? this.isLoginCompleted,
    );
  }

  @override
  List<Object> get props => [obscurePassword, isLoginCompleted];
}
