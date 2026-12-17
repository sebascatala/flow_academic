
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/sesion_trabajo.dart';

class SesionTrabajoModel {
  static SesionTrabajo fromMap(
      Map<String, dynamic> data,
      String id,
      ) {
    final inicio = (data['inicio'] as Timestamp).toDate();
    final fin = (data['fin'] as Timestamp).toDate();

    if (!fin.isAfter(inicio)) {
      throw const FormatException(
        'La duración de la sesión es inválida.',
      );
    }

    return SesionTrabajo(
      id: id,
      tareaId: data['tareaId'] as String,
      inicio: inicio,
      fin: fin,
      estado: _estadoDesdeString(data['estado']),
      fechaCompletada:
      (data['fechaCompletada'] as Timestamp?)
          ?.toDate(),
    );
  }

  static Map<String, dynamic> toMap(
      SesionTrabajo sesion,
      ) {
    return {
      'tareaId': sesion.tareaId,
      'inicio': Timestamp.fromDate(sesion.inicio),
      'fin': Timestamp.fromDate(sesion.fin),
      'estado': sesion.estado.name,
      'fechaCompletada':
      sesion.fechaCompletada == null
          ? null
          : Timestamp.fromDate(
        sesion.fechaCompletada!,
      ),
    };
  }

  static EstadoSesion _estadoDesdeString(
      dynamic valor,
      ) {
    return switch (valor) {
      'pendiente' => EstadoSesion.pendiente,
      'enCurso' => EstadoSesion.enCurso,
      'completada' => EstadoSesion.completada,
      'atrasada' => EstadoSesion.atrasada,
      _ => throw FormatException(
        'Estado de sesión desconocido: $valor',
      ),
    };
  }
}
