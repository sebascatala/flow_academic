
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/sesion_trabajo.dart';
import '../../domain/repositories/sesion_repository.dart';
import '../models/sesion_trabajo_model.dart';

class FirestoreSesionRepository
    implements SesionRepository {
  FirestoreSesionRepository({
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // REFERENCIAS

  CollectionReference<Map<String, dynamic>> _col(
      String usuarioId,
      ) {
    return _db
        .collection('usuarios')
        .doc(usuarioId)
        .collection('sesiones');
  }

  DocumentReference<Map<String, dynamic>> _tareaDoc(
      String usuarioId,
      String tareaId,
      ) {
    return _db
        .collection('usuarios')
        .doc(usuarioId)
        .collection('tareas')
        .doc(tareaId);
  }

  // OBSERVAR SESIONES

  @override
  Stream<List<SesionTrabajo>> observar(
      String usuarioId,
      ) {
    return _col(usuarioId)
        .orderBy('inicio')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(
            (doc) => SesionTrabajoModel.fromMap(
          doc.data(),
          doc.id,
        ),
      )
          .toList(),
    );
  }

  // GUARDAR SESIÓN NUEVA

  @override
  Future<void> guardar(
      String usuarioId,
      SesionTrabajo sesion,
      ) async {
    final referencia = _col(usuarioId).doc(
      sesion.identidad,
    );

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(
        referencia,
      );

      if (snapshot.exists) {
        return;
      }

      transaction.set(
        referencia,
        SesionTrabajoModel.toMap(sesion),
      );
    });
  }

  // GUARDAR CAMBIOS DE PLANIFICACIÓN

  @override
  Future<void> guardarCambios({
    required String usuarioId,
    required List<SesionTrabajo> sesiones,
    required List<String> idsEliminar,
  }) async {
    final nuevasPorId = {
      for (final sesion in sesiones)
        sesion.identidad: sesion,
    };

    final ids = {
      ...nuevasPorId.keys,
      ...idsEliminar,
    };

    if (ids.isEmpty) return;

    // Límite conservador para una sola transacción.
    if (ids.length > 400) {
      throw StateError(
        'Demasiados cambios en una planificación.',
      );
    }

    await _db.runTransaction((transaction) async {
      final existentes =
      <String, SesionTrabajo?>{};

      // Primero se realizan todas las lecturas.
      for (final id in ids) {
        final snapshot = await transaction.get(
          _col(usuarioId).doc(id),
        );

        final data = snapshot.data();

        existentes[id] = data == null
            ? null
            : SesionTrabajoModel.fromMap(
          data,
          id,
        );
      }

      final ahora = DateTime.now();

      // Después se realizan las escrituras.
      for (final id in ids) {
        final existente = existentes[id];
        final nueva = nuevasPorId[id];

        final referencia =
        _col(usuarioId).doc(id);

        if (existente != null) {
          final estado = existente.estadoEn(ahora);

          // No sobrescribir ni eliminar el historial
          // o las sesiones que ya comenzaron.
          if (estado != EstadoSesion.pendiente) {
            continue;
          }
        }

        if (nueva != null) {
          transaction.set(
            referencia,
            SesionTrabajoModel.toMap(nueva),
          );
        } else if (existente != null) {
          transaction.delete(referencia);
        }
      }
    });
  }

  // COMPLETAR SESIÓN

  @override
  Future<void> completar({
    required String usuarioId,
    required String sesionId,
  }) async {
    final sesionRef =
    _col(usuarioId).doc(sesionId);

    await _db.runTransaction((transaction) async {
      final sesionSnapshot =
      await transaction.get(sesionRef);

      final sesionData = sesionSnapshot.data();

      if (sesionData == null) {
        throw StateError(
          'La sesión no existe.',
        );
      }

      final sesion = SesionTrabajoModel.fromMap(
        sesionData,
        sesionSnapshot.id,
      );

      // Evita contabilizar dos veces una sesión.
      if (sesion.estaCompletada) {
        return;
      }

      final ahora = DateTime.now();

      if (sesion.estadoEn(ahora) !=
          EstadoSesion.enCurso) {
        throw StateError(
          'La sesión no está en curso.',
        );
      }

      final tareaRef = _tareaDoc(
        usuarioId,
        sesion.tareaId,
      );

      final tareaSnapshot =
      await transaction.get(tareaRef);

      final tareaData = tareaSnapshot.data();

      if (tareaData == null) {
        throw StateError(
          'La tarea asociada no existe.',
        );
      }

      if (tareaData['estado'] == 'completada') {
        throw StateError(
          'La tarea ya está completada.',
        );
      }

      transaction.update(
        sesionRef,
        {
          'estado': EstadoSesion.completada.name,
          'fechaCompletada':
          FieldValue.serverTimestamp(),
        },
      );

      transaction.update(
        tareaRef,
        {
          'duracionCompletadaMinutos':
          FieldValue.increment(
            sesion.duracionMinutos,
          ),
        },
      );
    });
  }

  // ELIMINAR SESIÓN PENDIENTE

  @override
  Future<void> eliminar(
      String usuarioId,
      String sesionId,
      ) {
    return guardarCambios(
      usuarioId: usuarioId,
      sesiones: [],
      idsEliminar: [sesionId],
    );
  }
}
