
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/domain/entities/analisis_tarea.dart';
import 'package:flow_academic/features/academic/domain/repositories/tarea_repository.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';

import 'package:flow_academic/features/ prioritization/domain/repositories/analisis_tarea_repository.dart';
import 'package:flow_academic/features/ prioritization/domain/exceptions/ia_exception.dart';
import 'package:flow_academic/features/ prioritization/domain/exceptions/rate_limit_exception.dart';

// ======================================================
// REPOSITORIO SIMULADO DE TAREAS
// ======================================================

class FakeTareaRepository implements TareaRepository {
  final controlador = StreamController<List<Tarea>>.broadcast();

  final List<Tarea> tareas = [];

  int llamadasCrear = 0;
  int llamadasActualizar = 0;
  int llamadasEliminar = 0;
  int llamadasCompletar = 0;

  void emitir() {
    controlador.add(List<Tarea>.from(tareas));
  }

  @override
  Stream<List<Tarea>> observarTareas(String usuarioId) {
    return controlador.stream;
  }

  @override
  Future<void> crear(String usuarioId, Tarea tarea) async {
    llamadasCrear++;
    tareas.add(tarea);
    emitir();
  }

  @override
  Future<void> actualizar(String usuarioId, Tarea tarea) async {
    llamadasActualizar++;

    final indice = tareas.indexWhere(
          (t) => t.id == tarea.id,
    );

    if (indice != -1) {
      tareas[indice] = tarea;
    }

    emitir();
  }

  @override
  Future<void> eliminar(String usuarioId, String tareaId) async {
    llamadasEliminar++;
    tareas.removeWhere((t) => t.id == tareaId);
    emitir();
  }

  @override
  Future<void> marcarCompletada(
      String usuarioId,
      String tareaId,
      ) async {
    llamadasCompletar++;

    final indice = tareas.indexWhere(
          (t) => t.id == tareaId,
    );

    if (indice != -1) {
      tareas[indice] = tareas[indice].copyWith(
        estado: EstadoTarea.completada,
      );
    }

    emitir();
  }

  Future<void> cerrar() async {
    await controlador.close();
  }
}

// ======================================================
// REPOSITORIO SIMULADO DE INTELIGENCIA ARTIFICIAL
// ======================================================

class FakeAnalisisTareaRepository
    implements AnalisisTareaRepository {

  int llamadas = 0;

  String? ultimoTitulo;
  String? ultimaDescripcion;
  String? ultimaMateria;

  AnalisisTarea? resultado;
  Object? error;

  Completer<AnalisisTarea>? pendiente;

  @override
  Future<AnalisisTarea> analizar({
    required String titulo,
    required String descripcion,
    required String materia,
  }) async {
    llamadas++;

    ultimoTitulo = titulo;
    ultimaDescripcion = descripcion;
    ultimaMateria = materia;

    if (error != null) {
      throw error!;
    }

    if (pendiente != null) {
      return pendiente!.future;
    }

    return resultado!;
  }
}

// ======================================================
// DATOS DE PRUEBA
// ======================================================

const analisisOriginal = AnalisisTarea(
  complejidad: 3,
  esfuerzo: 3,
  tiempoEstimadoMinutos: 120,
  temas: ['Programacion'],
  requiereInvestigacion: true,
  requierePractica: true,
  justificacion: 'Requiere conocimientos previos.',
);

const analisisNuevo = AnalisisTarea(
  complejidad: 4,
  esfuerzo: 5,
  tiempoEstimadoMinutos: 240,
  temas: ['API REST', 'JWT'],
  requiereInvestigacion: true,
  requierePractica: true,
  justificacion: 'Requiere implementar autenticacion.',
);

Tarea crearTarea({
  String id = 'tarea-1',
  String titulo = 'Desarrollo de API REST',
  String descripcion = 'Implementar autenticacion JWT',
  String materiaId = 'materia-1',
  int dificultad = 3,
  int importancia = 4,
  AnalisisTarea? analisis,
}) {
  return Tarea(
    id: id,
    materiaId: materiaId,
    titulo: titulo,
    descripcion: descripcion,
    fechaEntrega: DateTime(2030, 1, 20),
    dificultad: dificultad,
    importancia: importancia,
    analisisIA: analisis,
  );
}

// ======================================================
// PRUEBAS
// ======================================================

void main() {
  late FakeTareaRepository repositorio;
  late FakeAnalisisTareaRepository repositorioIA;
  late TareasProvider provider;

  bool eliminado = false;

  setUp(() {
    eliminado = false;

    repositorio = FakeTareaRepository();

    repositorioIA = FakeAnalisisTareaRepository()
      ..resultado = analisisNuevo;

    provider = TareasProvider(
      repositorio: repositorio,
      usuarioId: 'usuario-prueba',
      analisisRepositorio: repositorioIA,
      obtenerNombreMateria: (_) => 'Ingenieria de Software',
    );
  });

  tearDown(() async {
    if (!eliminado) {
      provider.dispose();
    }

    await repositorio.cerrar();
  });

  Future<void> cargarTarea(Tarea tarea) async {
    repositorio.tareas.add(tarea);
    repositorio.emitir();

    await Future<void>.delayed(Duration.zero);
  }

  // ====================================================
  // ESTADO INICIAL Y STREAM
  // ====================================================

  group('Estado inicial y carga de tareas', () {

    test('Inicialmente esta cargando', () {
      expect(provider.cargando, isTrue);
      expect(provider.tareas, isEmpty);
      expect(provider.error, isNull);
      expect(provider.analizando, isFalse);
      expect(provider.iaBloqueada, isFalse);
      expect(provider.segundosEsperaIA, 0);
    });

    test('Recibe las tareas del repositorio', () async {
      final tarea = crearTarea();

      await cargarTarea(tarea);

      expect(provider.cargando, isFalse);
      expect(provider.tareas.length, 1);
      expect(provider.tareas.first.id, tarea.id);
    });

    test('Gestiona errores del stream', () async {
      repositorio.controlador.addError(
        Exception('Error simulado'),
      );

      await Future<void>.delayed(Duration.zero);

      expect(provider.cargando, isFalse);
      expect(
        provider.error,
        'No se pudieron cargar las tareas.',
      );
    });
  });

  // ====================================================
  // CREACION DE TAREAS
  // ====================================================

  group('Creacion de tareas', () {

    test('Guarda una tarea con analisis IA', () async {
      await provider.crear(crearTarea());

      expect(repositorioIA.llamadas, 1);
      expect(repositorio.llamadasCrear, 1);
      expect(repositorio.tareas.single.analisisIA, analisisNuevo);
      expect(provider.ultimoErrorIA, isNull);
    });

    test('Envia correctamente los datos a la IA', () async {
      final tarea = crearTarea();

      await provider.crear(tarea);

      expect(repositorioIA.ultimoTitulo, tarea.titulo);
      expect(
        repositorioIA.ultimaDescripcion,
        tarea.descripcion,
      );
      expect(
        repositorioIA.ultimaMateria,
        'Ingenieria de Software',
      );
    });

    test('Guarda una tarea sin descripcion sin llamar a IA', () async {
      await provider.crear(
        crearTarea(descripcion: ''),
      );

      expect(repositorioIA.llamadas, 0);
      expect(repositorio.llamadasCrear, 1);
      expect(repositorio.tareas.single.analisisIA, isNull);
    });

    test('No analiza una descripcion con solo espacios', () async {
      await provider.crear(
        crearTarea(descripcion: '   '),
      );

      expect(repositorioIA.llamadas, 0);
      expect(repositorio.llamadasCrear, 1);
    });

    test('Guarda la tarea aunque falle la IA', () async {
      repositorioIA.error = const IATimeoutException();

      await provider.crear(crearTarea());

      expect(repositorio.llamadasCrear, 1);
      expect(repositorio.tareas.single.analisisIA, isNull);
      expect(provider.ultimoErrorIA, isA<IATimeoutException>());
      expect(provider.analizando, isFalse);
    });

    test('Gestiona errores inesperados de IA', () async {
      repositorioIA.error = StateError('Error simulado');

      await provider.crear(crearTarea());

      expect(repositorio.llamadasCrear, 1);
      expect(repositorio.tareas.single.analisisIA, isNull);

      expect(
        provider.ultimoErrorIA,
        isA<IADesconocidaException>(),
      );
    });

    test('Permite limpiar el ultimo error de IA', () async {
      repositorioIA.error = const IAConexionException();

      await provider.crear(crearTarea());

      expect(provider.ultimoErrorIA, isNotNull);

      provider.limpiarErrorIA();

      expect(provider.ultimoErrorIA, isNull);
    });

    test('Indica cuando el analisis esta en curso', () async {
      final completer = Completer<AnalisisTarea>();

      repositorioIA.pendiente = completer;

      final operacion = provider.crear(crearTarea());

      expect(provider.analizando, isTrue);
      expect(repositorio.llamadasCrear, 0);

      completer.complete(analisisNuevo);

      await operacion;

      expect(provider.analizando, isFalse);
      expect(repositorio.llamadasCrear, 1);
    });
  });

  // ====================================================
  // ACTUALIZACION DE TAREAS
  // ====================================================

  group('Actualizacion de tareas', () {

    test('Conserva el analisis si cambia la importancia', () async {
      await cargarTarea(
        crearTarea(analisis: analisisOriginal),
      );

      await provider.actualizar(
        crearTarea(importancia: 5),
      );

      expect(repositorioIA.llamadas, 0);
      expect(repositorio.llamadasActualizar, 1);

      expect(
        repositorio.tareas.single.analisisIA,
        analisisOriginal,
      );

      expect(repositorio.tareas.single.importancia, 5);
    });

    test('Conserva el analisis si cambia la dificultad', () async {
      await cargarTarea(
        crearTarea(analisis: analisisOriginal),
      );

      await provider.actualizar(
        crearTarea(dificultad: 5),
      );

      expect(repositorioIA.llamadas, 0);
      expect(
        repositorio.tareas.single.analisisIA,
        analisisOriginal,
      );
    });

    test('Genera un nuevo analisis si cambia el titulo', () async {
      await cargarTarea(
        crearTarea(analisis: analisisOriginal),
      );

      await provider.actualizar(
        crearTarea(titulo: 'Nuevo titulo'),
      );

      expect(repositorioIA.llamadas, 1);
      expect(repositorio.tareas.single.analisisIA, analisisNuevo);
    });

    test('Genera un nuevo analisis si cambia la descripcion', () async {
      await cargarTarea(
        crearTarea(analisis: analisisOriginal),
      );

      await provider.actualizar(
        crearTarea(descripcion: 'Nueva descripcion'),
      );

      expect(repositorioIA.llamadas, 1);
      expect(repositorio.tareas.single.analisisIA, analisisNuevo);
    });

    test('Genera un nuevo analisis si cambia la materia', () async {
      await cargarTarea(
        crearTarea(analisis: analisisOriginal),
      );

      await provider.actualizar(
        crearTarea(materiaId: 'materia-2'),
      );

      expect(repositorioIA.llamadas, 1);
      expect(repositorio.tareas.single.analisisIA, analisisNuevo);
    });

    test('Analiza una tarea que no tenia analisis previo', () async {
      await cargarTarea(crearTarea());

      await provider.actualizar(crearTarea());

      expect(repositorioIA.llamadas, 1);
      expect(repositorio.tareas.single.analisisIA, analisisNuevo);
    });

    test('Elimina el analisis anterior si cambia la descripcion y falla IA',
            () async {
          await cargarTarea(
            crearTarea(analisis: analisisOriginal),
          );

          repositorioIA.error = const IATimeoutException();

          await provider.actualizar(
            crearTarea(descripcion: 'Descripcion modificada'),
          );

          expect(repositorio.llamadasActualizar, 1);
          expect(repositorio.tareas.single.analisisIA, isNull);
        });
  });

  // ====================================================
  // REGENERACION DE ANALISIS
  // ====================================================

  group('Regeneracion de analisis', () {

    test('Regenera correctamente un analisis', () async {
      final tarea = crearTarea(analisis: analisisOriginal);

      await cargarTarea(tarea);

      await provider.regenerarAnalisis(tarea);

      expect(repositorioIA.llamadas, 1);
      expect(repositorio.llamadasActualizar, 1);
      expect(repositorio.tareas.single.analisisIA, analisisNuevo);
      expect(provider.estaRegenerando(tarea.id), isFalse);
    });

    test('Conserva el analisis anterior si falla la regeneracion', () async {
      final tarea = crearTarea(analisis: analisisOriginal);

      await cargarTarea(tarea);

      repositorioIA.error = const IATimeoutException();

      await expectLater(
        provider.regenerarAnalisis(tarea),
        throwsA(isA<IATimeoutException>()),
      );

      expect(repositorio.llamadasActualizar, 0);

      expect(
        repositorio.tareas.single.analisisIA,
        analisisOriginal,
      );

      expect(provider.estaRegenerando(tarea.id), isFalse);
    });

    test('Rechaza la regeneracion sin descripcion', () async {
      final tarea = crearTarea(descripcion: '');

      await expectLater(
        provider.regenerarAnalisis(tarea),
        throwsA(isA<IADatosInvalidosException>()),
      );

      expect(repositorioIA.llamadas, 0);
      expect(repositorio.llamadasActualizar, 0);
    });

    test('Evita regeneraciones duplicadas de la misma tarea', () async {
      final tarea = crearTarea();

      await cargarTarea(tarea);

      final completer = Completer<AnalisisTarea>();

      repositorioIA.pendiente = completer;

      final primera = provider.regenerarAnalisis(tarea);

      expect(provider.estaRegenerando(tarea.id), isTrue);

      await provider.regenerarAnalisis(tarea);

      expect(repositorioIA.llamadas, 1);

      completer.complete(analisisNuevo);

      await primera;

      expect(repositorio.llamadasActualizar, 1);
      expect(provider.estaRegenerando(tarea.id), isFalse);
    });
  });

  // ====================================================
  // RATE LIMIT Y CONCURRENCIA
  // ====================================================

  group('Bloqueos temporales de IA', () {

    test('Activa el bloqueo cuando recibe Rate Limit', () async {
      repositorioIA.error = const RateLimitException(
        segundosEspera: 60,
      );

      await provider.crear(crearTarea());

      expect(provider.iaBloqueada, isTrue);
      expect(provider.segundosEsperaIA, greaterThan(0));
      expect(provider.servidorOcupadoIA, isFalse);
      expect(provider.motivoBloqueoIA, isA<RateLimitException>());
      expect(repositorio.llamadasCrear, 1);
    });

    test('Activa el bloqueo cuando el servidor esta ocupado', () async {
      repositorioIA.error = const IAServidorOcupadoException(
        segundosEspera: 5,
      );

      await provider.crear(crearTarea());

      expect(provider.iaBloqueada, isTrue);
      expect(provider.servidorOcupadoIA, isTrue);

      expect(
        provider.motivoBloqueoIA,
        isA<IAServidorOcupadoException>(),
      );
    });

    test('No envia solicitudes de IA durante un bloqueo', () async {
      repositorioIA.error = const RateLimitException(
        segundosEspera: 60,
      );

      await provider.crear(crearTarea());

      repositorioIA.error = null;

      await provider.crear(
        crearTarea(id: 'tarea-2'),
      );

      expect(repositorioIA.llamadas, 1);
      expect(repositorio.llamadasCrear, 2);
      expect(repositorio.tareas.last.analisisIA, isNull);
    });

    test('Rechaza regeneraciones durante Rate Limit', () async {
      repositorioIA.error = const RateLimitException(
        segundosEspera: 60,
      );

      final tarea = crearTarea();

      await provider.crear(tarea);

      await expectLater(
        provider.regenerarAnalisis(tarea),
        throwsA(isA<RateLimitException>()),
      );

      expect(repositorioIA.llamadas, 1);
    });

    test('Rechaza regeneraciones si el servidor sigue ocupado', () async {
      repositorioIA.error = const IAServidorOcupadoException(
        segundosEspera: 5,
      );

      final tarea = crearTarea();

      await provider.crear(tarea);

      await expectLater(
        provider.regenerarAnalisis(tarea),
        throwsA(isA<IAServidorOcupadoException>()),
      );

      expect(repositorioIA.llamadas, 1);
    });

    test('Activa el bloqueo desde una regeneracion fallida', () async {
      final tarea = crearTarea(analisis: analisisOriginal);

      await cargarTarea(tarea);

      repositorioIA.error = const RateLimitException(
        segundosEspera: 60,
      );

      await expectLater(
        provider.regenerarAnalisis(tarea),
        throwsA(isA<RateLimitException>()),
      );

      expect(provider.iaBloqueada, isTrue);
      expect(repositorio.llamadasActualizar, 0);
      expect(provider.estaRegenerando(tarea.id), isFalse);
    });

    test('El bloqueo termina y permite analizar nuevamente', () async {
      repositorioIA.error = const RateLimitException(
        segundosEspera: 1,
      );

      await provider.crear(crearTarea());

      expect(provider.iaBloqueada, isTrue);

      await Future<void>.delayed(
        const Duration(milliseconds: 1200),
      );

      expect(provider.iaBloqueada, isFalse);
      expect(provider.segundosEsperaIA, 0);
      expect(provider.motivoBloqueoIA, isNull);

      repositorioIA.error = null;

      await provider.crear(
        crearTarea(id: 'tarea-2'),
      );

      expect(repositorioIA.llamadas, 2);
      expect(repositorio.tareas.last.analisisIA, analisisNuevo);
    });

    test('Un timeout no activa el bloqueo temporal', () async {
      repositorioIA.error = const IATimeoutException();

      await provider.crear(crearTarea());

      expect(provider.iaBloqueada, isFalse);
      expect(provider.segundosEsperaIA, 0);
    });
  });

  // ====================================================
  // OPERACIONES BASICAS
  // ====================================================

  group('Operaciones basicas de tareas', () {

    test('Elimina una tarea', () async {
      final tarea = crearTarea();

      await cargarTarea(tarea);

      await provider.eliminar(tarea.id);

      expect(repositorio.llamadasEliminar, 1);
      expect(repositorio.tareas, isEmpty);
    });

    test('Marca una tarea como completada', () async {
      final tarea = crearTarea();

      await cargarTarea(tarea);

      await provider.marcarCompletada(tarea.id);

      expect(repositorio.llamadasCompletar, 1);

      expect(
        repositorio.tareas.single.estado,
        EstadoTarea.completada,
      );
    });
  });

  // ====================================================
  // LIBERACION DE RECURSOS
  // ====================================================

  group('Liberacion de recursos', () {

    test('Cancela la suscripcion al destruir el provider', () async {
      expect(repositorio.controlador.hasListener, isTrue);

      provider.dispose();
      eliminado = true;

      await Future<void>.delayed(Duration.zero);

      expect(repositorio.controlador.hasListener, isFalse);
    });

    test('Cancela el temporizador de bloqueo al destruir el provider',
            () async {
          repositorioIA.error = const RateLimitException(
            segundosEspera: 60,
          );

          await provider.crear(crearTarea());

          expect(provider.iaBloqueada, isTrue);

          provider.dispose();
          eliminado = true;

          await Future<void>.delayed(
            const Duration(milliseconds: 1200),
          );

          expect(repositorio.controlador.hasListener, isFalse);
        });
  });
}
