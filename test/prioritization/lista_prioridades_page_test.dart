
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/features/academic/domain/entities/materia.dart';
import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/domain/repositories/materia_repository.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';

import 'package:flow_academic/features/ prioritization/domain/exceptions/ia_exception.dart';
import 'package:flow_academic/features/ prioritization/presentation/providers/prioridades_provider.dart';
import 'package:flow_academic/features/ prioritization/presentation/pages/lista_prioridades_page.dart';
import 'package:flow_academic/features/ prioritization/presentation/widgets/tarea_priorizada_card.dart';

import '../academic/tareas_provider_test.dart' as datos;

// ======================================================
// REPOSITORIO SIMULADO DE MATERIAS
// ======================================================

class FakeMateriaRepository implements MateriaRepository {
  final controlador =
  StreamController<List<Materia>>.broadcast();

  final List<Materia> materias = [];

  void emitir() {
    controlador.add(List<Materia>.from(materias));
  }

  @override
  Stream<List<Materia>> observarMaterias(String usuarioId) {
    return controlador.stream;
  }

  @override
  Future<void> crear(
      String usuarioId,
      Materia materia,
      ) async {
    materias.add(materia);
    emitir();
  }

  @override
  Future<void> actualizar(
      String usuarioId,
      Materia materia,
      ) async {
    final indice = materias.indexWhere(
          (m) => m.id == materia.id,
    );

    if (indice != -1) {
      materias[indice] = materia;
    }

    emitir();
  }

  @override
  Future<void> eliminar(
      String usuarioId,
      String materiaId,
      ) async {
    materias.removeWhere((m) => m.id == materiaId);
    emitir();
  }

  Future<void> cerrar() async {
    await controlador.close();
  }
}

// ======================================================
// REPOSITORIO DE TAREAS CON ERRORES CONFIGURABLES
// ======================================================

class FakeTareaRepositoryPantalla
    extends datos.FakeTareaRepository {

  Object? errorCompletar;
  Object? errorActualizar;

  @override
  Future<void> marcarCompletada(
      String usuarioId,
      String tareaId,
      ) async {
    if (errorCompletar != null) {
      throw errorCompletar!;
    }

    await super.marcarCompletada(
      usuarioId,
      tareaId,
    );
  }

  @override
  Future<void> actualizar(
      String usuarioId,
      Tarea tarea,
      ) async {
    if (errorActualizar != null) {
      throw errorActualizar!;
    }

    await super.actualizar(usuarioId, tarea);
  }
}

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
  late FakeTareaRepositoryPantalla repositorioTareas;
  late FakeMateriaRepository repositorioMaterias;
  late datos.FakeAnalisisTareaRepository repositorioIA;

  late TareasProvider tareasProvider;
  late PrioridadesProvider prioridadesProvider;

  setUp(() {
    repositorioTareas = FakeTareaRepositoryPantalla();

    repositorioMaterias = FakeMateriaRepository();

    repositorioIA = datos.FakeAnalisisTareaRepository()
      ..resultado = datos.analisisNuevo;

    tareasProvider = TareasProvider(
      repositorio: repositorioTareas,
      usuarioId: 'usuario-prueba',
      analisisRepositorio: repositorioIA,
      obtenerNombreMateria: (_) => materiaPrueba.nombre,
    );

    prioridadesProvider = PrioridadesProvider(
      tareaRepositorio: repositorioTareas,
      materiaRepositorio: repositorioMaterias,
      usuarioId: 'usuario-prueba',
    );
  });

  tearDown(() async {
    prioridadesProvider.dispose();
    tareasProvider.dispose();

    await repositorioTareas.cerrar();
    await repositorioMaterias.cerrar();
  });

  // ====================================================
  // FUNCIONES AUXILIARES
  // ====================================================

  Future<void> montarPantalla(
      WidgetTester tester, {
        List<Tarea> tareas = const [],
        bool emitirDatos = true,
        VoidCallback? onNuevaTarea,
        VoidCallback? onNuevaMateria,
        void Function(Tarea)? onEditar,
        void Function(Tarea)? onVerRecomendaciones,
      }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1080, 1920);

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TareasProvider>.value(
            value: tareasProvider,
          ),
          ChangeNotifierProvider<PrioridadesProvider>.value(
            value: prioridadesProvider,
          ),
        ],
        child: MaterialApp(
          home: ListaPrioridadesPage(
            onNuevaTarea: onNuevaTarea ?? () {},
            onNuevaMateria: () {},
            onEditar: onEditar ?? (_) {},
            onVerRecomendaciones: onVerRecomendaciones ?? (_) {},
          ),
        ),
      ),
    );

    if (emitirDatos) {
      repositorioMaterias.materias.add(materiaPrueba);
      repositorioTareas.tareas.addAll(tareas);

      repositorioMaterias.emitir();
      repositorioTareas.emitir();

      await tester.pumpAndSettle();
    } else {
      // El indicador de carga permanece animado.
      await tester.pump();
    }
  }

  Future<void> pulsarTexto(
      WidgetTester tester,
      String texto,
      ) async {
    final finder = find.text(texto);

    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> abrirMenu(
      WidgetTester tester,
      ) async {
    await tester.tap(
      find.byTooltip('Más opciones').first,
    );

    await tester.pumpAndSettle();
  }

  Future<void> solicitarEliminacion(
      WidgetTester tester,
      ) async {
    await abrirMenu(tester);

    await pulsarTexto(tester, 'Eliminar');

    expect(
      find.byType(AlertDialog),
      findsOneWidget,
    );
  }

  // ====================================================
  // ESTADOS DE LA PANTALLA
  // ====================================================

  group('Estados de la lista de prioridades', () {
    testWidgets('WL-01 Muestra el estado de carga',
            (tester) async {
          await montarPantalla(
            tester,
            emitirDatos: false,
          );

          expect(prioridadesProvider.cargando, isTrue);

          expect(
            find.byType(CircularProgressIndicator),
            findsOneWidget,
          );

          expect(
            find.byType(TareaPriorizadaCard),
            findsNothing,
          );
        });

    testWidgets(
      'WL-02 Muestra el estado sin tareas',
          (tester) async {
        await montarPantalla(tester);

        expect(prioridadesProvider.cargando, isFalse);
        expect(prioridadesProvider.prioridades, isEmpty);

        expect(
          find.text('Un espacio para empezar.'),
          findsOneWidget,
        );

        expect(
          find.text('No tienes tareas pendientes.'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Cuando estés listo, utiliza el botón Crear '
                'para organizar tus responsabilidades.',
          ),
          findsOneWidget,
        );

        expect(
          find.text('Crear'),
          findsOneWidget,
        );

        expect(
          find.byType(FloatingActionButton),
          findsOneWidget,
        );
      },
    );
    testWidgets('WL-03 Muestra errores de carga',
            (tester) async {
          await montarPantalla(
            tester,
            emitirDatos: false,
          );

          repositorioTareas.controlador.addError(
            Exception('Error de conexion simulado'),
          );

          await tester.pumpAndSettle();

          expect(prioridadesProvider.cargando, isFalse);

          expect(
            find.text(
              'No se pudieron cargar tus tareas. '
                  'Revisa tu conexión.',
            ),
            findsOneWidget,
          );
        });

    testWidgets('WL-04 Renderiza las tareas pendientes',
            (tester) async {
          await montarPantalla(
            tester,
            tareas: [
              datos.crearTarea(
                id: 'tarea-1',
                titulo: 'Desarrollo de API REST',
              ),
              datos.crearTarea(
                id: 'tarea-2',
                titulo: 'Estudiar bases de datos',
              ),
              datos.crearTarea(
                id: 'tarea-3',
                titulo: 'Tarea completada',
              ).copyWith(
                estado: EstadoTarea.completada,
              ),
            ],
          );

          expect(
            find.byType(TareaPriorizadaCard),
            findsNWidgets(2),
          );

          expect(
            find.text('Desarrollo de API REST'),
            findsOneWidget,
          );

          expect(
            find.text('Estudiar bases de datos'),
            findsOneWidget,
          );

          expect(
            find.text('Tarea completada'),
            findsNothing,
          );

          expect(
            find.text('Atender primero'),
            findsOneWidget,
          );

          expect(
            prioridadesProvider.prioridades.length,
            2,
          );
        });

    testWidgets(
      'WL-05 Ejecuta la accion nueva tarea',
          (tester) async {
        int llamadas = 0;

        await montarPantalla(
          tester,
          onNuevaTarea: () => llamadas++,
        );

        await tester.tap(find.text('Crear'));
        await tester.pumpAndSettle();

        expect(
          find.text('Nueva tarea'),
          findsOneWidget,
        );

        await tester.tap(find.text('Nueva tarea'));
        await tester.pumpAndSettle();

        expect(llamadas, 1);
      },
    );
  });

  // ====================================================
  // REGENERACION DE INTELIGENCIA ARTIFICIAL
  // ====================================================

  group('Regeneracion de analisis desde la pantalla', () {
    testWidgets('WL-06 Regenera correctamente el analisis',
            (tester) async {
          await montarPantalla(
            tester,
            tareas: [
              datos.crearTarea(
                analisis: datos.analisisOriginal,
              ),
            ],
          );

          await pulsarTexto(
            tester,
            'Regenerar análisis',
          );

          expect(repositorioIA.llamadas, 1);

          expect(
            repositorioTareas.llamadasActualizar,
            1,
          );

          expect(
            repositorioTareas.tareas.single.analisisIA,
            datos.analisisNuevo,
          );

          expect(
            find.text(
              'Análisis de IA actualizado correctamente.',
            ),
            findsOneWidget,
          );
        });

    testWidgets('WL-07 Muestra errores controlados de IA',
            (tester) async {
          const error = IATimeoutException();

          repositorioIA.error = error;

          await montarPantalla(
            tester,
            tareas: [
              datos.crearTarea(
                analisis: datos.analisisOriginal,
              ),
            ],
          );

          await pulsarTexto(
            tester,
            'Regenerar análisis',
          );

          expect(
            find.text(error.mensaje),
            findsOneWidget,
          );

          expect(repositorioIA.llamadas, 1);

          expect(
            repositorioTareas.llamadasActualizar,
            0,
          );

          expect(
            repositorioTareas.tareas.single.analisisIA,
            datos.analisisOriginal,
          );
        });

    testWidgets('WL-08 Gestiona errores inesperados',
            (tester) async {
          repositorioTareas.errorActualizar =
              StateError('Error de almacenamiento simulado');

          await montarPantalla(
            tester,
            tareas: [
              datos.crearTarea(
                analisis: datos.analisisOriginal,
              ),
            ],
          );

          await pulsarTexto(
            tester,
            'Regenerar análisis',
          );

          expect(
            find.text(
              'No se pudo actualizar el análisis de IA. '
                  'Intenta nuevamente.',
            ),
            findsOneWidget,
          );

          expect(repositorioIA.llamadas, 1);

          expect(
            repositorioTareas.tareas.single.analisisIA,
            datos.analisisOriginal,
          );
        });
  });

  // ====================================================
  // ELIMINACION DE TAREAS
  // ====================================================

  group('Eliminacion de tareas desde la pantalla', () {
    testWidgets('WL-09 Confirma y elimina una tarea',
            (tester) async {
          final tarea = datos.crearTarea();

          await montarPantalla(
            tester,
            tareas: [tarea],
          );

          await solicitarEliminacion(tester);

          expect(
            find.text('Eliminar tarea'),
            findsOneWidget,
          );

          expect(
            find.text('¿Deseas eliminar "${tarea.titulo}"?'),
            findsOneWidget,
          );

          final confirmar = find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Eliminar'),
          );

          await tester.tap(confirmar);
          await tester.pumpAndSettle();

          expect(
            repositorioTareas.llamadasEliminar,
            1,
          );

          expect(repositorioTareas.tareas, isEmpty);

          expect(
            find.byType(TareaPriorizadaCard),
            findsNothing,
          );

          expect(
            find.text('No tienes tareas pendientes.'),
            findsOneWidget,
          );
        });

    testWidgets('WL-10 Cancela la eliminacion',
            (tester) async {
          await montarPantalla(
            tester,
            tareas: [datos.crearTarea()],
          );

          await solicitarEliminacion(tester);

          await pulsarTexto(
            tester,
            'Cancelar',
          );

          expect(
            repositorioTareas.llamadasEliminar,
            0,
          );

          expect(
            repositorioTareas.tareas.length,
            1,
          );

          expect(
            find.byType(AlertDialog),
            findsNothing,
          );

          expect(
            find.byType(TareaPriorizadaCard),
            findsOneWidget,
          );
        });
  });

  // ====================================================
  // FINALIZACION DE TAREAS
  // ====================================================
  group('Recursos recomendados desde la pantalla', () {
    testWidgets('WL-13 Solicita recursos de la tarea seleccionada',
            (tester) async {
          final tarea = datos.crearTarea();
          Tarea? seleccionada;

          await montarPantalla(
            tester,
            tareas: [tarea],
            onVerRecomendaciones: (t) => seleccionada = t,
          );

          await pulsarTexto(tester, 'Ver recursos');

          expect(seleccionada?.id, tarea.id);
        });
  });

  group('Finalizacion de tareas desde la pantalla', () {
    testWidgets('WL-11 Completa una tarea correctamente',
            (tester) async {
          final tarea = datos.crearTarea();

          await montarPantalla(
            tester,
            tareas: [tarea],
          );

          await pulsarTexto(
            tester,
            'Marcar como completada',
          );

          expect(
            repositorioTareas.llamadasCompletar,
            1,
          );

          expect(
            repositorioTareas.tareas.single.estado,
            EstadoTarea.completada,
          );

          expect(
            prioridadesProvider.prioridades,
            isEmpty,
          );

          expect(
            find.byType(TareaPriorizadaCard),
            findsNothing,
          );

          expect(
            find.text(
              'Tarea completada: "${tarea.titulo}".',
            ),
            findsOneWidget,
          );

          expect(
            find.text('No tienes tareas pendientes.'),
            findsOneWidget,
          );
        });

    testWidgets('WL-12 Gestiona errores al completar',
            (tester) async {
          repositorioTareas.errorCompletar =
              Exception('Error de almacenamiento simulado');

          await montarPantalla(
            tester,
            tareas: [datos.crearTarea()],
          );

          await pulsarTexto(
            tester,
            'Marcar como completada',
          );

          expect(
            find.text(
              'No se pudo completar la tarea. '
                  'Intenta de nuevo.',
            ),
            findsOneWidget,
          );

          expect(
            prioridadesProvider.prioridades.length,
            1,
          );

          expect(
            find.byType(TareaPriorizadaCard),
            findsOneWidget,
          );

          expect(
            repositorioTareas.llamadasCompletar,
            0,
          );
        });
    testWidgets(
      'WL-14 Ejecuta la accion nueva materia',
          (tester) async {
        int llamadas = 0;

        await montarPantalla(
          tester,
          onNuevaMateria: () => llamadas++,
        );

        await tester.tap(find.text('Crear'));
        await tester.pumpAndSettle();

        expect(
          find.text('Nueva materia'),
          findsOneWidget,
        );

        await tester.tap(find.text('Nueva materia'));
        await tester.pumpAndSettle();

        expect(llamadas, 1);
      },
    );
  });

}
