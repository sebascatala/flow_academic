import 'package:flutter_test/flutter_test.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';

import 'package:flow_academic/features/academic/data/models/tarea_model.dart';

import 'package:flow_academic/core/theme/tarea_colores.dart';

void main() {
  Tarea crearTarea() {
    return Tarea(
      id: 'tarea-001',
      materiaId: 'materia-001',
      titulo: 'Proyecto de software',
      fechaEntrega: DateTime(2027, 1, 20),
      dificultad: 4,
      importancia: 5,
      duracionEstimadaMinutos: 360,
      duracionCompletadaMinutos: 120,
      colorId: 'dusty_blue',
      permiteFragmentacion: false,
    );
  }

  group('Planificación de tareas', () {
    test('Calcula correctamente el tiempo restante', () {
      final tarea = crearTarea();

      expect(tarea.duracionRestanteMinutos, 240);
    });

    test('Una tarea completada no tiene tiempo pendiente', () {
      final tarea = crearTarea().copyWith(
        estado: EstadoTarea.completada,
      );

      expect(tarea.duracionRestanteMinutos, 0);
    });

    test('El tiempo restante nunca es negativo', () {
      final tarea = crearTarea().copyWith(
        duracionCompletadaMinutos: 500,
      );

      expect(tarea.duracionRestanteMinutos, 0);
    });

    test('copyWith conserva la planificación', () {
      final tarea = crearTarea().copyWith(
        estado: EstadoTarea.completada,
      );

      expect(tarea.duracionEstimadaMinutos, 360);
      expect(tarea.duracionCompletadaMinutos, 120);
      expect(tarea.colorId, 'dusty_blue');
      expect(tarea.permiteFragmentacion, false);
    });

    test('conAnalisis conserva la planificación', () {
      final tarea = crearTarea().conAnalisis(null);

      expect(tarea.duracionEstimadaMinutos, 360);
      expect(tarea.duracionCompletadaMinutos, 120);
      expect(tarea.colorId, 'dusty_blue');
      expect(tarea.permiteFragmentacion, false);
    });

    test('Serializa correctamente los nuevos campos', () {
      final tarea = crearTarea();

      final mapa = TareaModel.toMap(tarea);

      expect(mapa['duracionEstimadaMinutos'], 360);
      expect(mapa['duracionCompletadaMinutos'], 120);
      expect(mapa['colorId'], 'dusty_blue');
      expect(mapa['permiteFragmentacion'], false);
    });

    test('Recupera correctamente la planificación', () {
      final original = crearTarea();

      final recuperada = TareaModel.fromMap(
        TareaModel.toMap(original),
        original.id,
      );

      expect(recuperada.duracionEstimadaMinutos, 360);
      expect(recuperada.duracionCompletadaMinutos, 120);
      expect(recuperada.colorId, 'dusty_blue');
      expect(recuperada.permiteFragmentacion, false);
    });

    test('Mantiene compatibilidad con tareas antiguas', () {
      final tarea = TareaModel.fromMap(
        {
          'titulo': 'Tarea antigua',
          'materiaId': 'materia-001',
        },
        'antigua-001',
      );

      expect(tarea.duracionEstimadaMinutos, isNull);
      expect(tarea.duracionRestanteMinutos, isNull);
      expect(tarea.duracionCompletadaMinutos, 0);
      expect(tarea.colorId, isNull);
      expect(tarea.permiteFragmentacion, true);
    });

    test('El color automático es estable', () {
      final primero =
      TareaColores.automatico('tarea-001');

      final segundo =
      TareaColores.automatico('tarea-001');

      expect(primero, segundo);

      expect(
        TareaColores.paleta.containsKey(primero),
        true,
      );
    });

    test('Recupera un color válido si el ID es desconocido', () {
      final colorId = TareaColores.resolverId(
        'color-inexistente',
        'tarea-001',
      );

      expect(
        TareaColores.paleta.containsKey(colorId),
        true,
      );
    });
  });
}