import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

import '../../domain/entities/franja_horaria.dart';

class FranjaHorariaChip extends StatelessWidget {
  const FranjaHorariaChip({
    super.key,
    required this.franja,
    required this.onEliminar,
  });

  final FranjaHoraria franja;
  final VoidCallback? onEliminar;

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: AppColors.softSage,

      side: const BorderSide(
        color: AppColors.border,
      ),

      avatar: const Icon(
        Icons.schedule_rounded,
        size: 17,
        color: AppColors.deepSage,
      ),

      label: Text(
        franja.etiqueta,

        style: const TextStyle(
          color: AppColors.deepSage,
          fontWeight: FontWeight.w500,
        ),
      ),

      deleteIcon: const Icon(
        Icons.close_rounded,
        size: 18,
        color: AppColors.deepSage,
      ),

      deleteButtonTooltipMessage:
      'Eliminar ${franja.etiqueta}',

      onDeleted: onEliminar,
    );
  }
}