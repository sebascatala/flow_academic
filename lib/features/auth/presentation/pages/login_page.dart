import 'package:flow_academic/features/auth/presentation/pages/register_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (context.read<AuthProvider>().isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final authProvider = context.read<AuthProvider>();

    await authProvider.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (!mounted) return;

    if (authProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 40,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 400,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.stretch,
                  children: [
                    _buildBrand(context),

                    const SizedBox(height: 48),

                    _buildHeading(context),

                    const SizedBox(height: 32),

                    _buildEmailField(context),

                    const SizedBox(height: 20),

                    _buildPasswordField(context),

                    const SizedBox(height: 32),

                    _buildSubmitButton(isLoading),

                    const SizedBox(height: 20),

                    _buildRegisterLink(context),

                    const SizedBox(height: 40),

                    _buildFooter(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // IDENTIDAD DE MARCA

  Widget _buildBrand(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 108,
          height: 108,
          fit: BoxFit.contain,
          semanticLabel: 'Logo de FlowAcademic',
        ),

        const SizedBox(height: 20),

        Text(
          'FlowAcademic',
          textAlign: TextAlign.center,
          style: tema.headlineMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Todo fluye cuando hay orden.',
          textAlign: TextAlign.center,
          style: tema.bodyMedium?.copyWith(
            color: AppColors.deepSage,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ENCABEZADO

  Widget _buildHeading(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bienvenido de nuevo.',
          style: tema.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.7,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Tu espacio académico te espera.',
          style: tema.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ESTILO DE LOS CAMPOS

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,

      prefixIcon: Icon(
        icon,
        color: AppColors.sage,
        size: 21,
      ),

      suffixIcon: suffixIcon,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFD5D9D2),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.deepSage,
          width: 1.5,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.error,
        ),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 1.5,
        ),
      ),
    );
  }

  // CORREO ELECTRÓNICO

  Widget _buildEmailField(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Correo electrónico',
          style: tema.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,

          autofillHints: const [
            AutofillHints.email,
          ],

          decoration: _inputDecoration(
            hint: 'nombre@correo.com',
            icon: Icons.email_outlined,
          ).copyWith(
            labelText: 'Correo electrónico',
            floatingLabelBehavior:
            FloatingLabelBehavior.never,
          ),

          validator: (value) {
            if (value == null ||
                value.trim().isEmpty) {
              return 'Ingresa tu correo electrónico';
            }

            if (!value.contains('@')) {
              return 'Ingresa un correo válido';
            }

            return null;
          },
        ),
      ],
    );
  }

  // CONTRASEÑA

  Widget _buildPasswordField(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contraseña',
          style: tema.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,

          autofillHints: const [
            AutofillHints.password,
          ],

          onFieldSubmitted: (_) => _submit(),

          decoration: _inputDecoration(
            hint: 'Tu contraseña',
            icon: Icons.lock_outline,

            suffixIcon: IconButton(
              tooltip: _obscurePassword
                  ? 'Mostrar contraseña'
                  : 'Ocultar contraseña',

              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textSecondary,
                size: 21,
              ),

              onPressed: () {
                setState(() {
                  _obscurePassword =
                  !_obscurePassword;
                });
              },
            ),
          ).copyWith(
            labelText: 'Contraseña',
            floatingLabelBehavior:
            FloatingLabelBehavior.never,
          ),

          validator: (value) {
            if (value == null || value.length < 6) {
              return 'La contraseña debe tener al menos 6 caracteres';
            }

            return null;
          },
        ),
      ],
    );
  }

  // BOTÓN PRINCIPAL

  Widget _buildSubmitButton(bool isLoading) {
    return FilledButton(
      onPressed: isLoading ? null : _submit,

      style: FilledButton.styleFrom(
        backgroundColor: AppColors.deepSage,
        foregroundColor: Colors.white,

        minimumSize: const Size(
          double.infinity,
          54,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      child: isLoading
          ? const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      )
          : const Text(
        'Iniciar sesión',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // REGISTRO

  Widget _buildRegisterLink(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '¿No tienes cuenta?',
          style: tema.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RegisterPage(),
              ),
            );
          },

          child: const Text(
            'Regístrate aquí',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // PIE DE PÁGINA

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        const Divider(
          color: Color(0xFFE8EBE6),
        ),

        const SizedBox(height: 20),

        Text(
          'Encuentra tu ritmo.',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}