import 'dart:math' as math;

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';

import '../entities/disponibilidad_semanal.dart';
import '../entities/sesion_trabajo.dart';
import '../entities/resultado_planificacion.dart';

class _BloqueDisponible {
  DateTime inicio;
  final DateTime fin;

  _BloqueDisponible({
    required this.inicio,
    required this.fin,
  });
}

class MotorPlanificacion {
  final int maximoMinutosSesion;
  final int horizonteDias;

  const MotorPlanificacion({
    this.maximoMinutosSesion = 90,
    this.horizonteDias = 365,
  })  : assert(maximoMinutosSesion > 0),
        assert(horizonteDias > 0);

  ResultadoPlanificacion planificar({
    required List<Tarea> tareas,
    required DisponibilidadSemanal disponibilidad,
    required Map<String, double> prioridades,
    required DateTime desde,
  }) {
    final sesiones = <SesionTrabajo>[];
    final alertas = <TareaSinPlanificar>[];

    final pendientes = tareas
        .where((t) => t.estado == EstadoTarea.pendiente)
        .toList();

    // Primero la fecha de entrega.
    // Después, la puntuación de prioridad.
    pendientes.sort((a, b) {
      final fecha = _soloFecha(a.fechaEntrega)
          .compareTo(_soloFecha(b.fechaEntrega));

      if (fecha != 0) return fecha;

      final prioridadA = prioridades[a.id] ?? 0;
      final prioridadB = prioridades[b.id] ?? 0;

      final orden = prioridadB.compareTo(prioridadA);

      if (orden != 0) return orden;

      return a.id.compareTo(b.id);
    });

    final inicio = _redondearMinuto(desde);

    final limite = DateTime(
      inicio.year,
      inicio.month,
      inicio.day + horizonteDias,
    );

    final bloques = _generarBloques(
      disponibilidad: disponibilidad,
      desde: inicio,
      hasta: limite,
    );

    for (final tarea in pendientes) {
      final restante = tarea.duracionRestanteMinutos;

      if (!tarea.tieneDuracionEstimada ||
          restante == null) {
        alertas.add(
          TareaSinPlanificar(
            tareaId: tarea.id,
            minutosPendientes: null,
            motivo: MotivoSinPlanificar.sinDuracion,
          ),
        );

        continue;
      }

      if (restante <= 0) continue;

      // La fecha de entrega representa un día completo.
      final entrega = DateTime(
        tarea.fechaEntrega.year,
        tarea.fechaEntrega.month,
        tarea.fechaEntrega.day + 1,
      );

      if (!entrega.isAfter(inicio)) {
        alertas.add(
          TareaSinPlanificar(
            tareaId: tarea.id,
            minutosPendientes: restante,
            motivo: MotivoSinPlanificar.vencida,
          ),
        );

        continue;
      }

      if (disponibilidad.estaVacia) {
        alertas.add(
          TareaSinPlanificar(
            tareaId: tarea.id,
            minutosPendientes: restante,
            motivo: MotivoSinPlanificar.sinDisponibilidad,
          ),
        );

        continue;
      }

      int minutosPendientes = restante;

      for (final bloque in bloques) {
        if (minutosPendientes <= 0) break;

        if (!bloque.inicio.isBefore(entrega)) break;

        final finDisponible =
        bloque.fin.isBefore(entrega)
            ? bloque.fin
            : entrega;

        while (
        minutosPendientes > 0 &&
            bloque.inicio.isBefore(finDisponible)
        ) {
          final minutosDisponibles = finDisponible
              .difference(bloque.inicio)
              .inMinutes;

          if (minutosDisponibles <= 0) break;

          int minutosSesion;

          if (!tarea.permiteFragmentacion) {
            // Necesita una franja continua.
            if (minutosDisponibles <
                minutosPendientes) {
              break;
            }

            minutosSesion = minutosPendientes;
          } else {
            minutosSesion = math.min(
              minutosPendientes,
              math.min(
                minutosDisponibles,
                maximoMinutosSesion,
              ),
            );
          }

          final inicioSesion = bloque.inicio;

          final finSesion = inicioSesion.add(
            Duration(minutes: minutosSesion),
          );

          sesiones.add(
            SesionTrabajo(
              tareaId: tarea.id,
              inicio: inicioSesion,
              fin: finSesion,
            ),
          );

          // Consumimos el tiempo utilizado.
          bloque.inicio = finSesion;

          minutosPendientes -= minutosSesion;
        }
      }

      if (minutosPendientes > 0) {
        alertas.add(
          TareaSinPlanificar(
            tareaId: tarea.id,
            minutosPendientes: minutosPendientes,
            motivo: entrega.isAfter(limite)
                ? MotivoSinPlanificar.fueraDelHorizonte
                : MotivoSinPlanificar.tiempoInsuficiente,
          ),
        );
      }
    }

    sesiones.sort(
          (a, b) => a.inicio.compareTo(b.inicio),
    );

    return ResultadoPlanificacion(
      sesiones: sesiones,
      alertas: alertas,
    );
  }

  List<_BloqueDisponible> _generarBloques({
    required DisponibilidadSemanal disponibilidad,
    required DateTime desde,
    required DateTime hasta,
  }) {
    final bloques = <_BloqueDisponible>[];

    var dia = _soloFecha(desde);

    while (dia.isBefore(hasta)) {
      final franjas =
      disponibilidad.franjasDe(dia.weekday);

      for (final franja in franjas) {
        var inicio = DateTime(
          dia.year,
          dia.month,
          dia.day,
          0,
          franja.inicioMinutos,
        );

        var fin = DateTime(
          dia.year,
          dia.month,
          dia.day,
          0,
          franja.finMinutos,
        );

        if (inicio.isBefore(desde)) {
          inicio = desde;
        }

        if (fin.isAfter(hasta)) {
          fin = hasta;
        }

        if (fin.isAfter(inicio)) {
          bloques.add(
            _BloqueDisponible(
              inicio: inicio,
              fin: fin,
            ),
          );
        }
      }

      dia = DateTime(
        dia.year,
        dia.month,
        dia.day + 1,
      );
    }

    return bloques;
  }

  DateTime _soloFecha(DateTime fecha) {
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
    );
  }

  DateTime _redondearMinuto(DateTime fecha) {
    final minuto = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      fecha.hour,
      fecha.minute,
    );

    return minuto.isBefore(fecha)
        ? minuto.add(const Duration(minutes: 1))
        : minuto;
  }
}