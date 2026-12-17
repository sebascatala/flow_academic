import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class PerfilOpcion extends StatelessWidget {
  const PerfilOpcion({
    super.key,
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.onTap,
  });

  final IconData icono;
  final String titulo;
  final String descripcion;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: onTap != null,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),

      leading: Container(
        width: 44,
        height: 44,

        decoration: BoxDecoration(
          color: AppColors.softSage,

          borderRadius: BorderRadius.circular(
            AppSpacing.radiusMedium,
          ),
        ),

        child: Icon(
          icono,
          color: AppColors.deepSage,
        ),
      ),

      title: Text(
        titulo,

        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),

      subtitle: Text(descripcion),

      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
      ),

      onTap: onTap,
    );
  }
}