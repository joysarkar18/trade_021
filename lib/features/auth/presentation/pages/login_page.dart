import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/routes/app_routes.dart';
import '../bloc/login_cubit.dart';
import '../bloc/login_state.dart';
import '../widgets/auth_action_sheets.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/brand_logo.dart';
import '../widgets/gold_gradient_button.dart';

/// Initial login screen displayed when the app opens.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginCubit>(
      create: (_) => sl<LoginCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _loginButtonKey = GlobalKey();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      context.read<LoginCubit>().completeLogin(email: _emailController.text);
    }
  }

  Future<void> _onForgotPasswordPressed() async {
    FocusScope.of(context).unfocus();
    final email = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => const ForgotPasswordSheet(),
    );

    if (!mounted || email == null || email.isEmpty) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Password reset link sent to $email')),
      );
  }

  void _onSignUpPressed() {
    FocusScope.of(context).unfocus();
    context.pushNamed(Names.signUp);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (previous, current) =>
          !previous.isLoginCompleted && current.isLoginCompleted,
      listener: (context, state) {
        if (!context.mounted) return;
        context.goNamed(Names.home);
      },
      child: AuthScaffold(
        actionButtonKey: _loginButtonKey,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Spacer(flex: 2),
              const BrandLogo(size: 76),
              const SizedBox(height: 18),
              Text(
                '021 Trade',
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
              const SizedBox(height: 40),
              AuthTextField(
                controller: _emailController,
                hintText: 'Email',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: AuthValidators.email,
              ),
              const SizedBox(height: 16),
              BlocBuilder<LoginCubit, LoginState>(
                buildWhen: (previous, current) =>
                    previous.obscurePassword != current.obscurePassword,
                builder: (context, state) {
                  return AuthTextField(
                    controller: _passwordController,
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: state.obscurePassword,
                    textInputAction: TextInputAction.done,
                    validator: AuthValidators.password,
                    onFieldSubmitted: (_) => _onLoginPressed(),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          context.read<LoginCubit>().togglePasswordVisibility(),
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
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _onForgotPasswordPressed,
                  child: Text(
                    'Forgot Password?',
                    style: textStyles.labelMedium?.copyWith(
                      color: colors.accentText,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              GoldGradientButton(
                key: _loginButtonKey,
                label: 'Log In',
                onPressed: _onLoginPressed,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: textStyles.bodyMedium,
                  ),
                  TextButton(
                    onPressed: _onSignUpPressed,
                    child: Text(
                      'Sign Up',
                      style: textStyles.labelMedium?.copyWith(
                        color: colors.accentText,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 3),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
