import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import '../../domain/entities/tarea.dart';

class MateriaTareaCard extends StatelessWidget {
  const MateriaTareaCard({
    super.key,
    required this.tarea,
    required this.onEditar,
    required this.onCompletar,
    required this.procesando,
  });

  final Tarea tarea;
  final VoidCallback onEditar;
  final VoidCallback onCompletar;
  final bool procesando;

  static const _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day} de '
        '${_meses[fecha.month - 1]} de ${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final completada =
        tarea.estado == EstadoTarea.completada;

    final ahora = DateTime.now();

    final hoy = DateTime(
      ahora.year,
      ahora.month,
      ahora.day,
    );

    final fecha = DateTime(
      tarea.fechaEntrega.year,
      tarea.fechaEntrega.month,
      tarea.fechaEntrega.day,
    );

    final vencida =
        !completada && fecha.isBefore(hoy);

    final venceHoy =
        !completada && fecha == hoy;

    final String estado;
    final Color colorEstado;

    if (completada) {
      estado = 'Completada';
      colorEstado = AppColors.success;
    } else if (vencida) {
      estado = 'Vencida';
      colorEstado = AppColors.error;
    } else if (venceHoy) {
      estado = 'Vence hoy';
      colorEstado = AppColors.warning;
    } else {
      estado = 'Pendiente';
      colorEstado = AppColors.deepSage;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (procesando)
              const SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                ),
              )
            else
              IconButton(
                tooltip: completada
                    ? 'Tarea completada'
                    : 'Completar tarea',
                onPressed: completada
                    ? null
                    : onCompletar,
                icon: Icon(
                  completada
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: completada
                      ? AppColors.success
                      : AppColors.sage,
                ),
              ),

            const SizedBox(width: AppSpacing.sm),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    tarea.titulo,
                    style: tema.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: completada
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xs),

                  Text(
                    'Entrega: '
                        '${_formatearFecha(tarea.fechaEntrega)}',
                    style: tema.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  Text(
                    estado,
                    style: tema.labelSmall?.copyWith(
                      color: colorEstado,
                    ),
                  ),
                ],
              ),
            ),

            IconButton(
              tooltip: 'Editar tarea',
              onPressed: procesando ? null : onEditar,
              icon: const Icon(
                Icons.edit_outlined,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}