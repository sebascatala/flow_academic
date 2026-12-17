import 'package:flutter/foundation.dart';

import '../../domain/entities/recomendacion.dart';
import '../../domain/repositories/recomendacion_repository.dart';

class RecomendacionesProvider extends ChangeNotifier {
  RecomendacionesProvider({
    required this.repositorio,
  });

  final RecomendacionRepository repositorio;

  List<Recomendacion> recomendaciones = [];

  bool cargando = false;

  String? error;

  final _cache = <String, List<Recomendacion>>{};

  String _actual = '';

  int _solicitud = 0;

  bool _cerrado = false;

  Future<void> cargar(
      String titulo,
      String descripcion,
      String materia, {
        bool forzar = false,
      }) async {
    if (_cerrado) return;

    final clave = '$titulo|$descripcion|$materia';

    if (cargando && _actual == clave && !forzar) {
      return;
    }

    final solicitud = ++_solicitud;

    _actual = clave;

    error = null;

    recomendaciones = _cache[clave] ?? [];

    cargando = forzar || !_cache.containsKey(clave);

    notifyListeners();

    if (!cargando) return;

    try {
      final lista = await repositorio.recomendar(
        titulo: titulo,
        descripcion: descripcion,
        materia: materia,
      );

      if (_cerrado || solicitud != _solicitud) {
        return;
      }

      if (lista.isNotEmpty) {
        _cache[clave] = List.unmodifiable(lista);
      } else {
        _cache.remove(clave);
      }

      recomendaciones = lista;
    } catch (e) {
      if (_cerrado || solicitud != _solicitud) {
        return;
      }

      error = e is RecomendacionException
          ? e.mensaje
          : 'Ocurrió un error al cargar los recursos.';
    } finally {
      if (!_cerrado && solicitud == _solicitud) {
        cargando = false;

        notifyListeners();
      }
    }
  }

  @override
  void notifyListeners() {
    if (!_cerrado) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _cerrado = true;

    _solicitud++;

    super.dispose();
  }
}