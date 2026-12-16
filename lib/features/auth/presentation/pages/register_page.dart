import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

import '../providers/auth_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _carreraController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmarController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmacion = true;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _carreraController.dispose();
    _passwordController.dispose();
    _confirmarController.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();

    if (auth.isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    await auth.register(
      nombre: _nombreController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      carrera: _carreraController.text.trim(),
    );

    if (!mounted) return;

    if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: AppColors.error,
        ),
      );

      return;
    }

    if (auth.usuario != null) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.white,

      appBar: AppBar(),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              24, 16, 24, 40,
            ),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 400,
              ),

              child: AutofillGroup(
                child: Form(
                  key: _formKey,

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                    CrossAxisAlignment.stretch,

                    children: [
                      _buildBrand(context),

                      const SizedBox(height: 40),

                      _buildHeading(context),

                      const SizedBox(height: 32),

                      _buildNombre(),

                      const SizedBox(height: 20),

                      _buildEmail(),

                      const SizedBox(height: 20),

                      _buildCarrera(),

                      const SizedBox(height: 20),

                      _buildPassword(),

                      const SizedBox(height: 20),

                      _buildConfirmacion(),

                      const SizedBox(height: 32),

                      _buildSubmitButton(isLoading),

                      const SizedBox(height: 20),

                      _buildLoginLink(context, isLoading),

                      const SizedBox(height: 32),

                      _buildFooter(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // IDENTIDAD VISUAL

  Widget _buildBrand(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 88,
          height: 88,
          fit: BoxFit.contain,
          semanticLabel: 'Logo de FlowAcademic',
        ),

        const SizedBox(height: 16),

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

  Widget _buildHeading(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'COMIENZA TU CAMINO',
          style: tema.labelSmall?.copyWith(
            color: AppColors.deepSage,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Encuentra tu ritmo.',
          style: tema.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Crea tu espacio académico y comienza '
              'a organizar tu aprendizaje.',
          style: tema.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ESTILO DE CAMPOS

  InputDecoration _decoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.never,

      filled: true,
      fillColor: AppColors.white,

      prefixIcon: Icon(
        icon,
        color: AppColors.sage,
        size: 21,
      ),

      suffixIcon: suffix,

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

  Widget _campo({
    required String titulo,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        child,
      ],
    );
  }

  // NOMBRE

  Widget _buildNombre() {
    return _campo(
      titulo: 'Nombre completo',

      child: TextFormField(
        controller: _nombreController,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name],

        decoration: _decoration(
          label: 'Nombre completo',
          hint: 'Tu nombre',
          icon: Icons.person_outline,
        ),

        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Ingresa tu nombre';
          }

          return null;
        },
      ),
    );
  }

  // CORREO

  Widget _buildEmail() {
    return _campo(
      titulo: 'Correo electrónico',

      child: TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.email],
        autocorrect: false,

        decoration: _decoration(
          label: 'Correo electrónico',
          hint: 'nombre@correo.com',
          icon: Icons.email_outlined,
        ),

        validator: (value) {
          final correo = value?.trim() ?? '';

          if (correo.isEmpty) {
            return 'Ingresa tu correo electrónico';
          }

          final formato = RegExp(
            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
          );

          if (!formato.hasMatch(correo)) {
            return 'Ingresa un correo válido';
          }

          return null;
        },
      ),
    );
  }

  // CARRERA

  Widget _buildCarrera() {
    return _campo(
      titulo: 'Carrera',

      child: TextFormField(
        controller: _carreraController,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,

        decoration: _decoration(
          label: 'Carrera',
          hint: 'Tu carrera universitaria',
          icon: Icons.school_outlined,
        ),

        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Ingresa tu carrera';
          }

          return null;
        },
      ),
    );
  }

  // CONTRASEÑA

  Widget _buildPassword() {
    return _campo(
      titulo: 'Contraseña',

      child: TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.newPassword],
        autocorrect: false,
        enableSuggestions: false,

        decoration: _decoration(
          label: 'Contraseña',
          hint: 'Mínimo 6 caracteres',
          icon: Icons.lock_outline,

          suffix: IconButton(
            tooltip: _obscurePassword
                ? 'Mostrar contraseña'
                : 'Ocultar contraseña',

            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.textSecondary,
            ),

            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),

        validator: (value) {
          if (value == null || value.length < 6) {
            return 'Utiliza al menos 6 caracteres';
          }

          return null;
        },
      ),
    );
  }

  // CONFIRMAR CONTRASEÑA

  Widget _buildConfirmacion() {
    return _campo(
      titulo: 'Confirmar contraseña',

      child: TextFormField(
        controller: _confirmarController,
        obscureText: _obscureConfirmacion,
        textInputAction: TextInputAction.done,
        autocorrect: false,
        enableSuggestions: false,

        onFieldSubmitted: (_) => _submit(),

        decoration: _decoration(
          label: 'Confirmar contraseña',
          hint: 'Repite tu contraseña',
          icon: Icons.lock_outline,

          suffix: IconButton(
            tooltip: _obscureConfirmacion
                ? 'Mostrar confirmación'
                : 'Ocultar confirmación',

            icon: Icon(
              _obscureConfirmacion
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.textSecondary,
            ),

            onPressed: () {
              setState(() {
                _obscureConfirmacion =
                !_obscureConfirmacion;
              });
            },
          ),
        ),

        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Confirma tu contraseña';
          }

          if (value != _passwordController.text) {
            return 'Las contraseñas no coinciden';
          }

          return null;
        },
      ),
    );
  }

  // BOTÓN PRINCIPAL

  Widget _buildSubmitButton(bool isLoading) {
    return FilledButton(
      onPressed: isLoading ? null : _submit,

      style: FilledButton.styleFrom(
        minimumSize: const Size(double.infinity, 54),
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
          color: AppColors.white,
        ),
      )
          : const Text(
        'Crear mi cuenta',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildLoginLink(
      BuildContext context,
      bool isLoading,
      ) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,

      children: [
        const Text(
          '¿Ya tienes una cuenta?',
          style: TextStyle(
            color: AppColors.textSecondary,
          ),
        ),

        TextButton(
          onPressed: isLoading
              ? null
              : () => Navigator.of(context).pop(),

          child: const Text(
            'Inicia sesión',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        const Divider(),

        const SizedBox(height: 20),

        Text(
          'El orden es el comienzo de algo mejor.',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}