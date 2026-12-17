import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/planning/domain/entities/sesion_trabajo.dart';

class CalendarioBloqueSesion extends StatelessWidget {
  const CalendarioBloqueSesion({
    super.key,
    required this.tarea,
    required this.sesion,
    required this.color,
    required this.onTap,
  });

  final Tarea tarea;
  final SesionTrabajo sesion;
  final Color color;
  final VoidCallback onTap;

  String _hora(DateTime fecha) {
    final horas = fecha.hour.toString().padLeft(2, '0');
    final minutos = fecha.minute.toString().padLeft(2, '0');

    return '$horas:$minutos';
  }

  @override
  Widget build(BuildContext context) {
    final horario =
        '${_hora(sesion.inicio)} – ${_hora(sesion.fin)}';

    final colorTexto = color.computeLuminance() > 0.179
        ? Colors.black
        : Colors.white;

    return Tooltip(
      message: '${tarea.titulo}\n'
          '$horario\n'
          '${sesion.duracionMinutos} minutos',
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxHeight < 22) {
                return const SizedBox.expand();
              }

              final mostrarHorario =
                  constraints.maxHeight >= 48;

              return Padding(
                padding: const EdgeInsets.all(4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tarea.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorTexto,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (mostrarHorario) ...[
                      const SizedBox(height: 3),
                      Text(
                        horario,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorTexto,
                          fontSize: 10,
                        ),
                      ),
                    ],
                    if (constraints.maxHeight >= 72)
                      Text(
                        '${sesion.duracionMinutos} min',
                        style: TextStyle(
                          color: colorTexto,
                          fontSize: 10,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}