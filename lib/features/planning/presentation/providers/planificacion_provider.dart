import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';

import 'package:flow_academic/features/ prioritization/presentation/providers/prioridades_provider.dart';

import '../../domain/entities/disponibilidad_semanal.dart';
import '../../domain/entities/resultado_planificacion.dart';
import '../../domain/entities/sesion_trabajo.dart';
import '../../domain/services/motor_planificacion.dart';

import 'disponibilidad_provider.dart';

class PlanificacionProvider extends ChangeNotifier {
  PlanificacionProvider({
    required this.tareasProvider,
    required this.prioridadesProvider,
    required this.disponibilidadProvider,
    this.motor = const MotorPlanificacion(),
    DateTime Function()? reloj,
  }) : _reloj = reloj ?? DateTime.now {
    tareasProvider.addListener(_programarRecalculo);
    prioridadesProvider.addListener(_programarRecalculo);
    disponibilidadProvider.addListener(_programarRecalculo);

    _recalcular();

    _temporizador = Timer.periodic(
      const Duration(minutes: 1),
          (_) => _programarRecalculo(),
    );
  }

  final TareasProvider tareasProvider;
  final PrioridadesProvider prioridadesProvider;
  final DisponibilidadProvider disponibilidadProvider;

  final MotorPlanificacion motor;
  final DateTime Function() _reloj;

  Timer? _temporizador;
  Timer? _debounce;

  bool _disposed = false;
  bool _cargando = true;

  String? _error;
  DateTime? _ultimaActualizacion;

  ResultadoPlanificacion _resultado =
  ResultadoPlanificacion(
    sesiones: [],
    alertas: [],
  );

  // GETTERS

  bool get cargando => _cargando;

  String? get error => _error;

  DateTime? get ultimaActualizacion =>
      _ultimaActualizacion;

  ResultadoPlanificacion get resultado =>
      _resultado;

  List<SesionTrabajo> get sesiones =>
      _resultado.sesiones;

  List<TareaSinPlanificar> get alertas =>
      _resultado.alertas;

  DisponibilidadSemanal get disponibilidad =>
      disponibilidadProvider.disponibilidad;

  bool get disponibilidadConfigurada =>
      disponibilidadProvider.configurada;

  bool get tieneDisponibilidad =>
      !disponibilidad.estaVacia;

  bool get tieneSesiones =>
      sesiones.isNotEmpty;

  bool get tieneAlertas =>
      alertas.isNotEmpty;

  int get minutosPlanificados =>
      _resultado.minutosPlanificados;

  int get minutosSinPlanificar =>
      _resultado.minutosSinPlanificar;

  // RECÁLCULO AUTOMÁTICO

  void _programarRecalculo() {
    if (_disposed) return;

    _debounce?.cancel();

    _debounce = Timer(
      const Duration(milliseconds: 150),
      _recalcular,
    );
  }

  void recalcular() {
    if (_disposed) return;

    _debounce?.cancel();

    _recalcular();
  }

  void _recalcular() {
    if (_disposed) return;

    final errorOrigen =
        tareasProvider.error ??
            prioridadesProvider.error ??
            disponibilidadProvider.error;

    if (errorOrigen != null) {
      _cargando = false;
      _error = errorOrigen;

      _limpiarResultado();

      notifyListeners();

      return;
    }

    final esperandoDatos =
        tareasProvider.cargando ||
            prioridadesProvider.cargando ||
            disponibilidadProvider.cargando;

    if (esperandoDatos) {
      _cargando = true;
      _error = null;

      _limpiarResultado();

      notifyListeners();

      return;
    }

    try {
      final prioridades = <String, double>{
        for (final prioridad
        in prioridadesProvider.prioridades)
          prioridad.tarea.id: prioridad.puntaje,
      };

      final ahora = _reloj();

      _resultado = motor.planificar(
        tareas: tareasProvider.tareas,
        disponibilidad: disponibilidad,
        prioridades: prioridades,
        desde: ahora,
      );

      _ultimaActualizacion = ahora;

      _cargando = false;
      _error = null;

    } catch (e, stackTrace) {
      debugPrint('ERROR PLANIFICACIÓN: $e');

      debugPrintStack(
        stackTrace: stackTrace,
      );

      _limpiarResultado();

      _cargando = false;

      _error =
      'No pudimos generar tu planificación.';
    }
    debugPrint('========== PLANIFICACIÓN ==========');

    for (final tarea in tareasProvider.tareas) {
      final sesionesTarea = _resultado.sesiones
          .where((s) => s.tareaId == tarea.id)
          .toList();

      final minutosPlanificados = sesionesTarea.fold<int>(
        0,
            (total, s) => total + s.duracionMinutos,
      );

      debugPrint(
        '${tarea.titulo} | '
            'Estado: ${tarea.estado.name} | '
            'Estimación: ${tarea.duracionEstimadaMinutos} min | '
            'Restante: ${tarea.duracionRestanteMinutos} min | '
            'Fragmentación: ${tarea.permiteFragmentacion} | '
            'Entrega: ${tarea.fechaEntrega} | '
            'Sesiones nuevas: ${sesionesTarea.length} | '
            'Planificado: $minutosPlanificados min',
      );

      for (final sesion in sesionesTarea) {
        debugPrint(
          '  ${sesion.inicio} -> ${sesion.fin}',
        );
      }
    }

    for (final alerta in _resultado.alertas) {
      debugPrint(
        'ALERTA: ${alerta.tareaId} | '
            '${alerta.motivo} | '
            'Pendiente: ${alerta.minutosPendientes} min',
      );
    }

    debugPrint('===================================');
    notifyListeners();
  }

  void _limpiarResultado() {
    _resultado = ResultadoPlanificacion(
      sesiones: [],
      alertas: [],
    );

    _ultimaActualizacion = null;
  }

  // CONSULTAS DE TAREAS

  Tarea? tareaPorId(String tareaId) {
    for (final tarea in tareasProvider.tareas) {
      if (tarea.id == tareaId) {
        return tarea;
      }
    }

    return null;
  }

  List<SesionTrabajo> sesionesDeTarea(
      String tareaId,
      ) {
    return _resultado.sesionesDe(tareaId);
  }

  TareaSinPlanificar? alertaDeTarea(
      String tareaId,
      ) {
    for (final alerta in alertas) {
      if (alerta.tareaId == tareaId) {
        return alerta;
      }
    }

    return null;
  }

  // CONSULTAS TEMPORALES

  List<SesionTrabajo> sesionesDelDia(
      DateTime fecha,
      ) {
    return _resultado.sesionesDelDia(fecha);
  }

  List<SesionTrabajo> sesionesEntre({
    required DateTime desde,
    required DateTime hasta,
  }) {
    if (!hasta.isAfter(desde)) {
      return [];
    }

    return sesiones.where((sesion) {
      return sesion.inicio.isBefore(hasta) &&
          sesion.fin.isAfter(desde);
    }).toList();
  }

  DateTime inicioDeSemana(DateTime fecha) {
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day - (fecha.weekday - 1),
    );
  }

  List<SesionTrabajo> sesionesDeSemana(
      DateTime fecha,
      ) {
    final inicio = inicioDeSemana(fecha);

    final fin = DateTime(
      inicio.year,
      inicio.month,
      inicio.day + 7,
    );

    return sesionesEntre(
      desde: inicio,
      hasta: fin,
    );
  }

  // ESTADÍSTICAS

  int minutosDisponiblesDelDia(
      DateTime fecha,
      ) {
    return disponibilidad.minutosDelDia(
      fecha.weekday,
    );
  }

  int minutosPlanificadosDelDia(
      DateTime fecha,
      ) {
    return sesionesDelDia(fecha).fold(
      0,
          (total, sesion) =>
      total + sesion.duracionMinutos,
    );
  }

  int minutosLibresDelDia(
      DateTime fecha,
      ) {
    final libres =
        minutosDisponiblesDelDia(fecha) -
            minutosPlanificadosDelDia(fecha);

    return libres > 0 ? libres : 0;
  }

  int get minutosDisponiblesSemanales =>
      disponibilidad.minutosSemanales;

  int minutosPlanificadosDeSemana(
      DateTime fecha,
      ) {
    return sesionesDeSemana(fecha).fold(
      0,
          (total, sesion) =>
      total + sesion.duracionMinutos,
    );
  }

  int minutosLibresDeSemana(
      DateTime fecha,
      ) {
    final libres =
        minutosDisponiblesSemanales -
            minutosPlanificadosDeSemana(fecha);

    return libres > 0 ? libres : 0;
  }

  double ocupacionDeSemana(DateTime fecha) {
    final disponibles =
        minutosDisponiblesSemanales;

    if (disponibles == 0) return 0;

    return (
        minutosPlanificadosDeSemana(fecha) /
            disponibles
    ).clamp(0.0, 1.0).toDouble();
  }

  @override
  void dispose() {
    _disposed = true;

    _temporizador?.cancel();
    _debounce?.cancel();

    tareasProvider.removeListener(
      _programarRecalculo,
    );

    prioridadesProvider.removeListener(
      _programarRecalculo,
    );

    disponibilidadProvider.removeListener(
      _programarRecalculo,
    );

    super.dispose();
  }
}