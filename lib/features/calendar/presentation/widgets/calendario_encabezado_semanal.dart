import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

class CalendarioEncabezadoSemanal extends StatelessWidget {
  const CalendarioEncabezadoSemanal({
    super.key,
    required this.inicioSemana,
    required this.onAnterior,
    required this.onSiguiente,
    required this.onHoy,
  });

  final DateTime inicioSemana;

  final VoidCallback onAnterior;
  final VoidCallback onSiguiente;
  final VoidCallback onHoy;

  static const _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  String get _titulo {
    final fin = DateTime(
      inicioSemana.year,
      inicioSemana.month,
      inicioSemana.day + 6,
    );

    final inicio = inicioSemana;

    if (inicio.year != fin.year) {
      return '${inicio.day} ${_meses[inicio.month - 1]} '
          '${inicio.year} – '
          '${fin.day} ${_meses[fin.month - 1]} '
          '${fin.year}';
    }

    if (inicio.month == fin.month) {
      return '${inicio.day} – ${fin.day} '
          'de ${_meses[inicio.month - 1]}';
    }

    return '${inicio.day} ${_meses[inicio.month - 1]} – '
        '${fin.day} ${_meses[fin.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _titulo,
                style: tema.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tu planificación semanal',
                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Semana anterior',
          onPressed: onAnterior,
          icon: const Icon(Icons.chevron_left),
        ),
        TextButton(
          onPressed: onHoy,
          child: const Text('Hoy'),
        ),
        IconButton(
          tooltip: 'Semana siguiente',
          onPressed: onSiguiente,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}