
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/features/auth/domain/entities/usuario.dart';
import 'package:flow_academic/features/auth/domain/repositories/auth_repository.dart';
import 'package:flow_academic/features/auth/presentation/pages/login_page.dart';
import 'package:flow_academic/features/auth/presentation/providers/auth_provider.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  Stream<Usuario?> get authStateChanges => const Stream.empty();

  @override
  Future<Usuario?> getCurrentUser() async => null;

  @override
  Future<Usuario> register({
    required String nombre,
    required String email,
    required String password,
    required String carrera,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Usuario> signIn({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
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
      expect(find.text('FlowAcademic'), findsOneWidget);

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
      expect(find.byType(TextFormField), findsNWidgets(2));

      expect(
        find.byTooltip('Mostrar contraseña'),
        findsOneWidget,
      );

      // Inicio de sesión
      expect(
        find.widgetWithText(FilledButton, 'Iniciar sesión'),
        findsOneWidget,
      );

      // Registro
      expect(
        find.widgetWithText(TextButton, 'Regístrate aquí'),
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
