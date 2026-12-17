import '../entities/materia.dart';

// Firestore: usuarios/{usuarioId}/materias/{materiaId}
abstract class MateriaRepository {
  Stream<List<Materia>> observarMaterias(String usuarioId);
  Future<void> crear(String usuarioId, Materia materia);
  Future<void> actualizar(String usuarioId, Materia materia);

  /// Elimina la materia y todas sus tareas.
  Future<void> eliminar(String usuarioId, String materiaId);
}
