
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flow_academic/core/widgets/app_create_menu.dart';

void main() {
  Future<void> montarMenu(
      WidgetTester tester, {
        required VoidCallback onNuevaTarea,
        required VoidCallback onNuevaMateria,
      }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: const SizedBox.expand(),
          floatingActionButton: AppCreateMenu(
            onNuevaTarea: onNuevaTarea,
            onNuevaMateria: onNuevaMateria,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> abrirMenu(WidgetTester tester) async {
    expect(find.text('Crear'), findsOneWidget);

    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    expect(find.text('Nueva tarea'), findsOneWidget);
    expect(find.text('Nueva materia'), findsOneWidget);
  }

  group('Menu global de creacion', () {
    testWidgets(
      'WL-05 Ejecuta la accion nueva tarea',
          (tester) async {
        int llamadasTarea = 0;
        int llamadasMateria = 0;

        await montarMenu(
          tester,
          onNuevaTarea: () => llamadasTarea++,
          onNuevaMateria: () => llamadasMateria++,
        );

        await abrirMenu(tester);

        await tester.tap(find.text('Nueva tarea'));
        await tester.pumpAndSettle();

        expect(llamadasTarea, 1);
        expect(llamadasMateria, 0);

        expect(find.text('Nueva tarea'), findsNothing);
        expect(find.text('Nueva materia'), findsNothing);
      },
    );

    testWidgets(
      'WL-14 Ejecuta la accion nueva materia',
          (tester) async {
        int llamadasTarea = 0;
        int llamadasMateria = 0;

        await montarMenu(
          tester,
          onNuevaTarea: () => llamadasTarea++,
          onNuevaMateria: () => llamadasMateria++,
        );

        await abrirMenu(tester);

        await tester.tap(find.text('Nueva materia'));
        await tester.pumpAndSettle();

        expect(llamadasMateria, 1);
        expect(llamadasTarea, 0);

        expect(find.text('Nueva tarea'), findsNothing);
        expect(find.text('Nueva materia'), findsNothing);
      },
    );
  });
}
