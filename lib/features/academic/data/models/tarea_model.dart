import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/tarea.dart';
import 'analisis_tarea_model.dart';

class TareaModel {
  static int? _duracionEstimada(dynamic valor) {
    if (valor is! num || !valor.isFinite) {
      return null;
    }

    final minutos = valor.toInt();

    return minutos > 0 ? minutos : null;
  }

  static int _duracionCompletada(dynamic valor) {
    if (valor is! num || !valor.isFinite) {
      return 0;
    }

    final minutos = valor.toInt();

    return minutos >= 0 ? minutos : 0;
  }

  static Tarea fromMap(
      Map<String, dynamic> d,
      String id,
      ) =>
      Tarea(
        id: id,
        materiaId: d['materiaId'] as String? ?? '',
        titulo: d['titulo'] as String? ?? '',
        descripcion: d['descripcion'] as String? ?? '',

        fechaEntrega:
        (d['fechaEntrega'] as Timestamp?)
            ?.toDate() ??
            DateTime.now(),

        dificultad:
        (d['dificultad'] as num?)?.toInt() ?? 3,

        importancia:
        (d['importancia'] as num?)?.toInt() ?? 3,

        estado: d['estado'] == 'completada'
            ? EstadoTarea.completada
            : EstadoTarea.pendiente,

        analisisIA: d['analisisIA'] is Map
            ? AnalisisTareaModel.fromMap(
          Map<String, dynamic>.from(
            d['analisisIA'],
          ),
        )
            : null,

        // Planificación
        duracionEstimadaMinutos:
        _duracionEstimada(
          d['duracionEstimadaMinutos'],
        ),

        duracionCompletadaMinutos:
        _duracionCompletada(
          d['duracionCompletadaMinutos'],
        ),

        colorId: d['colorId'] is String
            ? d['colorId'] as String
            : null,

        permiteFragmentacion:
        d['permiteFragmentacion'] is bool
            ? d['permiteFragmentacion'] as bool
            : true,
      );

  static Map<String, dynamic> toMap(Tarea t) => {
    'materiaId': t.materiaId,
    'titulo': t.titulo,
    'descripcion': t.descripcion,
    'fechaEntrega':
    Timestamp.fromDate(t.fechaEntrega),
    'dificultad': t.dificultad,
    'importancia': t.importancia,
    'estado': t.estado.name,

    'analisisIA': t.analisisIA == null
        ? null
        : AnalisisTareaModel.toMap(t.analisisIA!),

    // Planificación
    'duracionEstimadaMinutos':
    t.duracionEstimadaMinutos,

    'duracionCompletadaMinutos':
    t.duracionCompletadaMinutos,

    'colorId': t.colorId,

    'permiteFragmentacion':
    t.permiteFragmentacion,
  };
}