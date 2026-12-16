import '../entities/franja_horaria.dart';

class ValidadorDisponibilidad {
  static String? validarFranja({
    required int inicio,
    required int fin,
    required List<FranjaHoraria> existentes,
  }) {
    if (inicio < 0 || inicio >= 1440 ||
        fin > 1440 || fin <= inicio) {
      return 'Selecciona un intervalo horario válido.';
    }

    final nueva = FranjaHoraria(
      inicioMinutos: inicio,
      finMinutos: fin,
    );

    if (existentes.any(
          (franja) => franja.seSuperpone(nueva),
    )) {
      return 'Este horario se superpone con otro.';
    }

    return null;
  }
}