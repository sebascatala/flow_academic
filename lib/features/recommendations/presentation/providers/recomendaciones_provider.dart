import 'package:flutter/foundation.dart';

import '../../domain/entities/recomendacion.dart';
import '../../domain/repositories/recomendacion_repository.dart';

class RecomendacionesProvider extends ChangeNotifier {
  RecomendacionesProvider({required this.repositorio});
  final RecomendacionRepository repositorio;

  List<Recomendacion> recomendaciones = [];
  bool cargando = false;
  String? error;

  final _cache = <String, List<Recomendacion>>{};
  String _actual = '';
  bool _cerrado = false;

  Future<void> cargar(String titulo, String descripcion, String materia) async {
    final clave = '$titulo|$descripcion|$materia';
    _actual = clave;
    error = null;
    recomendaciones = _cache[clave] ?? [];
    cargando = !_cache.containsKey(clave);
    notifyListeners();
    if (!cargando) return;

    try {
      final lista = await repositorio.recomendar(
        titulo: titulo,
        descripcion: descripcion,
        materia: materia,
      );
      if (lista.isNotEmpty) _cache[clave] = lista;
      if (_actual != clave) return;
      recomendaciones = lista;
    } catch (e) {
      if (_actual != clave) return;
      error = e is RecomendacionException ? e.mensaje : 'Ocurrió un error.';
    }
    cargando = false;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_cerrado) super.notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
