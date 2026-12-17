import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/features/academic/domain/entities/tarea.dart';

class CalendarioTareaCard extends StatelessWidget {
  const CalendarioTareaCard({
    super.key,
    required this.tarea,
    required this.nombreMateria,
    required this.onEditar,
    required this.onCompletar,
    this.procesando = false,
  });

  final Tarea tarea;
  final String nombreMateria;
  final VoidCallback onEditar;
  final VoidCallback onCompletar;
  final bool procesando;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final completada = tarea.estado == EstadoTarea.completada;

    final ahora = DateTime.now();

    final hoy = DateTime(ahora.year, ahora.month, ahora.day);

    final entrega = DateTime(
      tarea.fechaEntrega.year,
      tarea.fechaEntrega.month,
      tarea.fechaEntrega.day,
    );

    final vencida = !completada && entrega.isBefore(hoy);

    final color = completada
        ? AppColors.sage.withValues(alpha: 0.45)
        : vencida
        ? AppColors.error
        : AppColors.sage;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 58,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombreMateria,
                  style: tema.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tarea.titulo,
                  style: tema.titleMedium?.copyWith(
                    decoration: completada ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  completada
                      ? 'Completada'
                      : vencida
                      ? 'Vencida'
                      : 'Pendiente',
                  style: tema.labelSmall?.copyWith(
                    color: vencida ? AppColors.error : AppColors.deepSage,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Editar tarea',
            onPressed: procesando ? null : onEditar,
            icon: const Icon(Icons.edit_outlined),
          ),
          if (!completada)
            IconButton(
              tooltip: 'Completar tarea',
              onPressed: procesando ? null : onCompletar,
              icon: const Icon(
                Icons.check_circle_outline,
                color: AppColors.deepSage,
              ),
            ),
        ],
      ),
    );
  }
}
