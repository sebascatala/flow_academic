import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../domain/entities/tarea.dart';
import '../../domain/repositories/tarea_repository.dart';
import 'package:flow_academic/features/ prioritization/domain/repositories/analisis_tarea_repository.dart';
import 'package:flow_academic/features/ prioritization/domain/exceptions/rate_limit_exception.dart';
import 'package:flow_academic/features/ prioritization/domain/exceptions/ia_exception.dart';

class TareasProvider extends ChangeNotifier {
  TareasProvider({
    required this.repositorio,
    required this.usuarioId,
    this.analisisRepositorio,
    this.obtenerNombreMateria,
  }) {
    _sub = repositorio.observarTareas(usuarioId).listen(
          (lista) {
        _tareas = lista;
        _cargando = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _cargando = false;
        _error = 'No se pudieron cargar las tareas.';
        notifyListeners();
      },
    );
  }

  final TareaRepository repositorio;
  final String usuarioId;

  final AnalisisTareaRepository? analisisRepositorio;
  final String Function(String materiaId)? obtenerNombreMateria;

  late final StreamSubscription<List<Tarea>> _sub;

  List<Tarea> _tareas = [];
  bool _cargando = true;
  String? _error;
  bool _analizando = false;
  IAException? _ultimoErrorIA;

  IAException? get ultimoErrorIA => _ultimoErrorIA;

  void limpiarErrorIA() {
    if (_ultimoErrorIA == null) return;

    _ultimoErrorIA = null;
    notifyListeners();
  }
  Timer? _temporizadorRateLimit;
  DateTime? _finBloqueoIA;
  IAException? _motivoBloqueoIA;

  IAException? get motivoBloqueoIA => _motivoBloqueoIA;

  bool get servidorOcupadoIA =>
      _motivoBloqueoIA is IAServidorOcupadoException;
  int _segundosEsperaIA = 0;
  int get segundosEsperaIA => _segundosEsperaIA;
  bool get iaBloqueada => _segundosEsperaIA > 0;
  bool get analizando => _analizando;
  final Set<String> _regenerando = {};

  bool estaRegenerando(String tareaId) {
    return _regenerando.contains(tareaId);
  }
  List<Tarea> get tareas => _tareas;
  bool get cargando => _cargando;
  String? get error => _error;

  void _activarRateLimit(
      int segundos, {
        required IAException motivo,
      }) {
    final nuevoFin = DateTime.now().add(
      Duration(seconds: segundos > 0 ? segundos : 1),
    );

    if (_finBloqueoIA != null &&
        _finBloqueoIA!.isAfter(nuevoFin)) {
      return;
    }

    _temporizadorRateLimit?.cancel();

    _finBloqueoIA = nuevoFin;
    _motivoBloqueoIA = motivo;

    _actualizarTiempoEspera();

    _temporizadorRateLimit = Timer.periodic(
      const Duration(seconds: 1),
          (_) => _actualizarTiempoEspera(),
    );
  }
  void _actualizarTiempoEspera() {
    final fin = _finBloqueoIA;

    if (fin == null) return;

    final milisegundos = fin
        .difference(DateTime.now())
        .inMilliseconds;

    _segundosEsperaIA = milisegundos > 0
        ? (milisegundos / 1000).ceil()
        : 0;

    if (_segundosEsperaIA == 0) {
      _temporizadorRateLimit?.cancel();
      _temporizadorRateLimit = null;
      _finBloqueoIA = null;
      _motivoBloqueoIA = null;
    }
    notifyListeners();
  }
  void _gestionarErrorIA(IAException error) {
    _ultimoErrorIA = error;

    if (error is RateLimitException) {
      _activarRateLimit(
        error.segundosEspera,
        motivo: error,
      );

    } else if (error is IAServidorOcupadoException) {
      _activarRateLimit(
        error.segundosEspera,
        motivo: error,
      );
    }

    notifyListeners();
  }
  IAException _errorBloqueoActual() {
    if (servidorOcupadoIA) {
      return IAServidorOcupadoException(
        segundosEspera: segundosEsperaIA,
      );
    }

    return RateLimitException(
      segundosEspera: segundosEsperaIA,
    );
  }
  Future<Tarea> _analizarTarea(Tarea tarea) async {
    _ultimoErrorIA = null;

    if (analisisRepositorio == null ||
        tarea.descripcion.trim().isEmpty) {
      return tarea.conAnalisis(null);
    }

    if (iaBloqueada) {
      _ultimoErrorIA = _errorBloqueoActual();

      notifyListeners();

      return tarea.conAnalisis(null);
    }
    _analizando = true;
    notifyListeners();

    try {
      final analisis = await analisisRepositorio!.analizar(
        titulo: tarea.titulo,
        descripcion: tarea.descripcion,
        materia: obtenerNombreMateria?.call(tarea.materiaId)
            ?? 'Sin materia',
      );

      return tarea.conAnalisis(analisis);

    } on IAException catch (e) {

      _gestionarErrorIA(e);

      return tarea.conAnalisis(null);

    } catch (e, stackTrace) {

      debugPrint('ERROR IA: $e');
      debugPrintStack(stackTrace: stackTrace);

      _gestionarErrorIA(
        const IADesconocidaException(),
      );

      return tarea.conAnalisis(null);

    } finally {
      _analizando = false;
      notifyListeners();
    }
  }
  Future<void> crear(Tarea tarea) async {
    final analizada = await _analizarTarea(tarea);

    await repositorio.crear(usuarioId, analizada);
  }

  Future<void> actualizar(Tarea tarea) async {
    Tarea? original;

    for (final t in _tareas) {
      if (t.id == tarea.id) {
        original = t;
        break;
      }
    }

    final necesitaAnalisis =
        original == null ||
            original.titulo != tarea.titulo ||
            original.descripcion != tarea.descripcion ||
            original.materiaId != tarea.materiaId ||
            original.analisisIA == null;

    final actualizada = necesitaAnalisis
        ? await _analizarTarea(tarea)
        : tarea.conAnalisis(original.analisisIA);

    await repositorio.actualizar(usuarioId, actualizada);
  }

  Future<void> regenerarAnalisis(Tarea tarea) async {
    if (_regenerando.contains(tarea.id)) return;

    _ultimoErrorIA = null;

    if (iaBloqueada) {
      final error = _errorBloqueoActual();

      _ultimoErrorIA = error;

      notifyListeners();

      throw error;
    }
    if (analisisRepositorio == null) {
      final error = const IANoDisponibleException();

      _gestionarErrorIA(error);

      throw error;
    }

    if (tarea.descripcion.trim().isEmpty) {
      final error = const IADatosInvalidosException();

      _gestionarErrorIA(error);

      throw error;
    }

    _regenerando.add(tarea.id);
    notifyListeners();

    try {
      final analisis = await analisisRepositorio!.analizar(
        titulo: tarea.titulo,
        descripcion: tarea.descripcion,
        materia: obtenerNombreMateria?.call(tarea.materiaId)
            ?? 'Sin materia',
      );

      final actualizada = tarea.conAnalisis(analisis);

      await repositorio.actualizar(
        usuarioId,
        actualizada,
      );

    } on IAException catch (e) {

      _gestionarErrorIA(e);

      rethrow;

    } catch (e, stackTrace) {

      debugPrint('ERROR AL REGENERAR IA: $e');
      debugPrintStack(stackTrace: stackTrace);

      rethrow;

    } finally {
      _regenerando.remove(tarea.id);
      notifyListeners();
    }
  }

  Future<void> eliminar(String tareaId) =>
      repositorio.eliminar(usuarioId, tareaId);

  Future<void> marcarCompletada(String tareaId) =>
      repositorio.marcarCompletada(usuarioId, tareaId);

  @override
  void dispose() {
    _temporizadorRateLimit?.cancel();
    _sub.cancel();
    super.dispose();
  }
}