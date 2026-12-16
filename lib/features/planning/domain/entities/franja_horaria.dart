class FranjaHoraria {
  final int inicioMinutos;
  final int finMinutos;

  FranjaHoraria({
    required this.inicioMinutos,
    required this.finMinutos,
  }) {
    if (inicioMinutos < 0 ||
        inicioMinutos >= 1440 ||
        finMinutos > 1440 ||
        finMinutos <= inicioMinutos) {
      throw ArgumentError('Franja horaria inválida.');
    }
  }

  int get duracionMinutos =>
      finMinutos - inicioMinutos;

  bool seSuperpone(FranjaHoraria otra) {
    return inicioMinutos < otra.finMinutos &&
        finMinutos > otra.inicioMinutos;
  }

  static String formatearHora(int minutos) {
    final horas = minutos ~/ 60;
    final resto = minutos % 60;

    return '${horas.toString().padLeft(2, '0')}:'
        '${resto.toString().padLeft(2, '0')}';
  }

  String get horaInicio =>
      formatearHora(inicioMinutos);

  String get horaFin =>
      formatearHora(finMinutos);

  String get etiqueta =>
      '$horaInicio – $horaFin';

  @override
  bool operator ==(Object other) =>
      other is FranjaHoraria &&
          inicioMinutos == other.inicioMinutos &&
          finMinutos == other.finMinutos;

  @override
  int get hashCode =>
      Object.hash(inicioMinutos, finMinutos);
}