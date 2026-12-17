import 'franja_horaria.dart';

class DisponibilidadSemanal {
  final Map<int, List<FranjaHoraria>> dias;

  DisponibilidadSemanal({
    required Map<int, List<FranjaHoraria>> dias,
  }) : dias = _normalizar(dias);

  factory DisponibilidadSemanal.vacia() {
    return DisponibilidadSemanal(dias: {});
  }

  static Map<int, List<FranjaHoraria>> _normalizar(
      Map<int, List<FranjaHoraria>> origen,
      ) {
    if (origen.keys.any((dia) => dia < 1 || dia > 7)) {
      throw ArgumentError('Día de la semana inválido.');
    }

    final resultado = <int, List<FranjaHoraria>>{};

    for (int dia = 1; dia <= 7; dia++) {
      final franjas = [...?origen[dia]]
        ..sort(
              (a, b) =>
              a.inicioMinutos.compareTo(b.inicioMinutos),
        );

      for (int i = 1; i < franjas.length; i++) {
        if (franjas[i - 1].seSuperpone(franjas[i])) {
          throw ArgumentError('Existen horarios superpuestos.');
        }
      }

      resultado[dia] = List.unmodifiable(franjas);
    }

    return Map.unmodifiable(resultado);
  }

  List<FranjaHoraria> franjasDe(int dia) {
    return dias[dia] ?? const [];
  }

  int minutosDelDia(int dia) {
    return franjasDe(dia).fold(
      0,
          (total, franja) => total + franja.duracionMinutos,
    );
  }

  int get minutosSemanales {
    return dias.values
        .expand((franjas) => franjas)
        .fold(
      0,
          (total, franja) =>
      total + franja.duracionMinutos,
    );
  }

  int get diasDisponibles =>
      dias.values.where((f) => f.isNotEmpty).length;

  bool get estaVacia => minutosSemanales == 0;

  DisponibilidadSemanal actualizarDia(
      int dia,
      List<FranjaHoraria> franjas,
      ) {
    return DisponibilidadSemanal(
      dias: {
        ...dias,
        dia: franjas,
      },
    );
  }
}