import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';
import 'package:flow_academic/features/auth/domain/entities/usuario.dart';

class PerfilEncabezado extends StatelessWidget {
  const PerfilEncabezado({
    super.key,
    required this.usuario,
  });

  final Usuario usuario;

  String get _iniciales {
    final palabras = usuario.nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (palabras.isEmpty) return 'U';

    if (palabras.length == 1) {
      return palabras.first.substring(0, 1).toUpperCase();
    }

    return (
        palabras.first.substring(0, 1) +
            palabras.last.substring(0, 1)
    ).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),

        child: Row(
          children: [
            Semantics(
              label: 'Avatar de ${usuario.nombre}',

              child: Container(
                width: 80,
                height: 80,

                decoration: const BoxDecoration(
                  color: AppColors.softSage,
                  shape: BoxShape.circle,
                ),

                alignment: Alignment.center,

                child: Text(
                  _iniciales,

                  style: tema.headlineMedium?.copyWith(
                    color: AppColors.deepSage,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(width: AppSpacing.lg),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    usuario.nombre,

                    style: tema.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xs),

                  Text(
                    usuario.carrera.isEmpty
                        ? 'Estudiante'
                        : usuario.carrera,

                    style: tema.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  Text(
                    'Cuenta académica',

                    style: tema.labelMedium?.copyWith(
                      color: AppColors.deepSage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}