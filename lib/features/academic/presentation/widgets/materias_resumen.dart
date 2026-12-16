import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class MateriasResumen extends StatelessWidget {
  const MateriasResumen({
    super.key,
    required this.totalMaterias,
    required this.promedioGeneral,
    required this.tareasPendientes,
  });

  final int totalMaterias;
  final double promedioGeneral;
  final int tareasPendientes;

  @override
  Widget build(BuildContext context) {
    final indicadores = [
      _IndicadorResumen(
        icono: Icons.menu_book_outlined,
        valor: '$totalMaterias',
        titulo: 'Materias registradas',
      ),
      _IndicadorResumen(
        icono: Icons.bar_chart_rounded,
        valor: '${promedioGeneral.round()}/100',
        titulo: 'Promedio general',
      ),
      _IndicadorResumen(
        icono: Icons.assignment_outlined,
        valor: '$tareasPendientes',
        titulo: 'Tareas pendientes',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final amplio = constraints.maxWidth >= 600;

        if (amplio) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: indicadores[0]),

              const SizedBox(width: AppSpacing.md),

              Expanded(child: indicadores[1]),

              const SizedBox(width: AppSpacing.md),

              Expanded(child: indicadores[2]),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            indicadores[0],

            const SizedBox(height: AppSpacing.sm),

            indicadores[1],

            const SizedBox(height: AppSpacing.sm),

            indicadores[2],
          ],
        );
      },
    );
  }
}

class _IndicadorResumen extends StatelessWidget {
  const _IndicadorResumen({
    required this.icono,
    required this.valor,
    required this.titulo,
  });

  final IconData icono;
  final String valor;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(
          AppSpacing.radiusLarge,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            color: AppColors.sage,
            size: 24,
          ),

          const SizedBox(height: AppSpacing.md),

          Text(
            valor,
            style: tema.headlineMedium?.copyWith(
              color: AppColors.deepSage,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppSpacing.xs),

          Text(
            titulo,
            style: tema.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}