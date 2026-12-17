import '../../domain/entities/franja_horaria.dart';
import '../../domain/entities/disponibilidad_semanal.dart';

class DisponibilidadModel {
  static DisponibilidadSemanal fromMap(
      Map<String, dynamic> data,
      ) {
    final dias = <int, List<FranjaHoraria>>{};

    final datosDias = Map<String, dynamic>.from(
      data['dias'] as Map? ?? {},
    );

    for (int dia = 1; dia <= 7; dia++) {
      final lista =
          datosDias[dia.toString()] as List? ?? [];

      dias[dia] = lista.map((elemento) {
        final franja =
        Map<String, dynamic>.from(elemento as Map);

        return FranjaHoraria(
          inicioMinutos:
          (franja['inicioMinutos'] as num).toInt(),

          finMinutos:
          (franja['finMinutos'] as num).toInt(),
        );
      }).toList();
    }

    return DisponibilidadSemanal(dias: dias);
  }

  static Map<String, dynamic> toMap(
      DisponibilidadSemanal disponibilidad,
      ) {
    return {
      'version': 1,
      'dias': {
        for (final entrada in disponibilidad.dias.entries)
          entrada.key.toString(): entrada.value.map(
                (franja) => {
              'inicioMinutos': franja.inicioMinutos,
              'finMinutos': franja.finMinutos,
            },
          ).toList(),
      },
    };
  }
}