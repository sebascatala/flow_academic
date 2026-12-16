import 'analisis_tarea.dart';

enum EstadoTarea { pendiente, completada }

class Tarea {
  final String id;
  final String materiaId;
  final String titulo;
  final String descripcion;
  final DateTime fechaEntrega;
  final int dificultad;
  final int importancia;
  final EstadoTarea estado;
  final AnalisisTarea? analisisIA;

  // Planificación
  final int? duracionEstimadaMinutos;
  final int duracionCompletadaMinutos;
  final String? colorId;
  final bool permiteFragmentacion;

  const Tarea({
    required this.id,
    required this.materiaId,
    required this.titulo,
    required this.fechaEntrega,
    required this.dificultad,
    required this.importancia,
    this.descripcion = '',
    this.estado = EstadoTarea.pendiente,
    this.analisisIA,
    this.duracionEstimadaMinutos,
    this.duracionCompletadaMinutos = 0,
    this.colorId,
    this.permiteFragmentacion = true,
  });

  bool get tieneDuracionEstimada =>
      duracionEstimadaMinutos != null &&
          duracionEstimadaMinutos! > 0;

  int? get duracionRestanteMinutos {
    if (estado == EstadoTarea.completada) {
      return 0;
    }

    final estimada = duracionEstimadaMinutos;

    if (estimada == null) return null;

    final restante =
        estimada - duracionCompletadaMinutos;

    return restante > 0 ? restante : 0;
  }

  Tarea copyWith({
    EstadoTarea? estado,
    int? duracionEstimadaMinutos,
    int? duracionCompletadaMinutos,
    String? colorId,
    bool? permiteFragmentacion,
  }) =>
      Tarea(
        id: id,
        materiaId: materiaId,
        titulo: titulo,
        descripcion: descripcion,
        fechaEntrega: fechaEntrega,
        dificultad: dificultad,
        importancia: importancia,
        estado: estado ?? this.estado,
        analisisIA: analisisIA,

        duracionEstimadaMinutos:
        duracionEstimadaMinutos ??
            this.duracionEstimadaMinutos,

        duracionCompletadaMinutos:
        duracionCompletadaMinutos ??
            this.duracionCompletadaMinutos,

        colorId: colorId ?? this.colorId,

        permiteFragmentacion:
        permiteFragmentacion ??
            this.permiteFragmentacion,
      );

  Tarea conAnalisis(AnalisisTarea? analisis) =>
      Tarea(
        id: id,
        materiaId: materiaId,
        titulo: titulo,
        descripcion: descripcion,
        fechaEntrega: fechaEntrega,
        dificultad: dificultad,
        importancia: importancia,
        estado: estado,
        analisisIA: analisis,

        duracionEstimadaMinutos:
        duracionEstimadaMinutos,

        duracionCompletadaMinutos:
        duracionCompletadaMinutos,

        colorId: colorId,

        permiteFragmentacion:
        permiteFragmentacion,
      );
}