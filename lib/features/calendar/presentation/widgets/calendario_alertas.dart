import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/planning/domain/entities/resultado_planificacion.dart';
import 'package:flow_academic/features/planning/presentation/providers/planificacion_provider.dart';

class CalendarioAlertas extends StatelessWidget {
  const CalendarioAlertas({
    super.key,
    required this.planificacion,
    required this.onEditar,
  });

  final PlanificacionProvider planificacion;
  final ValueChanged<Tarea> onEditar;

  String _mensaje(TareaSinPlanificar alerta) {
    switch (alerta.motivo) {
      case MotivoSinPlanificar.sinDuracion:
        return 'Añade una duración estimada.';

      case MotivoSinPlanificar.vencida:
        return 'La fecha de entrega ya pasó.';

      case MotivoSinPlanificar.sinDisponibilidad:
        return 'Configura tu disponibilidad semanal.';

      case MotivoSinPlanificar.tiempoInsuficiente:
        return 'No hay suficiente tiempo antes de la entrega.';

      case MotivoSinPlanificar.fueraDelHorizonte:
        return 'La tarea excede el horizonte de planificación.';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (planificacion.alertas.isEmpty) {
      return const SizedBox.shrink();
    }

    final tema = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.warning,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tareas que requieren atención',
                  style: tema.titleMedium,
                ),
              ),
              Text(
                '${planificacion.alertas.length}',
                style: tema.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Revisa estas tareas para mejorar '
                'tu planificación general.',
            style: tema.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          for (final alerta in planificacion.alertas)
            _alerta(context, alerta),
        ],
      ),
    );
  }

  Widget _alerta(
      BuildContext context,
      TareaSinPlanificar alerta,
      ) {
    final tarea =
    planificacion.tareaPorId(alerta.tareaId);

    final pendientes = alerta.minutosPendientes;

    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            tarea?.titulo ?? 'Tarea pendiente',
          ),
          subtitle: Text(
            '${_mensaje(alerta)}'
                '${pendientes != null
                ? '\n$pendientes minutos sin planificar.'
                : ''}',
          ),
          trailing: tarea != null
              ? IconButton(
            tooltip: 'Editar tarea',
            onPressed: () => onEditar(tarea),
            icon: const Icon(
              Icons.edit_outlined,
            ),
          )
              : null,
        ),
        const Divider(),
      ],
    );
  }
}