import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/error_handler.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/loading_indicator.dart';
import 'package:turismo_rural_frontend/features/auth/bloc/login_bloc.dart';
import 'package:turismo_rural_frontend/features/auth/bloc/login_event.dart';
import 'package:turismo_rural_frontend/features/auth/bloc/login_state.dart';
import 'package:turismo_rural_frontend/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:turismo_rural_frontend/features/auth/presentation/screens/signup_screen.dart';
import 'package:turismo_rural_frontend/features/auth/presentation/screens/user_profile_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _saveLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
  }

  @override
  Widget build(BuildContext context) {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();

    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) async {
          if (state is LoginSubmitError) {
            _showErrorDialog(context, state.error, passwordController);
          }
          if (state is ProfileState) {
            await _saveLogin();
          }
        },
        child: BlocBuilder<LoginBloc, LoginState>(
          builder: (BuildContext context, LoginState state) {
            if (state is ProfileState) {
              return UserProfileScreen(user: state.user);
            }
            if (state is LoginSubmitLoading) {
              return Stack(
                children: [
                  _buildLoginPage(
                    context,
                    usernameController,
                    passwordController,
                    true,
                  ),
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: ColoredBox(
                      color: Colors.black.withOpacity(0.5),
                    ),
                  ),
                  const LoadingIndicator(),
                ],
              );
            }
            var obscuredPassword = true;
            if (state is LoginInitial) {
              obscuredPassword = state.obscuredPassword;
            }
            return _buildLoginPage(
              context,
              usernameController,
              passwordController,
              obscuredPassword,
            );
          },
        ),
      ),
    );
  }

  void _showErrorDialog(
    BuildContext context,
    String error,
    TextEditingController passwordController,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Não foi possível entrar',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          describeError(error),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () {
              passwordController.clear();
              Navigator.of(context).pop();
              context.read<LoginBloc>().add(LoginClear());
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static const Color _olive = Color(0xFF5B6842);
  static const Color _mintFill = Color(0xFFD8EDC4);
  static const Color _circle = Color(0xFFD4E8B8);

  Widget _buildLoginPage(
    BuildContext context,
    TextEditingController usernameController,
    TextEditingController passwordController,
    bool obscuredPassword,
  ) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final circleSize = screenWidth * 1.15;

    return Stack(
      children: [
        Positioned(
          top: -circleSize * 0.72,
          right: -circleSize * 0.42,
          child: Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _circle.withOpacity(0.75),
            ),
          ),
        ),
        Positioned(
          bottom: -circleSize * 0.72,
          left: -circleSize * 0.42,
          child: Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _circle.withOpacity(0.75),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.1,
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _welcomeText(context),
                  Padding(
                    padding: const EdgeInsets.only(top: 28, bottom: 16),
                    child: _discoverConnectShareText(context),
                  ),
                  Form(
                    child: Column(
                      children: [
                        _usernameField(
                          context,
                          usernameController,
                        ),
                        SizedBox(height: screenHeight * 0.018),
                        _passwordField(
                          context,
                          obscuredPassword,
                          passwordController,
                        ),
                        _forgotPasswordButton(context),
                        SizedBox(height: screenHeight * 0.02),
                        _loginButton(
                          context,
                          usernameController,
                          passwordController,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.06),
                  _buildSignupLink(context),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _loginButton(
    BuildContext context,
    TextEditingController usernameController,
    TextEditingController passwordController,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () {
          context.read<LoginBloc>().add(
                LoginSubmit(
                  usernameController.text,
                  passwordController.text,
                ),
              );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _olive,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Entrar',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    Widget? suffixIcon,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFB7D39A)),
    );
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: _mintFill,
      labelStyle: const TextStyle(color: Color(0xFF6B7A55)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _olive, width: 1.4),
      ),
      border: border,
      suffixIcon: suffixIcon,
    );
  }

  Widget _buildSignupLink(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SignupScreen(),
            ),
          );
        },
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _olive,
                ),
            children: const [
              TextSpan(
                text: 'Ainda não tem uma conta?\n',
              ),
              TextSpan(
                text: 'Cadastrar',
                style: TextStyle(
                  color: _olive,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _welcomeText(BuildContext context) {
    return const Text(
      'Olá,\nseja bem-vindo!',
      textAlign: TextAlign.left,
      style: TextStyle(
        color: _olive,
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.15,
      ),
    );
  }

  Widget _discoverConnectShareText(BuildContext context) {
    return Text(
      'Descubra. Conecte. Divulgue.',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: _olive,
          ),
    );
  }

  Widget _usernameField(
    BuildContext context,
    TextEditingController controller,
  ) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      decoration: _fieldDecoration(label: 'Email'),
    );
  }

  Widget _passwordField(
    BuildContext context,
    bool obscureText,
    TextEditingController controller,
  ) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: _fieldDecoration(
        label: 'Senha',
        suffixIcon: IconButton(
          icon: Icon(
            obscureText
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: _olive,
          ),
          onPressed: () {
            context.read<LoginBloc>().add(LoginToggleObscuredText(obscureText));
          },
        ),
      ),
    );
  }

  Widget _forgotPasswordButton(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ForgotPasswordScreen(),
            ),
          );
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          'Esqueci minha senha',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF7A8A66),
              ),
        ),
      ),
    );
  }
}
