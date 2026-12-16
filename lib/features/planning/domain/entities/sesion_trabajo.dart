
enum EstadoSesion {
  pendiente,
  enCurso,
  completada,
  atrasada,
}

class SesionTrabajo {
  final String id;
  final String tareaId;

  final DateTime inicio;
  final DateTime fin;

  final EstadoSesion estado;

  final DateTime? fechaCompletada;

  const SesionTrabajo({
    this.id = '',
    required this.tareaId,
    required this.inicio,
    required this.fin,
    this.estado = EstadoSesion.pendiente,
    this.fechaCompletada,
  });

  // DURACIÓN

  int get duracionMinutos =>
      fin.difference(inicio).inMinutes;

  DateTime get fecha =>
      DateTime(
        inicio.year,
        inicio.month,
        inicio.day,
      );

  // ESTADOS

  bool get estaPendiente =>
      estado == EstadoSesion.pendiente;

  bool get estaEnCurso =>
      estado == EstadoSesion.enCurso;

  bool get estaCompletada =>
      estado == EstadoSesion.completada;

  bool get estaAtrasada =>
      estado == EstadoSesion.atrasada;

  bool get esReprogramable =>
      estado == EstadoSesion.pendiente;

  // ESTADO SEGÚN EL TIEMPO

  EstadoSesion estadoEn(DateTime ahora) {
    if (estaCompletada) {
      return EstadoSesion.completada;
    }

    if (estaAtrasada) {
      return EstadoSesion.atrasada;
    }

    if (!ahora.isBefore(fin)) {
      return EstadoSesion.atrasada;
    }

    if (!ahora.isBefore(inicio)) {
      return EstadoSesion.enCurso;
    }

    return EstadoSesion.pendiente;
  }

  SesionTrabajo actualizarEstado(DateTime ahora) {
    return copyWith(
      estado: estadoEn(ahora),
    );
  }

  // IDENTIDAD

  String get identidad {
    if (id.isNotEmpty) return id;

    return '${tareaId}_${inicio.millisecondsSinceEpoch}';
  }

  // COMPLETAR SESIÓN

  SesionTrabajo completar({
    required DateTime ahora,
  }) {
    if (estaCompletada) return this;

    return copyWith(
      estado: EstadoSesion.completada,
      fechaCompletada: ahora,
    );
  }

  // COPIAS

  SesionTrabajo copyWith({
    String? id,
    DateTime? inicio,
    DateTime? fin,
    EstadoSesion? estado,
    DateTime? fechaCompletada,
  }) {
    return SesionTrabajo(
      id: id ?? this.id,
      tareaId: tareaId,
      inicio: inicio ?? this.inicio,
      fin: fin ?? this.fin,
      estado: estado ?? this.estado,
      fechaCompletada:
      fechaCompletada ?? this.fechaCompletada,
    );
  }
}
