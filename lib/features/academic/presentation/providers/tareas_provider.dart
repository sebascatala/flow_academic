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
    _sub = repositorio
        .observarTareas(usuarioId)
        .listen(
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

  bool get servidorOcupadoIA => _motivoBloqueoIA is IAServidorOcupadoException;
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

  Future<void> crear(Tarea tarea) => repositorio.crear(usuarioId, tarea);
  Future<void> actualizar(Tarea tarea) => repositorio.actualizar(usuarioId, tarea);

  Future<void> eliminar(String tareaId) => repositorio.eliminar(usuarioId, tareaId);
  Future<void> marcarCompletada(String tareaId) =>
      repositorio.marcarCompletada(usuarioId, tareaId);

  @override
  void dispose() {
    _temporizadorRateLimit?.cancel();
    _sub.cancel();
    super.dispose();
  }
}
