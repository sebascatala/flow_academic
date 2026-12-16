import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class MateriasVacio extends StatelessWidget {
  const MateriasVacio({
    super.key,
    required this.onNuevaMateria,
  });

  final VoidCallback onNuevaMateria;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.softSage,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                size: 40,
                color: AppColors.deepSage,
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            Text(
              'Un espacio para aprender.',
              style: tema.headlineSmall,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            Text(
              'Aún no tienes materias registradas.',
              style: tema.bodyLarge,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              'Organiza tus asignaturas y comienza '
                  'a construir tu espacio académico.',
              style: tema.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppSpacing.lg),

            FilledButton.icon(
              onPressed: onNuevaMateria,
              icon: const Icon(Icons.add),
              label: const Text('Nueva materia'),
            ),
          ],
        ),
      ),
    );
  }
}