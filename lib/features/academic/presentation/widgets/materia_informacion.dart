import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import '../../domain/entities/materia.dart';

class MateriaInformacion extends StatelessWidget {
  const MateriaInformacion({
    super.key,
    required this.materia,
  });

  final Materia materia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información académica',
              style: tema.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            _DatoMateria(
              icono: Icons.person_outline,
              titulo: 'Docente',
              valor: materia.docente.isEmpty
                  ? 'No registrado'
                  : materia.docente,
            ),

            const SizedBox(height: AppSpacing.md),

            _DatoMateria(
              icono: Icons.tag,
              titulo: 'Código',
              valor: materia.codigo.isEmpty
                  ? 'No registrado'
                  : materia.codigo,
            ),

            const SizedBox(height: AppSpacing.md),

            _DatoMateria(
              icono: Icons.school_outlined,
              titulo: 'Créditos',
              valor: materia.creditos > 0
                  ? '${materia.creditos}'
                  : 'No registrados',
            ),
          ],
        ),
      ),
    );
  }
}

class _DatoMateria extends StatelessWidget {
  const _DatoMateria({
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.softSage,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icono,
            size: 20,
            color: AppColors.deepSage,
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              Text(
                valor,
                style: tema.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}