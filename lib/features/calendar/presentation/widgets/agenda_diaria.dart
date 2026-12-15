import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/features/academic/domain/entities/tarea.dart';

import 'calendario_tarea_card.dart';

class AgendaDiaria extends StatelessWidget {
  const AgendaDiaria({
    super.key,
    required this.fecha,
    required this.tareas,
    required this.nombresMaterias,
    required this.onEditar,
    required this.onCompletar,
    required this.estaProcesando,
  });

  final DateTime fecha;
  final List<Tarea> tareas;
  final Map<String, String> nombresMaterias;

  final ValueChanged<Tarea> onEditar;
  final ValueChanged<Tarea> onCompletar;
  final bool Function(String) estaProcesando;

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

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final ordenadas = [...tareas];

    ordenadas.sort((a, b) {
      final estado = a.estado.index.compareTo(b.estado.index);

      if (estado != 0) return estado;

      final hora = a.fechaEntrega.compareTo(b.fechaEntrega);

      if (hora != 0) return hora;

      return a.titulo.compareTo(b.titulo);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${fecha.day} de ${_meses[fecha.month - 1]}',
          style: tema.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tareas.length == 1
              ? '1 entrega programada'
              : '${tareas.length} entregas programadas',
          style: tema.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),
        if (tareas.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 36,
                  color: AppColors.sage,
                ),
                const SizedBox(height: 16),
                Text(
                  'No tienes entregas programadas.',
                  textAlign: TextAlign.center,
                  style: tema.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Un espacio para organizarte.',
                  textAlign: TextAlign.center,
                  style: tema.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ...ordenadas.map(
            (tarea) => CalendarioTareaCard(
              key: ValueKey(tarea.id),
              tarea: tarea,
              nombreMateria: nombresMaterias[tarea.materiaId] ?? 'Sin materia',
              onEditar: () => onEditar(tarea),
              onCompletar: () => onCompletar(tarea),
              procesando: estaProcesando(tarea.id),
            ),
          ),
      ],
    );
  }
}
