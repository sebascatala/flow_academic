import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/planning/domain/entities/sesion_trabajo.dart';
import 'package:flow_academic/features/planning/presentation/providers/planificacion_provider.dart';
import 'package:flow_academic/features/planning/presentation/utils/colores_planificacion.dart';

import 'calendario_bloque_sesion.dart';

class CalendarioSemanal extends StatelessWidget {
  const CalendarioSemanal({
    super.key,
    required this.inicioSemana,
    required this.planificacion,
    required this.onSesionSeleccionada,
  });

  final DateTime inicioSemana;
  final PlanificacionProvider planificacion;

  final void Function(
      Tarea tarea,
      SesionTrabajo sesion,
      ) onSesionSeleccionada;

  static const double _alturaHora = 60;
  static const double _anchoHorario = 52;
  static const double _anchoMinimoDia = 100;

  static const _dias = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  DateTime _fechaDia(int indice) {
    return DateTime(
      inicioSemana.year,
      inicioSemana.month,
      inicioSemana.day + indice,
    );
  }

  int _minutos(DateTime fecha) {
    return fecha.hour * 60 + fecha.minute;
  }

  bool _mismoDia(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  String _formatearHora(int hora) {
    return '${hora.toString().padLeft(2, '0')}:00';
  }

  @override
  Widget build(BuildContext context) {
    int minutoInicial = 1440;
    int minutoFinal = 0;

    // Determinar el rango horario visible.
    for (int i = 0; i < 7; i++) {
      final fecha = _fechaDia(i);

      final franjas = planificacion
          .disponibilidad
          .franjasDe(fecha.weekday);

      for (final franja in franjas) {
        minutoInicial = math.min(
          minutoInicial,
          franja.inicioMinutos,
        );

        minutoFinal = math.max(
          minutoFinal,
          franja.finMinutos,
        );
      }
    }

    // Horario de referencia cuando no hay disponibilidad.
    if (minutoFinal <= minutoInicial) {
      minutoInicial = 8 * 60;
      minutoFinal = 20 * 60;
    }

    final horaInicial = minutoInicial ~/ 60;

    final horaFinal = (minutoFinal / 60).ceil();

    final cantidadHoras = horaFinal - horaInicial;

    final altura = cantidadHoras * _alturaHora;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = math.max(
            constraints.maxWidth,
            _anchoHorario + _anchoMinimoDia * 7,
          );

          final anchoDia =
              (ancho - _anchoHorario) / 7;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: ancho,
              child: Column(
                children: [
                  _encabezado(context, anchoDia),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      _columnaHoras(
                        horaInicial,
                        cantidadHoras,
                        altura,
                      ),
                      for (int i = 0; i < 7; i++)
                        _columnaDia(
                          fecha: _fechaDia(i),
                          ancho: anchoDia,
                          altura: altura,
                          horaInicial: horaInicial,
                          cantidadHoras: cantidadHoras,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _encabezado(
      BuildContext context,
      double anchoDia,
      ) {
    final hoy = DateTime.now();

    return Row(
      children: [
        const SizedBox(width: _anchoHorario),
        for (int i = 0; i < 7; i++)
          SizedBox(
            width: anchoDia,
            child: Column(
              children: [
                Text(
                  _dias[i],
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _mismoDia(_fechaDia(i), hoy)
                        ? AppColors.sage
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${_fechaDia(i).day}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _mismoDia(_fechaDia(i), hoy)
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _columnaHoras(
      int horaInicial,
      int cantidadHoras,
      double altura,
      ) {
    return SizedBox(
      width: _anchoHorario,
      height: altura,
      child: Stack(
        children: [
          for (int i = 0; i < cantidadHoras; i++)
            Positioned(
              top: i * _alturaHora,
              left: 0,
              child: Text(
                _formatearHora(horaInicial + i),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _columnaDia({
    required DateTime fecha,
    required double ancho,
    required double altura,
    required int horaInicial,
    required int cantidadHoras,
  }) {
    final franjas = planificacion
        .disponibilidad
        .franjasDe(fecha.weekday);

    final sesiones =
    planificacion.sesionesDelDia(fecha);

    final minutoBase = horaInicial * 60;

    return SizedBox(
      width: ancho,
      height: altura,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Fondo general.
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surfaceSecondary,
                border: Border(
                  left: BorderSide(
                    color: AppColors.border,
                  ),
                ),
              ),
            ),
          ),

          // Franjas disponibles.
          for (final franja in franjas)
            Positioned(
              top: (franja.inicioMinutos - minutoBase)
                  * _alturaHora / 60,
              height: franja.duracionMinutos
                  * _alturaHora / 60,
              left: 1,
              right: 1,
              child: Container(
                color: AppColors.softSage,
              ),
            ),

          // Líneas de separación horaria.
          for (int i = 0; i <= cantidadHoras; i++)
            Positioned(
              top: i * _alturaHora,
              left: 0,
              right: 0,
              child: const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.border,
              ),
            ),

          // Sesiones reales del motor.
          for (final sesion in sesiones)
            _bloqueSesion(
              sesion,
              minutoBase,
            ),
        ],
      ),
    );
  }

  Widget _bloqueSesion(
      SesionTrabajo sesion,
      int minutoBase,
      ) {
    final tarea =
    planificacion.tareaPorId(sesion.tareaId);

    if (tarea == null) {
      return const SizedBox.shrink();
    }

    final color = ColoresPlanificacion.obtener(
      tareaId: tarea.id,
      colorId: tarea.colorId,
    );

    final posicion =
        (_minutos(sesion.inicio) - minutoBase)
            * _alturaHora / 60;

    final altura =
        sesion.duracionMinutos * _alturaHora / 60;

    return Positioned(
      top: posicion,
      height: altura,
      left: 3,
      right: 3,
      child: CalendarioBloqueSesion(
        tarea: tarea,
        sesion: sesion,
        color: color,
        onTap: () => onSesionSeleccionada(
          tarea,
          sesion,
        ),
      ),
    );
  }
}