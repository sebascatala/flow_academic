import '../entities/recomendacion.dart';

class RecomendacionException implements Exception {
  final String mensaje;
  const RecomendacionException(this.mensaje);
}

abstract class RecomendacionRepository {
  Future<List<Recomendacion>> recomendar({
    required String titulo,
    required String descripcion,
    required String materia,
  });
}
