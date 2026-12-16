import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import '../../domain/entities/franja_horaria.dart';
import 'franja_horaria_chip.dart';

class DisponibilidadDiaCard extends StatelessWidget {
  const DisponibilidadDiaCard({
    super.key,
    required this.nombre,
    required this.franjas,
    required this.onAgregar,
    required this.onEliminar,
    required this.habilitado,
  });

  final String nombre;
  final List<FranjaHoraria> franjas;

  final VoidCallback onAgregar;
  final ValueChanged<FranjaHoraria> onEliminar;

  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final minutos = franjas.fold<int>(
      0,
          (total, f) => total + f.duracionMinutos,
    );

    final horas = minutos ~/ 60;
    final resto = minutos % 60;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,

                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,

                    borderRadius:
                    BorderRadius.circular(12),
                  ),

                  child: Icon(
                    franjas.isEmpty
                        ? Icons.nights_stay_outlined
                        : Icons.calendar_today_outlined,

                    color: AppColors.sage,
                    size: 21,
                  ),
                ),

                const SizedBox(width: AppSpacing.md),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      Text(
                        nombre,

                        style: tema.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      Text(
                        franjas.isEmpty
                            ? 'Día libre'
                            : '$horas h'
                            '${resto > 0 ? ' $resto min' : ''}',

                        style: tema.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  tooltip: 'Añadir horario a $nombre',

                  onPressed:
                  habilitado ? onAgregar : null,

                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: AppColors.deepSage,
                  ),
                ),
              ],
            ),

            if (franjas.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),

              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,

                children: franjas.map((franja) {
                  return FranjaHorariaChip(
                    franja: franja,

                    onEliminar: habilitado
                        ? () => onEliminar(franja)
                        : null,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}