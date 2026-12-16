import 'sesion_trabajo.dart';

enum MotivoSinPlanificar {
  sinDuracion,
  vencida,
  sinDisponibilidad,
  tiempoInsuficiente,
  fueraDelHorizonte,
}

class TareaSinPlanificar {
  final String tareaId;
  final int? minutosPendientes;
  final MotivoSinPlanificar motivo;

  const TareaSinPlanificar({
    required this.tareaId,
    required this.minutosPendientes,
    required this.motivo,
  });
}

class ResultadoPlanificacion {
  final List<SesionTrabajo> sesiones;
  final List<TareaSinPlanificar> alertas;

  ResultadoPlanificacion({
    required List<SesionTrabajo> sesiones,
    required List<TareaSinPlanificar> alertas,
  })  : sesiones = List.unmodifiable(sesiones),
        alertas = List.unmodifiable(alertas);

  int get minutosPlanificados => sesiones.fold(
    0,
        (total, sesion) => total + sesion.duracionMinutos,
  );

  int get minutosSinPlanificar => alertas.fold(
    0,
        (total, alerta) =>
    total + (alerta.minutosPendientes ?? 0),
  );

  List<SesionTrabajo> sesionesDe(String tareaId) {
    return sesiones
        .where((s) => s.tareaId == tareaId)
        .toList();
  }

  List<SesionTrabajo> sesionesDelDia(DateTime fecha) {
    return sesiones.where((s) {
      return s.inicio.year == fecha.year &&
          s.inicio.month == fecha.month &&
          s.inicio.day == fecha.day;
    }).toList();
  }
}