
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flow_academic/features/academic/domain/entities/analisis_tarea.dart';
import 'package:flow_academic/features/ prioritization/domain/entities/tarea_priorizada.dart';
import 'package:flow_academic/features/ prioritization/presentation/widgets/tarea_priorizada_card.dart';

import '../academic/tareas_provider_test.dart' as datos;

// ======================================================
// DATOS DE PRUEBA
// ======================================================

TareaPriorizada crearItem({
  int posicion = 1,
  String descripcion = 'Implementar autenticacion JWT',
  AnalisisTarea? analisis,
}) {
  return TareaPriorizada(
    tarea: datos.crearTarea(
      descripcion: descripcion,
      analisis: analisis,
    ),
    nombreMateria: 'Ingenieria de Software',
    posicion: posicion,
    puntaje: 0.75,
    factores: FactoresPrioridad(
      diasRestantes: 3,
      urgencia: 0.8,
      importancia: 0.8,
      dificultad: 0.6,
      rendimientoBajo: 0.3,
      factorIA: analisis != null ? 0.7 : null,
    ),
    aportes: const {
      'Fecha de entrega': 0.30,
      'Importancia': 0.20,
      'Dificultad': 0.15,
      'Rendimiento en la materia': 0.10,
    },
  );
}

// ======================================================
// PRUEBAS
// ======================================================

void main() {
  // ====================================================
  // FUNCIONES AUXILIARES
  // ====================================================

  Future<void> montarTarjeta(
      WidgetTester tester, {
        TareaPriorizada? item,
        bool regenerando = false,
        int segundosEsperaIA = 0,
        bool servidorOcupadoIA = false,
        VoidCallback? onCompletar,
        VoidCallback? onEditar,
        VoidCallback? onEliminar,
        VoidCallback? onRegenerar,
      }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1080, 1920);

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: TareaPriorizadaCard(
              item: item ?? crearItem(),
              onVerRecursos: () {},
              onCompletar: onCompletar ?? () {},
              onEditar: onEditar ?? () {},
              onEliminar: onEliminar ?? () {},
              onRegenerar: onRegenerar ?? () {},
              regenerando: regenerando,
              segundosEsperaIA: segundosEsperaIA,
              servidorOcupadoIA: servidorOcupadoIA,
            ),
          ),
        ),
      ),
    );

    // No utilizar pumpAndSettle cuando existe
    // un indicador de progreso indeterminado.
    if (regenerando) {
      await tester.pump();
    } else {
      await tester.pumpAndSettle();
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

  Future<void> abrirMenu(WidgetTester tester) async {
    await tester.tap(
      find.byTooltip('Más opciones'),
    );

    await tester.pumpAndSettle();
  }

  // ====================================================
  // INFORMACION Y ANALISIS
  // ====================================================

  group('Informacion y analisis de la tarjeta', () {
    testWidgets('WC-01 Muestra la informacion basica',
            (tester) async {
          await montarTarjeta(tester);

          expect(
            find.text('Desarrollo de API REST'),
            findsOneWidget,
          );

          expect(
            find.text('Ingenieria de Software'),
            findsOneWidget,
          );

          expect(
            find.text('· vence en 3 días'),
            findsOneWidget,
          );

          expect(
            find.text('Dificultad 3/5 · Importancia 4/5'),
            findsOneWidget,
          );

          expect(find.text('01'), findsOneWidget);
        });

    testWidgets('WC-02 Muestra la etiqueta de primera prioridad',
            (tester) async {
          await montarTarjeta(
            tester,
            item: crearItem(posicion: 1),
          );

          expect(
            find.text('TU SIGUIENTE PRIORIDAD'),
            findsOneWidget,
          );

          await montarTarjeta(
            tester,
            item: crearItem(posicion: 2),
          );

          expect(
            find.text('TU SIGUIENTE PRIORIDAD'),
            findsNothing,
          );
        });
    testWidgets('WC-03 Muestra el analisis de IA',
            (tester) async {
          await montarTarjeta(
            tester,
            item: crearItem(
              analisis: datos.analisisNuevo,
            ),
          );

          expect(
            find.text('Análisis de inteligencia artificial'),
            findsOneWidget,
          );

          expect(find.text('Complejidad'), findsOneWidget);
          expect(find.text('Esfuerzo'), findsOneWidget);
          expect(find.text('Tiempo estimado'), findsOneWidget);

          expect(find.text('4/5'), findsOneWidget);
          expect(find.text('5/5'), findsOneWidget);
          expect(find.text('4 h'), findsOneWidget);
        });

    testWidgets('WC-04 Muestra el estado sin analisis',
            (tester) async {
          await montarTarjeta(tester);

          expect(
            find.text('Análisis de IA no disponible'),
            findsOneWidget,
          );

          expect(
            find.text('Generar análisis de IA'),
            findsOneWidget,
          );

          expect(
            find.text('Análisis de inteligencia artificial'),
            findsNothing,
          );
        });

    testWidgets('WC-05 Expande los detalles del analisis',
            (tester) async {
          await montarTarjeta(
            tester,
            item: crearItem(
              analisis: datos.analisisNuevo,
            ),
          );

          await pulsarTexto(
            tester,
            'Ver detalles del análisis',
          );

          expect(
            find.text('Temas identificados'),
            findsOneWidget,
          );

          expect(find.text('API REST'), findsOneWidget);
          expect(find.text('JWT'), findsOneWidget);

          expect(
            find.text('Requiere investigación'),
            findsOneWidget,
          );

          expect(
            find.text('Requiere práctica'),
            findsOneWidget,
          );

          expect(
            find.text('Justificación del análisis'),
            findsOneWidget,
          );

          expect(
            find.text(datos.analisisNuevo.justificacion),
            findsOneWidget,
          );
        });

    testWidgets('WC-06 Formatea correctamente el tiempo',
            (tester) async {
          const casos = {
            45: '45 min',
            120: '2 h',
            150: '2 h 30 min',
          };

          for (final caso in casos.entries) {
            final analisis = AnalisisTarea(
              complejidad: 3,
              esfuerzo: 3,
              tiempoEstimadoMinutos: caso.key,
              temas: const ['Programacion'],
              requiereInvestigacion: false,
              requierePractica: true,
              justificacion: 'Analisis de prueba.',
            );

            await montarTarjeta(
              tester,
              item: crearItem(analisis: analisis),
            );

            expect(
              find.text(caso.value),
              findsOneWidget,
            );
          }
        });
  });

  // ====================================================
  // GENERACION Y REGENERACION
  // ====================================================

  group('Generacion y regeneracion de IA', () {
    testWidgets('WC-07 Ejecuta la generacion de analisis',
            (tester) async {
          int llamadas = 0;

          await montarTarjeta(
            tester,
            onRegenerar: () => llamadas++,
          );

          await pulsarTexto(
            tester,
            'Generar análisis de IA',
          );

          expect(llamadas, 1);
        });

    testWidgets('WC-08 Ejecuta la regeneracion de analisis',
            (tester) async {
          int llamadas = 0;

          await montarTarjeta(
            tester,
            item: crearItem(
              analisis: datos.analisisOriginal,
            ),
            onRegenerar: () => llamadas++,
          );

          await pulsarTexto(
            tester,
            'Regenerar análisis',
          );

          expect(llamadas, 1);
        });

    testWidgets('WC-09 Bloquea IA si no hay descripcion',
            (tester) async {
          int llamadas = 0;

          await montarTarjeta(
            tester,
            item: crearItem(descripcion: '   '),
            onRegenerar: () => llamadas++,
          );

          expect(
            find.text(
              'Agrega una descripción a la tarea '
                  'para generar un análisis de IA.',
            ),
            findsOneWidget,
          );

          final finder = find.widgetWithText(
            FilledButton,
            'Generar análisis de IA',
          );

          final boton = tester.widget<FilledButton>(finder);

          expect(boton.onPressed, isNull);

          await tester.tap(finder);
          await tester.pump();

          expect(llamadas, 0);

          await abrirMenu(tester);

          final opcion = tester.widget<PopupMenuItem<String>>(
            find.widgetWithText(
              PopupMenuItem<String>,
              'Generar análisis de IA',
            ),
          );

          expect(opcion.enabled, isFalse);
        });

    testWidgets('WC-10 Muestra el procesamiento de IA',
            (tester) async {
          await montarTarjeta(
            tester,
            regenerando: true,
          );

          expect(
            find.text('Analizando tarea...'),
            findsOneWidget,
          );

          expect(
            find.byType(LinearProgressIndicator),
            findsOneWidget,
          );

          expect(
            find.text('Generar análisis de IA'),
            findsNothing,
          );

          final completar = tester.widget<TextButton>(
            find.widgetWithText(
              TextButton,
              'Completar',
            ),
          );

          expect(completar.onPressed, isNull);

          final menu = tester.widget<PopupMenuButton<String>>(
            find.byType(PopupMenuButton<String>),
          );

          expect(menu.enabled, isFalse);

          // Comprobar tambien la regeneracion de
          // una tarea que ya contiene un analisis.
          await montarTarjeta(
            tester,
            item: crearItem(
              analisis: datos.analisisOriginal,
            ),
            regenerando: true,
          );

          expect(
            find.text('Regenerando análisis de IA...'),
            findsOneWidget,
          );

          expect(
            find.byType(LinearProgressIndicator),
            findsOneWidget,
          );

          expect(
            find.text('Regenerar análisis'),
            findsNothing,
          );
        });
  });

  // ====================================================
  // BLOQUEOS TEMPORALES
  // ====================================================

  group('Bloqueos temporales de inteligencia artificial', () {
    testWidgets('WC-11 Bloquea por limite de solicitudes',
            (tester) async {
          await montarTarjeta(
            tester,
            segundosEsperaIA: 60,
          );

          expect(
            find.text('Límite de solicitudes alcanzado'),
            findsOneWidget,
          );

          expect(
            find.text(
              'Podrás solicitar otro análisis en 60 segundos.',
            ),
            findsOneWidget,
          );

          final boton = tester.widget<FilledButton>(
            find.widgetWithText(
              FilledButton,
              'Reintentar en 60 s',
            ),
          );

          expect(boton.onPressed, isNull);

          await abrirMenu(tester);

          final opcion = tester.widget<PopupMenuItem<String>>(
            find.widgetWithText(
              PopupMenuItem<String>,
              'Generar análisis de IA',
            ),
          );

          expect(opcion.enabled, isFalse);
        });

    testWidgets('WC-12 Bloquea por servidor ocupado',
            (tester) async {
          await montarTarjeta(
            tester,
            item: crearItem(
              analisis: datos.analisisOriginal,
            ),
            segundosEsperaIA: 5,
            servidorOcupadoIA: true,
          );

          expect(
            find.text('Servidor temporalmente ocupado'),
            findsOneWidget,
          );

          expect(
            find.text(
              'Hay demasiados análisis en curso. '
                  'Intenta nuevamente en 5 segundos.',
            ),
            findsOneWidget,
          );

          final boton = tester.widget<TextButton>(
            find.widgetWithText(
              TextButton,
              'Reintentar en 5 s',
            ),
          );

          expect(boton.onPressed, isNull);

          expect(
            find.text('Análisis de inteligencia artificial'),
            findsOneWidget,
          );
        });

    testWidgets('WC-13 Actualiza visualmente la cuenta regresiva',
            (tester) async {
          await montarTarjeta(
            tester,
            segundosEsperaIA: 3,
          );

          expect(
            find.text('Reintentar en 3 s'),
            findsOneWidget,
          );

          await montarTarjeta(
            tester,
            segundosEsperaIA: 2,
          );

          expect(
            find.text('Reintentar en 3 s'),
            findsNothing,
          );

          expect(
            find.text('Reintentar en 2 s'),
            findsOneWidget,
          );

          await montarTarjeta(
            tester,
            segundosEsperaIA: 1,
          );

          expect(
            find.text('Reintentar en 1 s'),
            findsOneWidget,
          );

          await montarTarjeta(
            tester,
            segundosEsperaIA: 0,
          );

          expect(
            find.text('Límite de solicitudes alcanzado'),
            findsNothing,
          );

          final boton = tester.widget<FilledButton>(
            find.widgetWithText(
              FilledButton,
              'Generar análisis de IA',
            ),
          );

          expect(boton.onPressed, isNotNull);
        });
  });

  // ====================================================
  // EXPLICACION DE PRIORIZACION
  // ====================================================

  group('Explicacion del orden de prioridades', () {
    testWidgets('WC-14 Explica la priorizacion tradicional',
            (tester) async {
          await montarTarjeta(tester);

          await pulsarTexto(
            tester,
            '¿Por qué este orden?',
          );

          expect(
            find.text(
              'Orden calculado mediante la regla tradicional '
                  'de priorización.',
            ),
            findsOneWidget,
          );

          expect(
            find.text('Puntaje de prioridad: 75.0/100'),
            findsOneWidget,
          );

          expect(
            find.text('Fecha de entrega'),
            findsOneWidget,
          );

          expect(
            find.text('Rendimiento en la materia'),
            findsOneWidget,
          );

          expect(
            find.text('Promedio 70 de 100'),
            findsOneWidget,
          );
        });

    testWidgets('WC-15 Explica la priorizacion hibrida',
            (tester) async {
          await montarTarjeta(
            tester,
            item: crearItem(
              analisis: datos.analisisNuevo,
            ),
          );

          await pulsarTexto(
            tester,
            '¿Por qué este orden?',
          );

          expect(
            find.text(
              'Orden calculado mediante una regla híbrida '
                  'que combina factores académicos y análisis de IA.',
            ),
            findsOneWidget,
          );

          expect(
            find.text(
              'Los pesos de priorización son provisionales.',
            ),
            findsOneWidget,
          );
        });
  });

  // ====================================================
  // ACCIONES DE LA TARJETA
  // ====================================================

  group('Acciones de la tarjeta de tareas', () {
    testWidgets('WC-16 Ejecuta la accion editar',
            (tester) async {
          int llamadas = 0;

          await montarTarjeta(
            tester,
            onEditar: () => llamadas++,
          );

          await abrirMenu(tester);
          await pulsarTexto(tester, 'Editar');

          expect(llamadas, 1);
        });

    testWidgets('WC-17 Ejecuta la accion eliminar',
            (tester) async {
          int llamadas = 0;

          await montarTarjeta(
            tester,
            onEliminar: () => llamadas++,
          );

          await abrirMenu(tester);
          await pulsarTexto(tester, 'Eliminar');

          expect(llamadas, 1);
        });

    testWidgets('WC-18 Ejecuta la accion completar',
            (tester) async {
          int llamadas = 0;

          await montarTarjeta(
            tester,
            onCompletar: () => llamadas++,
          );

          await pulsarTexto(
            tester,
            'Completar',
          );

          expect(llamadas, 1);
        });
  });
}
