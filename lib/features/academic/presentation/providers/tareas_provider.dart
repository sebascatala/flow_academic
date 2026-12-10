import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../domain/entities/tarea.dart';
import '../../domain/repositories/tarea_repository.dart';
import 'package:flow_academic/features/ prioritization/domain/repositories/analisis_tarea_repository.dart';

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

  bool get analizando => _analizando;
  final Set<String> _regenerando = {};

  bool estaRegenerando(String tareaId) {
    return _regenerando.contains(tareaId);
  }
  List<Tarea> get tareas => _tareas;
  bool get cargando => _cargando;
  String? get error => _error;

  Future<Tarea> _analizarTarea(Tarea tarea) async {
    if (analisisRepositorio == null ||
        tarea.descripcion.trim().isEmpty) {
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

    } catch (e, stackTrace) {
      debugPrint('ERROR IA: $e');
      debugPrintStack(stackTrace: stackTrace);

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
        : tarea.conAnalisis(original?.analisisIA);

    await repositorio.actualizar(usuarioId, actualizada);
  }

  Future<void> regenerarAnalisis(Tarea tarea) async {
    if (_regenerando.contains(tarea.id)) return;

    if (analisisRepositorio == null) {
      throw StateError('El servicio de IA no está disponible.');
    }

    if (tarea.descripcion.trim().isEmpty) {
      throw StateError(
        'La tarea necesita una descripción para ser analizada.',
      );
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

      await repositorio.actualizar(usuarioId, actualizada);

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
    _sub.cancel();
    super.dispose();
  }
}