import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

class CalendarioEncabezado extends StatelessWidget {
  const CalendarioEncabezado({
    super.key,
    required this.mes,
    required this.onAnterior,
    required this.onSiguiente,
    required this.onHoy,
  });

  final DateTime mes;
  final VoidCallback onAnterior;
  final VoidCallback onSiguiente;
  final VoidCallback onHoy;

  static const _meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            '${_meses[mes.month - 1]} ${mes.year}',
            style: tema.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        OutlinedButton(onPressed: onHoy, child: const Text('Hoy')),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Mes anterior',
          onPressed: onAnterior,
          icon: const Icon(Icons.chevron_left, color: AppColors.deepSage),
        ),
        IconButton(
          tooltip: 'Mes siguiente',
          onPressed: onSiguiente,
          icon: const Icon(Icons.chevron_right, color: AppColors.deepSage),
        ),
      ],
    );
  }
}
