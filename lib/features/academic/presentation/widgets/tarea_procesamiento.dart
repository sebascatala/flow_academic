import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class TareaProcesamiento extends StatelessWidget {
  const TareaProcesamiento({
    super.key,
    required this.analizando,
  });

  final bool analizando;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.softSage,
          borderRadius: BorderRadius.circular(
            AppSpacing.radiusMedium,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    analizando
                        ? Icons.auto_awesome
                        : Icons.cloud_upload_outlined,
                    color: AppColors.deepSage,
                  ),
                ),

                const SizedBox(width: AppSpacing.md),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        analizando
                            ? 'Comprendiendo tu tarea.'
                            : 'Guardando tu tarea.',
                        style: tema.titleSmall?.copyWith(
                          color: AppColors.deepSage,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xs),

                      Text(
                        analizando
                            ? 'Analizando complejidad y esfuerzo.'
                            : 'Almacenando tu información.',
                        style: tema.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: const LinearProgressIndicator(
                minHeight: 5,
                backgroundColor: AppColors.white,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.sage,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            Text(
              analizando
                  ? 'Estamos preparando tu priorización inteligente.'
                  : 'Tu tarea estará disponible en unos instantes.',
              style: tema.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}