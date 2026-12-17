import '../entities/disponibilidad_semanal.dart';

abstract class DisponibilidadRepository {
  Stream<DisponibilidadSemanal?> observar(
      String usuarioId,
      );

  Future<void> guardar(
      String usuarioId,
      DisponibilidadSemanal disponibilidad,
      );
}