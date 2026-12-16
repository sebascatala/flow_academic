import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class MateriaProgreso extends StatelessWidget {
  const MateriaProgreso({
    super.key,
    required this.promedio,
    required this.pendientes,
    required this.completadas,
  });

  final double promedio;
  final int pendientes;
  final int completadas;

  @override
  Widget build(BuildContext context) {
    final total = pendientes + completadas;

    final progreso = total == 0
        ? 0.0
        : completadas / total;

    final rendimiento =
    promedio.clamp(0.0, 100.0).toDouble();

    final indicadores = [
      _IndicadorProgreso(
        icono: Icons.bar_chart_rounded,
        titulo: 'Rendimiento académico',
        valor: '${rendimiento.round()}/100',
        progreso: rendimiento / 100,
        descripcion: 'Promedio registrado',
      ),
      _IndicadorProgreso(
        icono: Icons.task_alt,
        titulo: 'Progreso de tareas',
        valor: '${(progreso * 100).round()}%',
        progreso: progreso,
        descripcion: total == 0
            ? 'Aún no tienes tareas'
            : '$completadas de $total tareas completadas',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 520) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: indicadores[0]),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: indicadores[1]),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            indicadores[0],
            const SizedBox(height: AppSpacing.md),
            indicadores[1],
          ],
        );
      },
    );
  }
}

class _IndicadorProgreso extends StatelessWidget {
  const _IndicadorProgreso({
    required this.icono,
    required this.titulo,
    required this.valor,
    required this.progreso,
    required this.descripcion,
  });

  final IconData icono;
  final String titulo;
  final String valor;
  final double progreso;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icono,
              color: AppColors.sage,
              size: 26,
            ),

            const SizedBox(height: AppSpacing.md),

            Text(
              titulo,
              style: tema.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              valor,
              style: tema.headlineMedium?.copyWith(
                color: AppColors.deepSage,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progreso,
                minHeight: 6,
                backgroundColor: AppColors.softSage,
                valueColor:
                const AlwaysStoppedAnimation<Color>(
                  AppColors.sage,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              descripcion,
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