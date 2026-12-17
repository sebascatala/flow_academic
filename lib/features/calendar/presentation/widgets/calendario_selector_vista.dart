import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

enum VistaCalendario {
  semanal,
  mensual,
}

class CalendarioSelectorVista extends StatelessWidget {
  const CalendarioSelectorVista({
    super.key,
    required this.vista,
    required this.onChanged,
  });

  final VistaCalendario vista;
  final ValueChanged<VistaCalendario> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _opcion(
            context,
            valor: VistaCalendario.semanal,
            titulo: 'Semana',
            icono: Icons.view_week_outlined,
          ),
          _opcion(
            context,
            valor: VistaCalendario.mensual,
            titulo: 'Mes',
            icono: Icons.calendar_month_outlined,
          ),
        ],
      ),
    );
  }

  Widget _opcion(
      BuildContext context, {
        required VistaCalendario valor,
        required String titulo,
        required IconData icono,
      }) {
    final seleccionada = vista == valor;

    final color = seleccionada
        ? AppColors.deepSage
        : AppColors.textSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => onChanged(valor),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: seleccionada
                ? AppColors.softSage
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                icono,
                size: 18,
                color: color,
              ),
              const SizedBox(width: 8),
              Text(
                titulo,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}