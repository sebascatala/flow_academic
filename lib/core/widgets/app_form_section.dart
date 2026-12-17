import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppFormSection extends StatelessWidget {
  const AppFormSection({
    super.key,
    required this.icono,
    required this.titulo,
    required this.children,
    this.descripcion,
  });

  final IconData icono;
  final String titulo;
  final String? descripcion;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icono,
                  color: AppColors.sage,
                  size: 24,
                ),

                const SizedBox(width: AppSpacing.sm),

                Expanded(
                  child: Text(
                    titulo,
                    style: tema.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            if (descripcion != null) ...[
              const SizedBox(height: AppSpacing.sm),

              Text(
                descripcion!,
                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            for (int i = 0; i < children.length; i++) ...[
              if (i > 0)
                const SizedBox(height: AppSpacing.md),

              children[i],
            ],
          ],
        ),
      ),
    );
  }
}