import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/usuario_model.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  FirebaseAuthRepository({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<Usuario?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      return await getCurrentUser();
    });
  }

  @override
  Future<Usuario?> getCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('usuarios').doc(user.uid).get();
    if (!doc.exists || doc.data() == null) return null;

    return UsuarioModel.fromMap(doc.data()!, user.uid);
  }

  @override
  Future<Usuario> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user!.uid;
      final doc = await _firestore.collection('usuarios').doc(uid).get();
      if (!doc.exists || doc.data() == null) {
        throw Exception('No se encontraron los datos del usuario.');
      }
      return UsuarioModel.fromMap(doc.data()!, uid);
    } on FirebaseAuthException catch (e) {
      throw Exception(_mensajeDe(e));
    }
  }

  @override
  Future<Usuario> register({
    required String nombre,
    required String email,
    required String password,
    required String carrera,
  }) async {
    UserCredential credential;
    try {
      credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_mensajeDe(e));
    }

    final uid = credential.user!.uid;
    final nuevoUsuario = UsuarioModel(
      id: uid,
      nombre: nombre,
      email: email,
      carrera: carrera,
    );

    try {
      await _firestore
          .collection('usuarios')
          .doc(uid)
          .set(nuevoUsuario.toMap());
    } catch (_) {
      // Si falla el guardado, se borra la cuenta para no dejar un usuario sin datos
      await credential.user!.delete();
      throw Exception('No se pudo completar el registro. Intenta de nuevo.');
    }
    return nuevoUsuario;
  }

  String _mensajeDe(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'El correo no es válido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo.';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres).';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento.';
      default:
        return 'No se pudo completar la operación. Intenta de nuevo.';
    }
  }
  @override
  Future<Usuario> actualizarPerfil({
    required String nombre,
    required String carrera,
  }) async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception('No hay una sesión activa.');
    }

    final nombreLimpio = nombre.trim();
    final carreraLimpia = carrera.trim();

    if (nombreLimpio.isEmpty || carreraLimpia.isEmpty) {
      throw Exception('Completa todos los campos.');
    }

    final referencia = _firestore
        .collection('usuarios')
        .doc(user.uid);

    try {
      await referencia.update({
        'nombre': nombreLimpio,
        'carrera': carreraLimpia,
      });

      return UsuarioModel(
        id: user.uid,
        nombre: nombreLimpio,
        email: user.email ?? '',
        carrera: carreraLimpia,
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception(
          'No tienes permisos para actualizar el perfil.',
        );
      }

      throw Exception(
        'No pudimos actualizar tu perfil. Intenta nuevamente.',
      );
    }
  }
  @override
  Future<void> restablecerPassword() async {
    final user = _firebaseAuth.currentUser;
    final email = user?.email;

    if (email == null || email.isEmpty) {
      throw Exception('No hay un correo asociado a la cuenta.');
    }

    try {
      await _firebaseAuth.sendPasswordResetEmail(
        email: email,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_mensajeDe(e));
    }
  }
  @override
  Future<bool> consultarEmailVerificado() async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception('No hay una sesión activa.');
    }

    try {
      await user.reload();

      final actualizado = _firebaseAuth.currentUser;

      if (actualizado == null ||
          actualizado.uid != user.uid) {
        throw Exception('La sesión ha cambiado.');
      }

      return actualizado.emailVerified;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mensajeDe(e));
    }
  }
  @override
  Future<void> enviarVerificacionEmail() async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception('No hay una sesión activa.');
    }

    try {
      await user.reload();

      final actualizado = _firebaseAuth.currentUser;

      if (actualizado == null ||
          actualizado.uid != user.uid) {
        throw Exception('La sesión ha cambiado.');
      }

      if (actualizado.emailVerified) return;

      await actualizado.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw Exception(_mensajeDe(e));
    }
  }
  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
