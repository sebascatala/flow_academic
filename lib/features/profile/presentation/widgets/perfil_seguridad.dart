import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import 'package:flow_academic/features/auth/presentation/providers/auth_provider.dart';

class PerfilSeguridad extends StatefulWidget {
  const PerfilSeguridad({super.key});

  @override
  State<PerfilSeguridad> createState() =>
      _PerfilSeguridadState();
}

class _PerfilSeguridadState
    extends State<PerfilSeguridad> {
  void _notificar(String mensaje) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
      ),
    );
  }

  Future<void> _restablecerPassword() async {
    final auth = context.read<AuthProvider>();
    final email = auth.usuario?.email ?? '';

    final confirmado = await showDialog<bool>(
      context: context,

      builder: (context) => AlertDialog(
        title: const Text(
          'Restablecer contraseña',
        ),

        content: Text(
          'Enviaremos un enlace a $email '
              'para que puedas establecer una nueva contraseña.',
        ),

        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, false),

            child: const Text('Cancelar'),
          ),

          FilledButton(
            onPressed: () =>
                Navigator.pop(context, true),

            child: const Text('Enviar enlace'),
          ),
        ],
      ),
    );

    if (confirmado != true || !mounted) return;

    final resultado =
    await auth.restablecerPassword();

    if (!mounted) return;

    _notificar(
      resultado
          ? 'Revisa tu correo electrónico.'
          : auth.errorCuenta ??
          'No pudimos enviar el enlace.',
    );
  }

  Future<void> _consultarVerificacion() async {
    final auth = context.read<AuthProvider>();

    final resultado =
    await auth.consultarEmailVerificado();

    if (!mounted) return;

    if (!resultado) {
      _notificar(
        auth.errorCuenta ??
            'No pudimos consultar la verificación.',
      );
      return;
    }

    _notificar(
      auth.emailVerificado == true
          ? 'Tu correo está verificado.'
          : 'Tu correo todavía no está verificado.',
    );
  }

  Future<void> _enviarVerificacion() async {
    final auth = context.read<AuthProvider>();

    final resultado =
    await auth.enviarVerificacionEmail();

    if (!mounted) return;

    if (!resultado) {
      _notificar(
        auth.errorCuenta ??
            'No pudimos enviar la verificación.',
      );
      return;
    }

    final consultado =
    await auth.consultarEmailVerificado();

    if (!mounted) return;

    _notificar(
      consultado && auth.emailVerificado == true
          ? 'Tu correo ya está verificado.'
          : 'Revisa tu correo para completar la verificación.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tema = Theme.of(context).textTheme;

    final verificado = auth.emailVerificado;
    final ocupado = auth.gestionandoCuenta;

    final String estado;

    if (verificado == null) {
      estado = 'Consultar estado de verificación';
    } else if (verificado) {
      estado = 'Correo verificado';
    } else {
      estado = 'Pendiente de verificación';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Text(
          'Seguridad de tu cuenta.',

          style: tema.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(
          height: AppSpacing.md,
        ),

        Card(
          child: Column(
            children: [
              ListTile(
                enabled: !ocupado,

                contentPadding:
                const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),

                leading: const Icon(
                  Icons.lock_outline,
                  color: AppColors.deepSage,
                ),

                title: const Text(
                  'Restablecer contraseña',
                ),

                subtitle: const Text(
                  'Recibe un enlace en tu correo.',
                ),

                trailing: const Icon(
                  Icons.chevron_right_rounded,
                ),

                onTap: ocupado
                    ? null
                    : _restablecerPassword,
              ),

              const Divider(),

              ListTile(
                enabled: !ocupado,

                contentPadding:
                const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),

                leading: Icon(
                  verificado == true
                      ? Icons.verified_user_outlined
                      : Icons.shield_outlined,

                  color: verificado == true
                      ? AppColors.success
                      : AppColors.sage,
                ),

                title: const Text(
                  'Correo electrónico',
                ),

                subtitle: Text(
                  estado,

                  style: TextStyle(
                    color: verificado == true
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                ),

                trailing: const Icon(
                  Icons.refresh_rounded,
                ),

                onTap: ocupado
                    ? null
                    : _consultarVerificacion,
              ),

              if (verificado == false)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),

                  child: SizedBox(
                    width: double.infinity,

                    child: OutlinedButton.icon(
                      onPressed: ocupado
                          ? null
                          : _enviarVerificacion,

                      icon: const Icon(
                        Icons.email_outlined,
                      ),

                      label: const Text(
                        'Enviar verificación',
                      ),
                    ),
                  ),
                ),

              if (ocupado)
                const LinearProgressIndicator(
                  color: AppColors.sage,
                  minHeight: 2,
                ),
            ],
          ),
        ),
      ],
    );
  }
}