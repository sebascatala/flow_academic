class SesionTrabajo {
  final String tareaId;
  final DateTime inicio;
  final DateTime fin;

  const SesionTrabajo({
    required this.tareaId,
    required this.inicio,
    required this.fin,
  });

  int get duracionMinutos =>
      fin.difference(inicio).inMinutes;

  DateTime get fecha =>
      DateTime(inicio.year, inicio.month, inicio.day);
}