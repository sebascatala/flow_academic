import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppFormHeader extends StatelessWidget {
  const AppFormHeader({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.titulo,
    required this.descripcion,
  });

  final IconData icono;
  final String etiqueta;
  final String titulo;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.softSage,
            borderRadius: BorderRadius.circular(
              AppSpacing.radiusLarge,
            ),
          ),
          child: Icon(
            icono,
            size: 28,
            color: AppColors.deepSage,
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          etiqueta,
          style: tema.labelMedium?.copyWith(
            color: AppColors.deepSage,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          titulo,
          style: tema.headlineLarge,
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          descripcion,
          style: tema.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}