import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/disponibilidad_semanal.dart';
import '../../domain/repositories/disponibilidad_repository.dart';
import '../models/disponibilidad_model.dart';

class FirestoreDisponibilidadRepository
    implements DisponibilidadRepository {

  FirestoreDisponibilidadRepository({
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(
      String usuarioId,
      ) {
    return _db
        .collection('usuarios')
        .doc(usuarioId)
        .collection('configuracion')
        .doc('disponibilidad');
  }

  @override
  Stream<DisponibilidadSemanal?> observar(
      String usuarioId,
      ) {
    return _doc(usuarioId).snapshots().map((snapshot) {
      final data = snapshot.data();

      if (data == null) return null;

      return DisponibilidadModel.fromMap(data);
    });
  }

  @override
  Future<void> guardar(
      String usuarioId,
      DisponibilidadSemanal disponibilidad,
      ) {
    return _doc(usuarioId).set({
      ...DisponibilidadModel.toMap(disponibilidad),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }
}