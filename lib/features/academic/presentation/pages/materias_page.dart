import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/widgets/confirmar_dialogo.dart';
import 'package:flow_academic/core/widgets/app_background.dart';
import 'package:flow_academic/core/widgets/app_content.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import '../../domain/entities/materia.dart';
import '../../domain/entities/tarea.dart';

import '../providers/materias_provider.dart';
import '../providers/tareas_provider.dart';
import 'materia_detalle_page.dart';
import '../widgets/materia_card.dart';
import '../widgets/materias_resumen.dart';
import '../widgets/materias_vacio.dart';

import 'materia_form_page.dart';

class MateriasPage extends StatelessWidget {
  const MateriasPage({
    super.key,
    required this.onEditarTarea,
  });

  final ValueChanged<Tarea> onEditarTarea;

  void _nueva(BuildContext context) {
    final provider = context.read<MateriasProvider>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MateriaFormPage(
          onGuardar: provider.crear,
        ),
      ),
    );
  }

  void _editar(BuildContext context, Materia materia) {
    final provider = context.read<MateriasProvider>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MateriaFormPage(
          materiaInicial: materia,
          onGuardar: provider.actualizar,
        ),
      ),
    );
  }
  Future<bool> _eliminar(
      BuildContext context,
      Materia materia,
      ) async {
    final provider = context.read<MateriasProvider>();

    final mensajero = ScaffoldMessenger.of(context);

    final confirmado = await confirmarEliminacion(
      context,
      titulo: 'Eliminar materia',
      mensaje:
      '¿Eliminar «${materia.nombre}»? '
          'También se eliminarán todas sus tareas. '
          'Esta acción no se puede deshacer.',
    );

    if (!confirmado || !context.mounted) {
      return false;
    }

    try {
      await provider.eliminar(materia.id);

      if (mensajero.mounted) {
        mensajero.showSnackBar(
          SnackBar(
            content: Text(
              'Materia eliminada: «${materia.nombre}».',
            ),
          ),
        );
      }

      return true;
    } catch (_) {
      if (mensajero.mounted) {
        mensajero.showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo eliminar la materia. '
                  'Intenta de nuevo.',
            ),
          ),
        );
      }

      return false;
    }
  }
  void _abrirMateria(
      BuildContext context,
      Materia materia,
      ) {
    final materiasProvider =
    context.read<MateriasProvider>();

    final tareasProvider =
    context.read<TareasProvider>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (detalleContext) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(
              value: materiasProvider,
            ),
            ChangeNotifierProvider.value(
              value: tareasProvider,
            ),
          ],
          child: Builder(
            builder: (context) => MateriaDetallePage(
              materiaId: materia.id,

              onEditarTarea: onEditarTarea,

              onEditarMateria: (materia) =>
                  _editar(context, materia),

              onEliminarMateria: (materia) =>
                  _eliminar(context, materia),
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final materiasProvider =
    context.watch<MateriasProvider>();

    final tareasProvider =
    context.watch<TareasProvider>();

    return AppBackground(
      child: AppContent(
        child: _cuerpo(
          context,
          materiasProvider,
          tareasProvider,
        ),
      ),
    );
  }

  Widget _cuerpo(
      BuildContext context,
      MateriasProvider materiasProvider,
      TareasProvider tareasProvider,
      ) {
    if (materiasProvider.cargando ||
        tareasProvider.cargando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final error =
        materiasProvider.error ?? tareasProvider.error;

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            error,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final materias = materiasProvider.materias;

    if (materias.isEmpty) {
      return MateriasVacio(
        onNuevaMateria: () => _nueva(context),
      );
    }

    final tema = Theme.of(context).textTheme;

    // Agrupar las tareas por materia.
    final tareasPorMateria = <String, List<Tarea>>{};

    for (final tarea in tareasProvider.tareas) {
      tareasPorMateria
          .putIfAbsent(tarea.materiaId, () => [])
          .add(tarea);
    }

    // Calcular el promedio general.
    final promedioGeneral = materias.fold<double>(
      0,
          (suma, materia) => suma + materia.promedio,
    ) /
        materias.length;

    // Contar las tareas pendientes de materias registradas.
    final idsMaterias = materias
        .map((materia) => materia.id)
        .toSet();

    final pendientes = tareasProvider.tareas.where(
          (tarea) =>
      idsMaterias.contains(tarea.materiaId) &&
          tarea.estado == EstadoTarea.pendiente,
    ).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TU ESPACIO ACADÉMICO',
            style: tema.labelMedium?.copyWith(
              color: AppColors.deepSage,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            'Tus materias.',
            style: tema.headlineLarge,
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            'Cada aprendizaje tiene su propio ritmo.',
            style: tema.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          MateriasResumen(
            totalMaterias: materias.length,
            promedioGeneral: promedioGeneral,
            tareasPendientes: pendientes,
          ),

          const SizedBox(height: AppSpacing.xl),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Tu espacio de aprendizaje',
                  style: tema.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              Text(
                materias.length == 1
                    ? '1 materia'
                    : '${materias.length} materias',
                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          LayoutBuilder(
            builder: (context, constraints) {
              final columnas =
              constraints.maxWidth >= 680 ? 2 : 1;

              const separacion = AppSpacing.md;

              final ancho =
                  (constraints.maxWidth -
                      separacion * (columnas - 1)) /
                      columnas;

              return Wrap(
                spacing: separacion,
                runSpacing: separacion,
                children: [
                  for (final materia in materias)
                    SizedBox(
                      key: ValueKey(materia.id),
                      width: ancho,
                      child: MateriaCard(
                        materia: materia,

                        pendientes:
                        (tareasPorMateria[materia.id] ??
                            const <Tarea>[])
                            .where(
                              (tarea) =>
                          tarea.estado ==
                              EstadoTarea.pendiente,
                        )
                            .length,

                        completadas:
                        (tareasPorMateria[materia.id] ??
                            const <Tarea>[])
                            .where(
                              (tarea) =>
                          tarea.estado ==
                              EstadoTarea.completada,
                        )
                            .length,

                        onEditar: () =>
                            _editar(context, materia),

                        onEliminar: () =>
                            _eliminar(context, materia),

                        onAbrir: () => _abrirMateria(
                          context,
                          materia,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}