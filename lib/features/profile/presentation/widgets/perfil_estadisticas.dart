import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class PerfilEstadisticas extends StatelessWidget {
  const PerfilEstadisticas({
    super.key,
    required this.materias,
    required this.pendientes,
    required this.completadas,
  });

  final int materias;
  final int pendientes;
  final int completadas;

  int get _totalTareas => pendientes + completadas;

  double get _progreso {
    if (_totalTareas == 0) return 0;

    return completadas / _totalTareas;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Text(
          'Tu actividad académica.',

          style: tema.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        LayoutBuilder(
          builder: (context, constraints) {
            final indicadores = [
              _IndicadorPerfil(
                icono: Icons.menu_book_outlined,
                titulo: 'Materias',
                valor: materias.toString(),
              ),

              _IndicadorPerfil(
                icono: Icons.check_circle_outline,
                titulo: 'Completadas',
                valor: completadas.toString(),
              ),

              _IndicadorPerfil(
                icono: Icons.schedule_outlined,
                titulo: 'Pendientes',
                valor: pendientes.toString(),
              ),
            ];

            if (constraints.maxWidth >= 480) {
              return Row(
                children: [
                  for (var i = 0; i < indicadores.length; i++) ...[
                    if (i > 0)
                      const SizedBox(width: AppSpacing.md),

                    Expanded(child: indicadores[i]),
                  ],
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                for (var i = 0; i < indicadores.length; i++) ...[
                  if (i > 0)
                    const SizedBox(height: AppSpacing.sm),

                  indicadores[i],
                ],
              ],
            );
          },
        ),

        const SizedBox(height: AppSpacing.md),

        _buildProgreso(context),
      ],
    );
  }

  Widget _buildProgreso(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final porcentaje = (_progreso * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Progreso académico',

                    style: tema.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                Text(
                  '$porcentaje%',

                  style: tema.titleLarge?.copyWith(
                    color: AppColors.deepSage,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: LinearProgressIndicator(
                value: _progreso,
                minHeight: 8,
                backgroundColor: AppColors.softSage,
                color: AppColors.sage,
                semanticsLabel: 'Progreso de tareas',
                semanticsValue: '$porcentaje%',
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              _totalTareas == 0
                  ? 'Tu progreso comienza con la primera tarea.'
                  : '$completadas de $_totalTareas tareas completadas',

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

class _IndicadorPerfil extends StatelessWidget {
  const _IndicadorPerfil({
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),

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

              style: tema.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}