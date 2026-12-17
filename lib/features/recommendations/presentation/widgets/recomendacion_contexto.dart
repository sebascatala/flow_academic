import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class RecomendacionContexto extends StatelessWidget {
  const RecomendacionContexto({
    super.key,
    required this.titulo,
    required this.materia,
  });

  final String titulo;
  final String materia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.softSage,
        borderRadius: BorderRadius.circular(
          AppSpacing.radiusLarge,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'APRENDIZAJE CONTEXTUAL',
            style: tema.labelMedium?.copyWith(
              color: AppColors.deepSage,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          Text(
            titulo,
            style: tema.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          if (materia.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),

            Row(
              children: [
                const Icon(
                  Icons.school_outlined,
                  size: 20,
                  color: AppColors.deepSage,
                ),

                const SizedBox(width: AppSpacing.sm),

                Expanded(
                  child: Text(
                    materia,
                    style: tema.bodyMedium?.copyWith(
                      color: AppColors.deepSage,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: AppSpacing.lg),

          const Divider(),

          const SizedBox(height: AppSpacing.lg),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.auto_awesome,
                color: AppColors.deepSage,
                size: 24,
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Seleccionados para esta tarea',
                      style: tema.titleSmall?.copyWith(
                        color: AppColors.deepSage,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xs),

                    Text(
                      'Recursos relacionados con el contexto '
                          'de tu actividad académica.',
                      style: tema.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}