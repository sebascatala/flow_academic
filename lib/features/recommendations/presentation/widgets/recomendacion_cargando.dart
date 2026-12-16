import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class RecomendacionCargando extends StatelessWidget {
  const RecomendacionCargando({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Semantics(
      liveRegion: true,
      label: 'Cargando recomendaciones',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.softSage,
              borderRadius: BorderRadius.circular(
                AppSpacing.radiusMedium,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: AppColors.deepSage,
                      size: 28,
                    ),

                    const SizedBox(width: AppSpacing.md),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Encontrando recursos para ti.',
                            style: tema.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepSage,
                            ),
                          ),

                          const SizedBox(
                            height: AppSpacing.xs,
                          ),

                          Text(
                            'Buscando material relacionado '
                                'con tu tarea.',
                            style: tema.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                const LinearProgressIndicator(
                  minHeight: 5,
                  backgroundColor: AppColors.white,
                  valueColor:
                  AlwaysStoppedAnimation<Color>(
                    AppColors.sage,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 680) {
                return const Row(
                  children: [
                    Expanded(child: _SkeletonCard()),

                    SizedBox(width: AppSpacing.md),

                    Expanded(child: _SkeletonCard()),
                  ],
                );
              }

              return const Column(
                children: [
                  _SkeletonCard(),

                  SizedBox(height: AppSpacing.md),

                  _SkeletonCard(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  Widget _linea(double ancho, double alto) {
    return FractionallySizedBox(
      widthFactor: ancho,
      child: Container(
        height: alto,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(
                color: AppColors.softSage,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  _linea(0.35, 8),

                  const SizedBox(height: AppSpacing.md),

                  _linea(0.90, 14),

                  const SizedBox(height: AppSpacing.sm),

                  _linea(0.65, 14),

                  const SizedBox(height: AppSpacing.md),

                  _linea(0.45, 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}