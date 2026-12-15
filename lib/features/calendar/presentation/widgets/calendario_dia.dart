import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

class CalendarioDia extends StatelessWidget {
  const CalendarioDia({
    super.key,
    required this.fecha,
    required this.seleccionado,
    required this.esHoy,
    required this.perteneceAlMes,
    required this.cantidadPendientes,
    required this.cantidadCompletadas,
    required this.tieneVencidas,
    required this.onTap,
  });

  final DateTime fecha;
  final bool seleccionado;
  final bool esHoy;
  final bool perteneceAlMes;
  final int cantidadPendientes;
  final int cantidadCompletadas;
  final bool tieneVencidas;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fondo = seleccionado
        ? AppColors.sage
        : esHoy
        ? AppColors.softSage
        : Colors.transparent;

    final Color texto = seleccionado
        ? Colors.white
        : !perteneceAlMes
        ? AppColors.textSecondary.withValues(alpha: 0.4)
        : AppColors.textPrimary;

    return Semantics(
      button: true,
      selected: seleccionado,
      label:
          '${fecha.day}/${fecha.month}/${fecha.year}, '
          '$cantidadPendientes pendientes, '
          '$cantidadCompletadas completadas',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: fondo,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${fecha.day}',
                style: TextStyle(
                  color: texto,
                  fontWeight: seleccionado || esHoy
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 6,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (cantidadPendientes > 0)
                      _punto(
                        seleccionado
                            ? Colors.white
                            : tieneVencidas
                            ? AppColors.error
                            : AppColors.sage,
                      ),
                    if (cantidadCompletadas > 0)
                      _punto(
                        seleccionado
                            ? Colors.white70
                            : AppColors.deepSage.withValues(alpha: 0.35),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _punto(Color color) {
    return Container(
      width: 5,
      height: 5,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
