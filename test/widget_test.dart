import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/features/auth/domain/entities/usuario.dart';
import 'package:flow_academic/features/auth/domain/repositories/auth_repository.dart';
import 'package:flow_academic/features/auth/presentation/pages/login_page.dart';
import 'package:flow_academic/features/auth/presentation/providers/auth_provider.dart';

class FakeAuthRepository implements AuthRepository {
  Usuario? _usuario;
  bool _emailVerificado = false;

  @override
  Stream<Usuario?> get authStateChanges =>
      const Stream.empty();

  @override
  Future<Usuario?> getCurrentUser() async => _usuario;

  @override
  Future<Usuario> register({
    required String nombre,
    required String email,
    required String password,
    required String carrera,
  }) async {
    _emailVerificado = false;

    _usuario = Usuario(
      id: 'test-user-id',
      nombre: nombre,
      email: email,
      carrera: carrera,
    );

    return _usuario!;
  }

  @override
  Future<Usuario> signIn({
    required String email,
    required String password,
  }) async {
    _emailVerificado = false;

    _usuario = Usuario(
      id: 'test-user-id',
      nombre: 'Usuario de prueba',
      email: email,
      carrera: 'Ingeniería de Software',
    );

    return _usuario!;
  }

  @override
  Future<void> signOut() async {
    _usuario = null;
    _emailVerificado = false;
  }

  // Gestión de cuenta

  @override
  Future<Usuario> actualizarPerfil({
    required String nombre,
    required String carrera,
  }) async {
    final usuario = _usuario;

    if (usuario == null) {
      throw StateError('No hay una sesión activa.');
    }

    _usuario = Usuario(
      id: usuario.id,
      nombre: nombre,
      email: usuario.email,
      carrera: carrera,
    );

    return _usuario!;
  }

  @override
  Future<void> restablecerPassword() async {
    if (_usuario == null) {
      throw StateError('No hay una sesión activa.');
    }
  }

  @override
  Future<bool> consultarEmailVerificado() async {
    if (_usuario == null) {
      throw StateError('No hay una sesión activa.');
    }

    return _emailVerificado;
  }

  @override
  Future<void> enviarVerificacionEmail() async {
    if (_usuario == null) {
      throw StateError('No hay una sesión activa.');
    }
  }

  // Permite simular la verificación en futuras pruebas.
  void simularEmailVerificado() {
    _emailVerificado = true;
  }
}

void main() {
  testWidgets(
    'LoginPage renderiza correctamente',
        (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1080, 1920);

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authRepository: FakeAuthRepository(),
          ),
          child: const MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Identidad visual
      expect(
        find.text('FlowAcademic'),
        findsOneWidget,
      );

      expect(
        find.bySemanticsLabel('Logo de FlowAcademic'),
        findsOneWidget,
      );

      expect(
        find.text('Todo fluye cuando hay orden.'),
        findsOneWidget,
      );

      // Encabezado
      expect(
        find.text('Bienvenido de nuevo.'),
        findsOneWidget,
      );

      // Formulario
      expect(
        find.byType(TextFormField),
        findsNWidgets(2),
      );

      expect(
        find.byTooltip('Mostrar contraseña'),
        findsOneWidget,
      );

      // Inicio de sesión
      expect(
        find.widgetWithText(
          FilledButton,
          'Iniciar sesión',
        ),
        findsOneWidget,
      );

      // Registro
      expect(
        find.widgetWithText(
          TextButton,
          'Regístrate aquí',
        ),
        findsOneWidget,
      );

      // Pie de página
      expect(
        find.text('Encuentra tu ritmo.'),
        findsOneWidget,
      );
    },
  );
}