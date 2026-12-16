import 'package:material_ui/material_ui.dart';

import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;

  AuthProvider({required this.authRepository});

  Usuario? _usuario;
  bool _isLoading = false;
  String? _errorMessage;

  Usuario? get usuario => _usuario;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool _gestionandoCuenta = false;
  bool? _emailVerificado;
  String? _errorCuenta;

  bool get gestionandoCuenta => _gestionandoCuenta;
  bool? get emailVerificado => _emailVerificado;
  String? get errorCuenta => _errorCuenta;

  Future<void> signIn({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _usuario = await authRepository.signIn(email: email, password: password);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await authRepository.signOut();

    _usuario = null;
    _emailVerificado = null;
    _errorCuenta = null;

    notifyListeners();
  }
  Future<bool> _ejecutarGestionCuenta(
      Future<void> Function() operacion,
      ) async {
    if (_gestionandoCuenta || _usuario == null) {
      return false;
    }

    final usuarioId = _usuario!.id;

    _gestionandoCuenta = true;
    _errorCuenta = null;

    notifyListeners();

    try {
      await operacion();

      return _usuario?.id == usuarioId;
    } catch (e) {
      if (_usuario?.id == usuarioId) {
        _errorCuenta = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      }

      return false;
    } finally {
      _gestionandoCuenta = false;
      notifyListeners();
    }
  }
  Future<void> register({
    required String nombre,
    required String email,
    required String password,
    required String carrera,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _usuario = await authRepository.register(
        nombre: nombre,
        email: email,
        password: password,
        carrera: carrera,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<bool> actualizarPerfil({
    required String nombre,
    required String carrera,
  }) {
    return _ejecutarGestionCuenta(() async {
      final usuarioId = _usuario!.id;

      final actualizado =
      await authRepository.actualizarPerfil(
        nombre: nombre,
        carrera: carrera,
      );

      if (_usuario?.id == usuarioId &&
          actualizado.id == usuarioId) {
        _usuario = actualizado;
      }
    });
  }

  Future<bool> restablecerPassword() {
    return _ejecutarGestionCuenta(() async {
      await authRepository.restablecerPassword();
    });
  }

  Future<bool> consultarEmailVerificado() {
    return _ejecutarGestionCuenta(() async {
      final usuarioId = _usuario!.id;

      final verificado =
      await authRepository.consultarEmailVerificado();

      if (_usuario?.id == usuarioId) {
        _emailVerificado = verificado;
      }
    });
  }

  Future<bool> enviarVerificacionEmail() {
    return _ejecutarGestionCuenta(() async {
      await authRepository.enviarVerificacionEmail();
    });
  }
  Future<void> cargarSesion() async {
    try {
      _usuario = await authRepository.getCurrentUser();
    } catch (_) {
      _usuario = null;
    }
    notifyListeners();
  }
}
