import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import '../../domain/entities/materia.dart';

enum _AccionMateria { editar, eliminar }

class MateriaCard extends StatelessWidget {
  const MateriaCard({
    super.key,
    required this.materia,
    required this.pendientes,
    required this.completadas,
    required this.onEditar,
    required this.onEliminar,
    required this.onAbrir,
  });

  final Materia materia;
  final int pendientes;
  final int completadas;
  final VoidCallback onAbrir;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final promedio = materia.promedio.clamp(0.0, 100.0);

    final detalle = [
      if (materia.codigo.isNotEmpty) materia.codigo,
      if (materia.creditos > 0)
        '${materia.creditos} créditos',
    ].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.softSage,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.deepSage,
                    size: 24,
                  ),
                ),

                const Spacer(),

                PopupMenuButton<_AccionMateria>(
                  tooltip: 'Más opciones',
                  icon: const Icon(Icons.more_vert),
                  onSelected: (accion) {
                    switch (accion) {
                      case _AccionMateria.editar:
                        onEditar();
                        break;

                      case _AccionMateria.eliminar:
                        onEliminar();
                        break;
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: _AccionMateria.editar,
                      child: Text('Editar'),
                    ),
                    PopupMenuItem(
                      value: _AccionMateria.eliminar,
                      child: Text(
                        'Eliminar',
                        style: TextStyle(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            Text(
              materia.nombre,
              style: tema.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            if (detalle.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                detalle,
                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],

            if (materia.docente.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                materia.docente,
                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),
            const SizedBox(height: AppSpacing.md),

            const Divider(),

            const SizedBox(height: AppSpacing.sm),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onAbrir,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Ver materia'),

                    SizedBox(width: AppSpacing.sm),

                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Rendimiento actual',
                    style: tema.bodySmall,
                  ),
                ),
                Text(
                  '${promedio.round()}/100',
                  style: tema.titleSmall?.copyWith(
                    color: AppColors.deepSage,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: promedio.toDouble() / 100,
                minHeight: 6,
                backgroundColor: AppColors.softSage,
                valueColor:
                const AlwaysStoppedAnimation<Color>(
                  AppColors.sage,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            const Divider(),

            const SizedBox(height: AppSpacing.md),

            _IndicadorTarea(
              icono: Icons.schedule_outlined,
              texto: pendientes == 1
                  ? '1 tarea pendiente'
                  : '$pendientes tareas pendientes',
            ),

            const SizedBox(height: AppSpacing.sm),

            _IndicadorTarea(
              icono: Icons.check_circle_outline,
              texto: completadas == 1
                  ? '1 tarea completada'
                  : '$completadas tareas completadas',
            ),
          ],
        ),
      ),
    );
  }
}

class _IndicadorTarea extends StatelessWidget {
  const _IndicadorTarea({
    required this.icono,
    required this.texto,
  });

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icono,
          size: 18,
          color: AppColors.sage,
        ),

        const SizedBox(width: AppSpacing.sm),

        Expanded(
          child: Text(
            texto,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}