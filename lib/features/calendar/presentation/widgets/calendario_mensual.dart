import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/features/academic/domain/entities/tarea.dart';

import 'calendario_dia.dart';

class CalendarioMensual extends StatelessWidget {
  const CalendarioMensual({
    super.key,
    required this.mes,
    required this.fechaSeleccionada,
    required this.tareasPorFecha,
    required this.onSeleccionar,
  });

  final DateTime mes;
  final DateTime fechaSeleccionada;
  final Map<DateTime, List<Tarea>> tareasPorFecha;
  final ValueChanged<DateTime> onSeleccionar;

  static const _diasSemana = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

  DateTime _soloFecha(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day);
  }

  @override
  Widget build(BuildContext context) {
    final hoy = _soloFecha(DateTime.now());

    final primerDia = DateTime(mes.year, mes.month, 1);

    final desplazamiento = primerDia.weekday - 1;

    final diasDelMes = DateTime(mes.year, mes.month + 1, 0).day;

    final totalCeldas = ((desplazamiento + diasDelMes) / 7).ceil() * 7;

    return Column(
      children: [
        Row(
          children: _diasSemana.map((dia) {
            return Expanded(
              child: Center(
                child: Text(
                  dia,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCeldas,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 52,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemBuilder: (context, index) {
            final fecha = DateTime(
              mes.year,
              mes.month,
              index - desplazamiento + 1,
            );

            final tareas = tareasPorFecha[fecha] ?? [];

            final pendientes = tareas
                .where((t) => t.estado == EstadoTarea.pendiente)
                .length;

            final completadas = tareas
                .where((t) => t.estado == EstadoTarea.completada)
                .length;

            return CalendarioDia(
              fecha: fecha,
              seleccionado: fecha == _soloFecha(fechaSeleccionada),
              esHoy: fecha == hoy,
              perteneceAlMes: fecha.month == mes.month,
              cantidadPendientes: pendientes,
              cantidadCompletadas: completadas,
              tieneVencidas: pendientes > 0 && fecha.isBefore(hoy),
              onTap: () => onSeleccionar(fecha),
            );
          },
        ),
      ],
    );
  }
}
