import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';

import 'package:flow_academic/features/ prioritization/presentation/providers/prioridades_provider.dart';

import '../../domain/entities/disponibilidad_semanal.dart';
import '../../domain/entities/resultado_planificacion.dart';
import '../../domain/entities/sesion_trabajo.dart';
import '../../domain/services/motor_planificacion.dart';
import '../../domain/repositories/sesion_repository.dart';

import 'disponibilidad_provider.dart';

class PlanificacionProvider extends ChangeNotifier {
  PlanificacionProvider({
    required this.tareasProvider,
    required this.prioridadesProvider,
    required this.disponibilidadProvider,
    required this.sesionRepository,
    required this.usuarioId,
    this.motor = const MotorPlanificacion(),
    DateTime Function()? reloj,
  }) : _reloj = reloj ?? DateTime.now {
    tareasProvider.addListener(_programarRecalculo);
    prioridadesProvider.addListener(_programarRecalculo);
    disponibilidadProvider.addListener(_programarRecalculo);

    _observarSesiones();

    _recalcular();

    _temporizador = Timer.periodic(
      const Duration(minutes: 1),
          (_) => _programarRecalculo(),
    );
  }
  final TareasProvider tareasProvider;
  final PrioridadesProvider prioridadesProvider;
  final DisponibilidadProvider disponibilidadProvider;
  final SesionRepository sesionRepository;
  final String usuarioId;

  StreamSubscription<List<SesionTrabajo>>? _sesionesSub;

  List<SesionTrabajo> _sesionesGuardadas = [];

  bool _sesionesCargadas = false;
  bool _sincronizando = false;
  bool _recalculoPendiente = false;

  String? _errorSesiones;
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
  bool get sincronizando => _sincronizando;

  List<SesionTrabajo> get sesionesGuardadas =>
      List.unmodifiable(_sesionesGuardadas);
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
// PERSISTENCIA DE SESIONES

  void _observarSesiones() {
    _sesionesSub = sesionRepository
        .observar(usuarioId)
        .listen(
          (lista) {
        if (_disposed) return;

        _sesionesGuardadas = lista;
        _sesionesCargadas = true;
        _errorSesiones = null;

        _programarRecalculo();
      },
      onError: (Object error) {
        if (_disposed) return;

        _errorSesiones =
        'No se pudieron recuperar las sesiones.';

        _programarRecalculo();
      },
    );
  }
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
  Future<void> completarSesion(
      String sesionId,
      ) async {
    if (_disposed) return;

    await sesionRepository.completar(
      usuarioId: usuarioId,
      sesionId: sesionId,
    );

    if (!_disposed) {
      _programarRecalculo();
    }
  }
  Future<void> _sincronizarSesiones({
    required List<SesionTrabajo> nuevas,
    required List<SesionTrabajo> anteriores,
    required DateTime ahora,
  }) async {
    final anterioresPorId = {
      for (final sesion in anteriores)
        sesion.identidad: sesion,
    };

    final nuevasPorId = {
      for (final sesion in nuevas)
        sesion.identidad: sesion,
    };

    final guardar = <SesionTrabajo>[];
    final eliminar = <String>[];

    for (final nueva in nuevas) {
      final anterior =
      anterioresPorId[nueva.identidad];

      if (anterior == null) {
        guardar.add(nueva);
        continue;
      }

      if (anterior.estadoEn(ahora) !=
          EstadoSesion.pendiente) {
        continue;
      }

      if (!_mismaSesion(anterior, nueva)) {
        guardar.add(nueva);
      }
    }

    for (final anterior in anteriores) {
      if (anterior.estadoEn(ahora) !=
          EstadoSesion.pendiente) {
        continue;
      }

      if (!nuevasPorId.containsKey(
        anterior.identidad,
      )) {
        eliminar.add(anterior.identidad);
      }
    }

    if (guardar.isEmpty && eliminar.isEmpty) {
      return;
    }

    await sesionRepository.guardarCambios(
      usuarioId: usuarioId,
      sesiones: guardar,
      idsEliminar: eliminar,
    );
  }
  Future<void> _recalcular() async {
    if (_disposed) return;

    if (_sincronizando) {
      _recalculoPendiente = true;
      return;
    }

    final errorOrigen =
        tareasProvider.error ??
            prioridadesProvider.error ??
            disponibilidadProvider.error ??
            _errorSesiones;

    if (errorOrigen != null) {
      _cargando = false;
      _error = errorOrigen;

      notifyListeners();
      return;
    }

    final esperandoDatos =
        tareasProvider.cargando ||
            prioridadesProvider.cargando ||
            disponibilidadProvider.cargando ||
            !_sesionesCargadas;

    if (esperandoDatos) {
      _cargando = true;
      _error = null;

      notifyListeners();
      return;
    }

    _sincronizando = true;

    try {
      final prioridades = <String, double>{
        for (final prioridad
        in prioridadesProvider.prioridades)
          prioridad.tarea.id: prioridad.puntaje,
      };

      final ahora = _reloj();

      final anteriores =
      List<SesionTrabajo>.of(_sesionesGuardadas);

      // Conservar sesiones que no pueden reprogramarse.
      final conservadas = anteriores
          .where(
            (sesion) =>
        sesion.estadoEn(ahora) !=
            EstadoSesion.pendiente,
      )
          .map(
            (sesion) => sesion.actualizarEstado(ahora),
      )
          .toList();

      // Generar una nueva planificación.
      final plan = motor.planificar(
        tareas: tareasProvider.tareas,
        disponibilidad: disponibilidad,
        prioridades: prioridades,
        desde: ahora,
        sesionesExistentes: conservadas,
      );

      // Combinar historial y nuevas sesiones.
      final combinadasPorId = <String, SesionTrabajo>{
        for (final sesion in plan.sesiones)
          sesion.identidad: sesion,
        for (final sesion in conservadas)
          sesion.identidad: sesion,
      };

      final combinadas = combinadasPorId.values.toList()
        ..sort(
              (a, b) => a.inicio.compareTo(b.inicio),
        );

      await _sincronizarSesiones(
        nuevas: combinadas,
        anteriores: anteriores,
        ahora: ahora,
      );

      if (_disposed) return;

      _resultado = ResultadoPlanificacion(
        sesiones: combinadas,
        alertas: plan.alertas,
      );

      _ultimaActualizacion = ahora;
      _cargando = false;
      _error = null;

    } catch (e, stackTrace) {
      debugPrint('ERROR PLANIFICACIÓN: $e');

      debugPrintStack(stackTrace: stackTrace);

      if (!_disposed) {
        _cargando = false;
        _error = 'No pudimos sincronizar tu planificación.';
      }
    } finally {
      _sincronizando = false;

      if (!_disposed) {
        notifyListeners();

        if (_recalculoPendiente) {
          _recalculoPendiente = false;
          _programarRecalculo();
        }
      }
    }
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

  bool _mismaSesion(
      SesionTrabajo a,
      SesionTrabajo b,
      ) {
    return a.identidad == b.identidad &&
        a.tareaId == b.tareaId &&
        a.inicio == b.inicio &&
        a.fin == b.fin &&
        a.estado == b.estado &&
        a.fechaCompletada == b.fechaCompletada;
  }
  @override
  void dispose() {
    _disposed = true;

    _temporizador?.cancel();
    _debounce?.cancel();
    _sesionesSub?.cancel();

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