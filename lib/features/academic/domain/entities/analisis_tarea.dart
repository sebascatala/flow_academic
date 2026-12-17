class AnalisisTarea {
  final int complejidad;
  final int esfuerzo;
  final int tiempoEstimadoMinutos;
  final List<String> temas;
  final bool requiereInvestigacion;
  final bool requierePractica;
  final String justificacion;

  const AnalisisTarea({
    required this.complejidad,
    required this.esfuerzo,
    required this.tiempoEstimadoMinutos,
    required this.temas,
    required this.requiereInvestigacion,
    required this.requierePractica,
    required this.justificacion,
  });
}
