import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/features/planning/presentation/providers/planificacion_provider.dart';

class CalendarioResumen extends StatelessWidget {
  const CalendarioResumen({
    super.key,
    required this.inicioSemana,
    required this.planificacion,
  });

  final DateTime inicioSemana;
  final PlanificacionProvider planificacion;

  String _formatear(int minutos) {
    final horas = minutos ~/ 60;
    final resto = minutos % 60;

    if (horas == 0) return '$resto min';

    if (resto == 0) return '$horas h';

    return '$horas h $resto min';
  }

  int _disponibilidadRestante() {
    final ahora =
        planificacion.ultimaActualizacion ??
            DateTime.now();

    final minutoActual = DateTime(
      ahora.year,
      ahora.month,
      ahora.day,
      ahora.hour,
      ahora.minute,
    );

    final desde = minutoActual.isBefore(ahora)
        ? minutoActual.add(const Duration(minutes: 1))
        : minutoActual;

    int total = 0;

    for (int i = 0; i < 7; i++) {
      final fecha = DateTime(
        inicioSemana.year,
        inicioSemana.month,
        inicioSemana.day + i,
      );

      final franjas = planificacion
          .disponibilidad
          .franjasDe(fecha.weekday);

      for (final franja in franjas) {
        final inicio = DateTime(
          fecha.year,
          fecha.month,
          fecha.day,
          0,
          franja.inicioMinutos,
        );

        final fin = DateTime(
          fecha.year,
          fecha.month,
          fecha.day,
          0,
          franja.finMinutos,
        );

        final inicioRestante =
        inicio.isBefore(desde) ? desde : inicio;

        if (fin.isAfter(inicioRestante)) {
          total += fin
              .difference(inicioRestante)
              .inMinutes;
        }
      }
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    final disponibles = _disponibilidadRestante();

    final planificados =
    planificacion.minutosPlanificadosDeSemana(
      inicioSemana,
    );

    final libres = math.max(
      0,
      disponibles - planificados,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final tarjetas = [
          _tarjeta(
            context,
            titulo: 'Disponible restante',
            valor: _formatear(disponibles),
            icono: Icons.schedule_outlined,
          ),
          _tarjeta(
            context,
            titulo: 'Planificado',
            valor: _formatear(planificados),
            icono: Icons.event_note_outlined,
          ),
          _tarjeta(
            context,
            titulo: 'Tiempo libre',
            valor: _formatear(libres),
            icono: Icons.hourglass_empty,
          ),
        ];

        if (constraints.maxWidth < 540) {
          return Column(
            children: [
              for (final tarjeta in tarjetas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: tarjeta,
                ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: tarjetas[0]),
            const SizedBox(width: 12),
            Expanded(child: tarjetas[1]),
            const SizedBox(width: 12),
            Expanded(child: tarjetas[2]),
          ],
        );
      },
    );
  }

  Widget _tarjeta(
      BuildContext context, {
        required String titulo,
        required String valor,
        required IconData icono,
      }) {
    final tema = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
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
            size: 20,
          ),
          const SizedBox(height: 12),
          Text(
            titulo,
            style: tema.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            style: tema.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}