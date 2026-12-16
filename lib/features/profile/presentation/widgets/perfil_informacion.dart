import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';
import 'package:flow_academic/features/auth/domain/entities/usuario.dart';

class PerfilInformacion extends StatelessWidget {
  const PerfilInformacion({
    super.key,
    required this.usuario,
    required this.onEditar,
  });

  final Usuario usuario;
  final VoidCallback onEditar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tu información.',

                style: tema.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            TextButton.icon(
              onPressed: onEditar,

              icon: const Icon(
                Icons.edit_outlined,
                size: 18,
              ),

              label: const Text('Editar'),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.md),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),

            child: Column(
              children: [
                _DatoPerfil(
                  icono: Icons.person_outline,
                  titulo: 'Nombre completo',
                  valor: usuario.nombre,
                ),

                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.md),

                _DatoPerfil(
                  icono: Icons.email_outlined,
                  titulo: 'Correo electrónico',
                  valor: usuario.email,
                ),

                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.md),

                _DatoPerfil(
                  icono: Icons.school_outlined,
                  titulo: 'Carrera',
                  valor: usuario.carrera,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DatoPerfil extends StatelessWidget {
  const _DatoPerfil({
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,

          decoration: BoxDecoration(
            color: AppColors.surfaceSecondary,

            borderRadius: BorderRadius.circular(
              AppSpacing.radiusMedium,
            ),
          ),

          child: Icon(
            icono,
            color: AppColors.sage,
            size: 22,
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                titulo,

                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              Text(
                valor.trim().isEmpty
                    ? 'No registrado'
                    : valor,

                style: tema.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}