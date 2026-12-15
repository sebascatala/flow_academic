import '../../../academic/domain/entities/analisis_tarea.dart';

abstract class AnalisisTareaRepository {
  Future<AnalisisTarea> analizar({
    required String titulo,
    required String descripcion,
    required String materia,
  });
}
