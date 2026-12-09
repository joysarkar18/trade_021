import 'package:equatable/equatable.dart';

/// UI state for the sign-up screen flow.
final class SignUpState extends Equatable {
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool isSignUpCompleted;

  const SignUpState({
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.isSignUpCompleted = false,
  });

  SignUpState copyWith({
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    bool? isSignUpCompleted,
  }) {
    return SignUpState(
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword:
          obscureConfirmPassword ?? this.obscureConfirmPassword,
      isSignUpCompleted: isSignUpCompleted ?? this.isSignUpCompleted,
    );
  }

  @override
  List<Object> get props => [
        obscurePassword,
        obscureConfirmPassword,
        isSignUpCompleted,
      ];
}
