import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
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

  static const Color _olive = Color(0xFF55613A);
  static const Color _fieldFill = Color(0xFFE7FCC9);
  static const Color _fieldBorder = Color(0xFFA7D47C);
  static const Color _circleLight = Color(0xFFE6F7C8);
  static const Color _circleDark = Color(0xFFA3C979);

  // Reference prototype is 393x852.
  static const double _designWidth = 393;
  static const double _designHeight = 852;

  TextStyle _josefin({
    double? fontSize,
    FontWeight? fontWeight,
    Color color = _olive,
    double? height,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.josefinSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      decoration: decoration,
      decorationColor: color,
    );
  }

  Widget _buildLoginPage(
    BuildContext context,
    TextEditingController usernameController,
    TextEditingController passwordController,
    bool obscuredPassword,
  ) {
    final size = MediaQuery.of(context).size;
    final sx = size.width / _designWidth;
    final sy = size.height / _designHeight;
    final circleRadius = 340 * sx;

    return Stack(
      children: [
        Positioned(
          top: 0,
          right: 0,
          width: 331 * sx,
          height: size.height,
          child: Image.asset(
            'assets/images/araucaria.png',
            fit: BoxFit.fill,
          ),
        ),
        Positioned(
          left: -40 * sx - circleRadius,
          bottom: -(128 * sx + circleRadius),
          child: Container(
            width: circleRadius * 2,
            height: circleRadius * 2,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                stops: [0.15, 0.55],
                colors: [_circleLight, _circleDark],
              ),
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 32 * sx),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 56 * sy,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Navigator.of(context).canPop()
                        ? IconButton(
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.black,
                              size: 22,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          )
                        : null,
                  ),
                ),
                SizedBox(height: 30 * sy),
                _welcomeText(context),
                SizedBox(height: 120 * sy),
                _discoverConnectShareText(context),
                SizedBox(height: 14 * sy),
                Form(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10 * sx),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _usernameField(context, usernameController),
                        SizedBox(height: 22 * sy),
                        _passwordField(
                          context,
                          obscuredPassword,
                          passwordController,
                        ),
                        _forgotPasswordButton(context),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 34 * sy),
                _loginButton(
                  context,
                  usernameController,
                  passwordController,
                ),
                SizedBox(height: 82 * sy),
                _buildSignupLink(context),
                SizedBox(height: 24 * sy),
              ],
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
      height: 62,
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
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.35),
          shape: const StadiumBorder(),
        ),
        child: Text(
          'Entrar',
          style: _josefin(
            fontSize: 20,
            fontWeight: FontWeight.w700,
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
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: _fieldBorder, width: 1.5),
    );
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      filled: true,
      fillColor: _fieldFill,
      labelStyle: _josefin(fontSize: 14, color: const Color(0xFF3F4A2C)),
      floatingLabelStyle: _josefin(fontSize: 14, color: const Color(0xFF3F4A2C)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _olive, width: 1.5),
      ),
      border: border,
      suffixIcon: suffixIcon,
    );
  }

  Widget _buildSignupLink(BuildContext context) {
    return Column(
      children: [
        Text(
          'Ainda não tem uma conta?',
          textAlign: TextAlign.center,
          style: _josefin(fontSize: 16, color: const Color(0xFF3F4A2C)),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SignupScreen(),
              ),
            );
          },
          child: Text(
            'Cadastrar',
            style: _josefin(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _welcomeText(BuildContext context) {
    return Text(
      'Olá,\nseja bem-vindo!',
      textAlign: TextAlign.left,
      style: _josefin(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
    );
  }

  Widget _discoverConnectShareText(BuildContext context) {
    return Text(
      'Descubra. Conecte. Divulgue.',
      textAlign: TextAlign.center,
      style: _josefin(fontSize: 19),
    );
  }

  Widget _usernameField(
    BuildContext context,
    TextEditingController controller,
  ) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      cursorColor: _olive,
      style: _josefin(fontSize: 16, color: Colors.black87),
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
      cursorColor: _olive,
      style: _josefin(fontSize: 16, color: Colors.black87),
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
          padding: const EdgeInsets.only(top: 6, bottom: 4),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          'Esqueci minha senha',
          style: _josefin(fontSize: 12, color: const Color(0xFF3F4A2C)),
        ),
      ),
    );
  }
}
