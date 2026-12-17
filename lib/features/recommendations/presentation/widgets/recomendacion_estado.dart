import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class RecomendacionEstado extends StatelessWidget {
  const RecomendacionEstado({
    super.key,
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.textoBoton,
    required this.onAccion,
  });

  final IconData icono;
  final String titulo;
  final String descripcion;
  final String textoBoton;
  final VoidCallback onAccion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.softSage,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  icono,
                  color: AppColors.sage,
                  size: 36,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              Text(
                titulo,
                textAlign: TextAlign.center,
                style: tema.headlineSmall,
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                descripcion,
                textAlign: TextAlign.center,
                style: tema.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              OutlinedButton.icon(
                onPressed: onAccion,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(textoBoton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}