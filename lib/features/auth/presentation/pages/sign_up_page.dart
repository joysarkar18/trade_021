import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/routes/app_routes.dart';
import '../bloc/sign_up_cubit.dart';
import '../bloc/sign_up_state.dart';
import '../widgets/auth_action_sheets.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/brand_logo.dart';
import '../widgets/gold_gradient_button.dart';

/// Sign-up screen matching the 021 Trade visual identity and theme modes.
class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SignUpCubit>(
      create: (_) => sl<SignUpCubit>(),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSignUpPressed() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      context.read<SignUpCubit>().completeSignUp();
    }
  }

  void _onLogInPressed() {
    FocusScope.of(context).unfocus();
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(Names.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    return BlocListener<SignUpCubit, SignUpState>(
      listenWhen: (previous, current) =>
          !previous.isSignUpCompleted && current.isSignUpCompleted,
      listener: (context, state) {
        context.goNamed(Names.home);
      },
      child: AuthScaffold(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Spacer(flex: 2),
              const BrandLogo(size: 70),
              const SizedBox(height: 16),
              Text(
                'Create Account',
                style: textStyles.displayLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Trade Smarter. Grow Bigger.',
                style: textStyles.bodyLarge?.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              AuthTextField(
                controller: _nameController,
                hintText: 'Full Name',
                prefixIcon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                validator: AuthValidators.fullName,
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _emailController,
                hintText: 'Email',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                validator: AuthValidators.email,
              ),
              const SizedBox(height: 16),
              BlocBuilder<SignUpCubit, SignUpState>(
                buildWhen: (previous, current) =>
                    previous.obscurePassword != current.obscurePassword,
                builder: (context, state) {
                  return AuthTextField(
                    controller: _passwordController,
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: state.obscurePassword,
                    textInputAction: TextInputAction.next,
                    scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                    validator: AuthValidators.password,
                    suffixIcon: IconButton(
                      onPressed: () => context
                          .read<SignUpCubit>()
                          .togglePasswordVisibility(),
                      tooltip: state.obscurePassword
                          ? 'Show password'
                          : 'Hide password',
                      icon: Icon(
                        state.obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              BlocBuilder<SignUpCubit, SignUpState>(
                buildWhen: (previous, current) =>
                    previous.obscureConfirmPassword !=
                    current.obscureConfirmPassword,
                builder: (context, state) {
                  return AuthTextField(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: state.obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
                    validator: (value) => AuthValidators.confirmPassword(
                      value,
                      _passwordController.text,
                    ),
                    onFieldSubmitted: (_) => _onSignUpPressed(),
                    suffixIcon: IconButton(
                      onPressed: () => context
                          .read<SignUpCubit>()
                          .toggleConfirmPasswordVisibility(),
                      tooltip: state.obscureConfirmPassword
                          ? 'Show password'
                          : 'Hide password',
                      icon: Icon(
                        state.obscureConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),
              GoldGradientButton(
                label: 'Sign Up',
                onPressed: _onSignUpPressed,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: textStyles.bodyMedium,
                  ),
                  TextButton(
                    onPressed: _onLogInPressed,
                    child: Text(
                      'Log In',
                      style: textStyles.labelMedium?.copyWith(
                        color: colors.accentText,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 2),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
