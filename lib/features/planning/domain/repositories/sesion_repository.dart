
import '../entities/sesion_trabajo.dart';

abstract class SesionRepository {
  Stream<List<SesionTrabajo>> observar(
      String usuarioId,
      );

  Future<void> guardar(
      String usuarioId,
      SesionTrabajo sesion,
      );

  Future<void> guardarCambios({
    required String usuarioId,
    required List<SesionTrabajo> sesiones,
    required List<String> idsEliminar,
  });

  Future<void> completar({
    required String usuarioId,
    required String sesionId,
  });

  Future<void> eliminar(
      String usuarioId,
      String sesionId,
      );
}
