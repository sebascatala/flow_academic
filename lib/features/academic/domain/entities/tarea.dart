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

  // Configuración de la estimación inteligente
  static const double margenSeguridadIA = 0.20;
  static const int intervaloRedondeoMinutos = 15;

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

  // ESTIMACIÓN INTELIGENTE

  bool get tieneEstimacionIA {
    final estimacion = analisisIA?.tiempoEstimadoMinutos;

    return estimacion != null && estimacion > 0;
  }

  int? get duracionEstimadaIAMinutos {
    if (!tieneEstimacionIA) return null;

    return analisisIA!.tiempoEstimadoMinutos;
  }

  int? get duracionPlanificadaMinutos {
    final estimacionIA = duracionEstimadaIAMinutos;

    // La estimación de IA tiene preferencia.
    if (estimacionIA != null) {
      final conMargen = estimacionIA * (1 + margenSeguridadIA);

      return (conMargen / intervaloRedondeoMinutos).ceil() *
          intervaloRedondeoMinutos;
    }

    // Duración manual como respaldo.
    final estimacionManual = duracionEstimadaMinutos;

    if (estimacionManual != null && estimacionManual > 0) {
      return estimacionManual;
    }

    return null;
  }

  bool get tieneDuracionEstimada => duracionPlanificadaMinutos != null;

  int? get duracionRestanteMinutos {
    if (estado == EstadoTarea.completada) {
      return 0;
    }

    final estimada = duracionPlanificadaMinutos;

    if (estimada == null) return null;

    final restante = estimada - duracionCompletadaMinutos;

    return restante > 0 ? restante : 0;
  }

  // PROGRESO

  double get progresoPlanificacion {
    if (estado == EstadoTarea.completada) {
      return 1.0;
    }

    final duracion = duracionPlanificadaMinutos;

    if (duracion == null || duracion <= 0) {
      return 0.0;
    }

    return (duracionCompletadaMinutos / duracion).clamp(0.0, 1.0).toDouble();
  }

  // COPIAS

  Tarea copyWith({
    EstadoTarea? estado,
    int? duracionEstimadaMinutos,
    int? duracionCompletadaMinutos,
    String? colorId,
    bool? permiteFragmentacion,
  }) => Tarea(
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
        duracionEstimadaMinutos ?? this.duracionEstimadaMinutos,
    duracionCompletadaMinutos:
        duracionCompletadaMinutos ?? this.duracionCompletadaMinutos,
    colorId: colorId ?? this.colorId,
    permiteFragmentacion: permiteFragmentacion ?? this.permiteFragmentacion,
  );

  Tarea conAnalisis(AnalisisTarea? analisis) => Tarea(
    id: id,
    materiaId: materiaId,
    titulo: titulo,
    descripcion: descripcion,
    fechaEntrega: fechaEntrega,
    dificultad: dificultad,
    importancia: importancia,
    estado: estado,
    analisisIA: analisis,
    duracionEstimadaMinutos: duracionEstimadaMinutos,
    duracionCompletadaMinutos: duracionCompletadaMinutos,
    colorId: colorId,
    permiteFragmentacion: permiteFragmentacion,
  );
}
