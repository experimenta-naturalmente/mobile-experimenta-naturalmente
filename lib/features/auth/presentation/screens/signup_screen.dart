import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turismo_rural_frontend/core/data/repositories/user_data_repository.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _cpfController;
  late TextEditingController _phoneController;
  late TextEditingController _passwordController;

  static const Color _olive = Color(0xFF53633C);
  static const Color _labelColor = Color(0xFF3F4A2C);
  static const Color _circleColor = Color(0xFFE9FFCA);
  static const Color _titleStart = Color(0xFF57683F);
  static const Color _titleEnd = Color(0xFF89A365);

  // Reference prototype is 397x854.
  static const double _designWidth = 397;
  static const double _designHeight = 854;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _cpfController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cpfController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, preencha todos os campos')),
      );
      return;
    }

    // Validate email format
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(_emailController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email inválido')),
      );
      return;
    }

    final userDataRepository = context.read<UserDataRepository>();
    try {
      // Create user with Firebase Auth
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Update user display name
      await userCredential.user?.updateDisplayName(_nameController.text);

      if (userCredential.user != null) {
        await userDataRepository.saveProfile(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          cpf: _cpfController.text.trim(),
          phone: _phoneController.text.trim(),
        );
      }

      if (!mounted) return;

      // Save login state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastro realizado com sucesso!')),
      );

      // Navigate back to login screen after short delay
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Erro ao criar conta';

      if (e.code == 'weak-password') {
        errorMessage = 'A senha é muito fraca (mínimo 6 caracteres)';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Email já cadastrado';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Email inválido';
      } else if (e.code == 'operation-not-allowed') {
        errorMessage = 'Cadastro indisponível no momento';
      } else if (e.code == 'invalid-api-key' ||
          (e.code == 'internal-error' &&
              (e.message?.contains('API key not valid') ?? false))) {
        errorMessage =
            'Configuracao do Firebase invalida. Verifique o google-services.json.';
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: ${e.toString()}')),
      );
    }
  }

  TextStyle _josefin({
    double? fontSize,
    FontWeight? fontWeight,
    Color color = _olive,
  }) {
    return GoogleFonts.josefinSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topInset = MediaQuery.of(context).padding.top;
    final sx = size.width / _designWidth;
    final sy = size.height / _designHeight;
    final circleRadius = 314 * sx;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            left: 497 * sx - circleRadius,
            top: 4 * sy - circleRadius,
            child: Container(
              width: circleRadius * 2,
              height: circleRadius * 2,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: _circleColor,
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            width: 322 * sx,
            height: 758 * sy,
            child: Image.asset(
              'assets/images/pinheiro_suave.png',
              fit: BoxFit.fill,
            ),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.only(top: topInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 6 * sy),
                _buildHeader(context, sx),
                SizedBox(height: 72 * sy),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 57 * sx),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTextField(
                        label: 'Nome',
                        controller: _nameController,
                      ),
                      SizedBox(height: 28 * sy),
                      _buildTextField(
                        label: 'Email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: 28 * sy),
                      _buildTextField(
                        label: 'CPF',
                        controller: _cpfController,
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: 28 * sy),
                      _buildTextField(
                        label: 'Telefone',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      SizedBox(height: 28 * sy),
                      _buildTextField(
                        label: 'Senha',
                        controller: _passwordController,
                        obscureText: true,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 72 * sy),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 35 * sx),
                  child: _buildSaveButton(),
                ),
                SizedBox(height: 24 * sy),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double sx) {
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 12 * sx,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
                size: 22,
              ),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: [_titleStart, _titleEnd],
            ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
            child: Text(
              'Cadastro',
              style: _josefin(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      height: 60,
      child: ElevatedButton(
        onPressed: _signup,
        style: ElevatedButton.styleFrom(
          backgroundColor: _olive,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.35),
          shape: const StadiumBorder(),
        ),
        child: Text(
          'Salvar',
          style: _josefin(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: _olive, width: 1.5),
    );
    final labelStyle = _josefin(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: _labelColor,
    );
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      cursorColor: _olive,
      style: _josefin(fontSize: 16, color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: labelStyle,
        floatingLabelStyle: labelStyle,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: _olive, width: 2),
        ),
        border: border,
      ),
    );
  }
}
