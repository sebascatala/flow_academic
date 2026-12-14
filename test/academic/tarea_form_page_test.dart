
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/features/academic/domain/entities/materia.dart';
import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/domain/entities/analisis_tarea.dart';
import 'package:flow_academic/features/academic/presentation/pages/tarea_form_page.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';
import 'package:flow_academic/features/ prioritization/domain/exceptions/ia_exception.dart';

import 'tareas_provider_test.dart' as datos;

// ======================================================
// DATOS DE PRUEBA
// ======================================================

const materiaPrueba = Materia(
  id: 'materia-1',
  nombre: 'Ingenieria de Software',
  codigo: 'IS-101',
  docente: 'Docente de prueba',
  creditos: 5,
  promedio: 75,
);

// ======================================================
// PRUEBAS
// ======================================================

void main() {
  late datos.FakeTareaRepository repositorio;
  late datos.FakeAnalisisTareaRepository repositorioIA;
  late TareasProvider provider;

  setUp(() {
    repositorio = datos.FakeTareaRepository();

    repositorioIA = datos.FakeAnalisisTareaRepository()
      ..resultado = datos.analisisNuevo;

    provider = TareasProvider(
      repositorio: repositorio,
      usuarioId: 'usuario-prueba',
      analisisRepositorio: repositorioIA,
      obtenerNombreMateria: (_) => materiaPrueba.nombre,
    );
  });

  tearDown(() async {
    provider.dispose();
    await repositorio.cerrar();
  });

  // ====================================================
  // FUNCIONES AUXILIARES
  // ====================================================

  Future<void> montarFormulario(
      WidgetTester tester, {
        List<Materia> materias = const [materiaPrueba],
        Tarea? tareaInicial,
        Future<void> Function(Tarea)? onGuardar,
      }) async {
    // Configurar una pantalla virtual suficientemente grande.
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1080, 1920);

    // Restaurar la configuracion al finalizar cada prueba.
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      ChangeNotifierProvider<TareasProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TareaFormPage(
                        materias: materias,
                        tareaInicial: tareaInicial,
                        onGuardar: onGuardar ??
                            (tareaInicial == null
                                ? provider.crear
                                : provider.actualizar),
                      ),
                    ),
                  );
                },
                child: const Text('Abrir formulario'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir formulario'));
    await tester.pumpAndSettle();
  }

  Future<void> seleccionarOpcion(
      WidgetTester tester,
      Finder campo,
      String opcion,
      ) async {
    await tester.ensureVisible(campo);
    await tester.tap(campo);
    await tester.pumpAndSettle();

    await tester.tap(find.text(opcion).last);
    await tester.pumpAndSettle();
  }

  Future<void> llenarFormulario(
      WidgetTester tester, {
        String descripcion = 'Implementar una API REST',
      }) async {
    await tester.enterText(
      find.byType(TextFormField).first,
      'Desarrollo de API REST',
    );

    await seleccionarOpcion(
      tester,
      find.byType(DropdownButtonFormField<Materia>),
      materiaPrueba.nombre,
    );

    final campoFecha = find.text('Elige una fecha');

    await tester.ensureVisible(campoFecha);
    await tester.tap(campoFecha);
    await tester.pumpAndSettle();

    final calendario = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );

    final contexto = tester.element(
      find.byType(DatePickerDialog),
    );

    final aceptar = calendario.confirmText ??
        MaterialLocalizations.of(contexto).okButtonLabel;

    await tester.tap(find.text(aceptar));
    await tester.pumpAndSettle();

    await seleccionarOpcion(
      tester,
      find.byType(DropdownButtonFormField<int>).at(0),
      'Nivel 3',
    );

    await seleccionarOpcion(
      tester,
      find.byType(DropdownButtonFormField<int>).at(1),
      'Nivel 4',
    );

    final campoDescripcion = find.byType(TextFormField).last;

    await tester.ensureVisible(campoDescripcion);

    await tester.enterText(
      campoDescripcion,
      descripcion,
    );

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
  }

  Future<void> pulsarGuardar(WidgetTester tester) async {
    final boton = find.widgetWithText(
      FilledButton,
      'Guardar tarea',
    );

    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pump();
  }

  // ====================================================
  // RENDERIZACION Y VALIDACIONES
  // ====================================================

  group('Renderizacion y validaciones del formulario', () {
    testWidgets('WF-01 Renderiza el formulario correctamente',
            (tester) async {
          await montarFormulario(tester);

          expect(find.text('Nueva tarea'), findsOneWidget);
          expect(find.text('Título de la tarea'), findsOneWidget);
          expect(find.text('Materia'), findsOneWidget);
          expect(find.text('Fecha de entrega'), findsOneWidget);
          expect(find.text('Dificultad (1 a 5)'), findsOneWidget);
          expect(find.text('Importancia (1 a 5)'), findsOneWidget);
        });

    testWidgets('WF-02 Muestra aviso cuando no existen materias',
            (tester) async {
          await montarFormulario(
            tester,
            materias: const [],
          );

          expect(
            find.text(
              'Primero registra una materia para poder crear tareas.',
            ),
            findsOneWidget,
          );
        });

    testWidgets('WF-03 Deshabilita guardado sin materias',
            (tester) async {
          await montarFormulario(
            tester,
            materias: const [],
          );

          final finder = find.widgetWithText(
            FilledButton,
            'Guardar tarea',
          );

          await tester.ensureVisible(finder);

          final boton = tester.widget<FilledButton>(finder);

          expect(boton.onPressed, isNull);
          expect(repositorio.llamadasCrear, 0);
        });

    testWidgets('WF-04 Valida los campos obligatorios',
            (tester) async {
          await montarFormulario(tester);
          await pulsarGuardar(tester);
          await tester.pumpAndSettle();

          expect(
            find.text('Escribe un título para la tarea.'),
            findsOneWidget,
          );

          expect(
            find.text('Elige una materia.'),
            findsOneWidget,
          );

          expect(
            find.text('Elige la fecha de entrega.'),
            findsOneWidget,
          );

          expect(
            find.text('Elige una dificultad del 1 al 5.'),
            findsOneWidget,
          );

          expect(
            find.text('Elige una importancia del 1 al 5.'),
            findsOneWidget,
          );

          expect(repositorio.llamadasCrear, 0);
          expect(repositorioIA.llamadas, 0);
        });
    testWidgets('WF-05 Carga los datos al editar una tarea',
            (tester) async {
          final tarea = datos.crearTarea();

          await montarFormulario(
            tester,
            tareaInicial: tarea,
          );

          expect(find.text('Editar tarea'), findsOneWidget);

          final titulo = tester.widget<TextFormField>(
            find.byType(TextFormField).first,
          );

          expect(titulo.controller?.text, tarea.titulo);

          final materia = tester.widget<
              DropdownButtonFormField<Materia>>(
            find.byType(DropdownButtonFormField<Materia>),
          );

          expect(materia.initialValue, materiaPrueba);

          final dificultad = tester.widget<
              DropdownButtonFormField<int>>(
            find.byType(DropdownButtonFormField<int>).at(0),
          );

          final importancia = tester.widget<
              DropdownButtonFormField<int>>(
            find.byType(DropdownButtonFormField<int>).at(1),
          );

          expect(dificultad.initialValue, tarea.dificultad);
          expect(importancia.initialValue, tarea.importancia);
        });
  });

  // ====================================================
  // GUARDADO Y PROCESAMIENTO
  // ====================================================

  group('Guardado y procesamiento de tareas', () {
    testWidgets('WF-06 Guarda una tarea valida',
            (tester) async {
          await montarFormulario(tester);
          await llenarFormulario(tester);
          await pulsarGuardar(tester);

          await tester.pumpAndSettle();

          expect(repositorio.llamadasCrear, 1);
          expect(repositorioIA.llamadas, 1);

          final tarea = repositorio.tareas.single;

          expect(tarea.titulo, 'Desarrollo de API REST');
          expect(tarea.materiaId, materiaPrueba.id);
          expect(tarea.dificultad, 3);
          expect(tarea.importancia, 4);
          expect(tarea.analisisIA, datos.analisisNuevo);

          expect(find.byType(TareaFormPage), findsNothing);
        });

    testWidgets('WF-07 Muestra el procesamiento de IA',
            (tester) async {
          final completer = Completer<AnalisisTarea>();

          repositorioIA.pendiente = completer;

          await montarFormulario(tester);
          await llenarFormulario(tester);
          await pulsarGuardar(tester);

          await tester.pump();

          expect(provider.analizando, isTrue);
          expect(repositorio.llamadasCrear, 0);

          expect(
            find.text('Analizando...'),
            findsOneWidget,
          );

          completer.complete(datos.analisisNuevo);

          await tester.pumpAndSettle();

          expect(provider.analizando, isFalse);
          expect(repositorio.llamadasCrear, 1);
        });

    testWidgets('WF-08 Muestra el indicador de almacenamiento',
            (tester) async {
          final completer = Completer<void>();

          await montarFormulario(
            tester,
            onGuardar: (_) => completer.future,
          );

          await llenarFormulario(tester);
          await pulsarGuardar(tester);
          await tester.pump();

          expect(
            find.text('Guardando...'),
            findsOneWidget,
          );

          expect(provider.analizando, isFalse);

          completer.complete();

          await tester.pumpAndSettle();

          expect(find.byType(TareaFormPage), findsNothing);
        });

    testWidgets('WF-09 Evita guardados duplicados',
            (tester) async {
          final completer = Completer<void>();
          int llamadas = 0;

          await montarFormulario(
            tester,
            onGuardar: (_) {
              llamadas++;
              return completer.future;
            },
          );

          await llenarFormulario(tester);
          await pulsarGuardar(tester);
          await tester.pump();

          final finder = find.widgetWithText(
            FilledButton,
            'Guardando...',
          );

          await tester.ensureVisible(finder);

          final boton = tester.widget<FilledButton>(finder);

          expect(boton.onPressed, isNull);

          await tester.tap(finder);
          await tester.pump();

          expect(llamadas, 1);

          completer.complete();

          await tester.pumpAndSettle();
        });

    testWidgets('WF-10 Muestra error si falla el almacenamiento',
            (tester) async {
          await montarFormulario(
            tester,
            onGuardar: (_) async {
              throw Exception('Error de almacenamiento');
            },
          );

          await llenarFormulario(tester);
          await pulsarGuardar(tester);
          await tester.pumpAndSettle();

          final mensaje = find.text(
            'No se pudo guardar la tarea. '
                'Revisa tu conexión e intenta de nuevo.',
          );

          await tester.scrollUntilVisible(
            mensaje,
            100,
            scrollable: find.byType(Scrollable).first,
          );

          expect(mensaje, findsOneWidget);
          expect(find.byType(TareaFormPage), findsOneWidget);

          final boton = tester.widget<FilledButton>(
            find.widgetWithText(
              FilledButton,
              'Guardar tarea',
            ),
          );

          expect(boton.onPressed, isNotNull);
        });

    testWidgets('WF-11 Guarda la tarea aunque falle la IA',
            (tester) async {
          repositorioIA.error = const IATimeoutException();

          await montarFormulario(tester);
          await llenarFormulario(tester);
          await pulsarGuardar(tester);

          await tester.pumpAndSettle();

          expect(repositorioIA.llamadas, 1);
          expect(repositorio.llamadasCrear, 1);
          expect(repositorio.tareas.single.analisisIA, isNull);

          expect(
            provider.ultimoErrorIA,
            isA<IATimeoutException>(),
          );

          expect(find.byType(TareaFormPage), findsNothing);
        });
  });
}
