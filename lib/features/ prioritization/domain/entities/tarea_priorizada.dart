import 'package:flow_academic/features/academic/domain/entities/tarea.dart';

/// Factores normalizados entre 0 y 1.
class FactoresPrioridad {
  final int diasRestantes;
  final double urgencia;
  final double importancia;
  final double dificultad;
  final double rendimientoBajo;

  /// Factor calculado mediante inteligencia artificial.
  /// Null significa que la tarea no tiene análisis.
  final double? factorIA;

  const FactoresPrioridad({
    required this.diasRestantes,
    required this.urgencia,
    required this.importancia,
    required this.dificultad,
    required this.rendimientoBajo,
    this.factorIA,
  });

  bool get tieneAnalisisIA => factorIA != null;
}

class TareaPriorizada {
  final Tarea tarea;
  final String nombreMateria;
  final int posicion;
  final double puntaje;
  final FactoresPrioridad factores;

  /// Aporte ponderado de cada factor.
  final Map<String, double> aportes;

  const TareaPriorizada({
    required this.tarea,
    required this.nombreMateria,
    required this.posicion,
    required this.puntaje,
    required this.factores,
    required this.aportes,
  });

  TareaPriorizada conPosicion(int nuevaPosicion) =>
      TareaPriorizada(
        tarea: tarea,
        nombreMateria: nombreMateria,
        posicion: nuevaPosicion,
        puntaje: puntaje,
        factores: factores,
        aportes: aportes,
      );
}