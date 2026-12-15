import '../../domain/entities/analisis_tarea.dart';

class AnalisisTareaModel {
  static AnalisisTarea fromMap(Map<String, dynamic> d) {
    final complejidad = d['complejidad'];
    final esfuerzo = d['esfuerzo'];
    final tiempo = d['tiempo_estimado_minutos'];

    if (complejidad is! int ||
        complejidad < 1 ||
        complejidad > 5 ||
        esfuerzo is! int ||
        esfuerzo < 1 ||
        esfuerzo > 5 ||
        tiempo is! int ||
        tiempo <= 0) {
      throw const FormatException('Análisis IA inválido');
    }

    return AnalisisTarea(
      complejidad: complejidad,
      esfuerzo: esfuerzo,
      tiempoEstimadoMinutos: tiempo,
      temas: List<String>.from(d['temas']),
      requiereInvestigacion: d['requiere_investigacion'] as bool,
      requierePractica: d['requiere_practica'] as bool,
      justificacion: d['justificacion'] as String,
    );
  }

  static Map<String, dynamic> toMap(AnalisisTarea a) => {
    'complejidad': a.complejidad,
    'esfuerzo': a.esfuerzo,
    'tiempo_estimado_minutos': a.tiempoEstimadoMinutos,
    'temas': a.temas,
    'requiere_investigacion': a.requiereInvestigacion,
    'requiere_practica': a.requierePractica,
    'justificacion': a.justificacion,
  };
}
