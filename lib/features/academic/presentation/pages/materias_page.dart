import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flow_academic/core/widgets/confirmar_dialogo.dart';
import '../../domain/entities/materia.dart';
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

  Future<void> _eliminar(BuildContext context, Materia materia) async {
    final provider = context.read<MateriasProvider>();
    final mensajero = ScaffoldMessenger.of(context);
    final confirmado = await confirmarEliminacion(
      context,
      titulo: 'Eliminar materia',
      mensaje:
      '¿Eliminar «${materia.nombre}»? También se eliminarán todas sus tareas. '
          'Esta acción no se puede deshacer.',
    );
    if (!confirmado) return;

    try {
      await provider.eliminar(materia.id);
      mensajero.showSnackBar(
        SnackBar(content: Text('Materia eliminada: «${materia.nombre}».')),
      );
    } catch (_) {
      mensajero.showSnackBar(
        const SnackBar(
            content: Text('No se pudo eliminar la materia. Intenta de nuevo.')),
      );
    }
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

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: p.materias.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final m = p.materias[i];
        final detalle = [
          if (m.codigo.isNotEmpty) m.codigo,
          if (m.docente.isNotEmpty) m.docente,
          'Promedio ${m.promedio.round()}',
        ].join(' · ');
        return ListTile(
          leading: const Icon(Icons.menu_book_outlined),
          title: Text(m.nombre),
          subtitle: Text(detalle),
          trailing: PopupMenuButton<String>(
            tooltip: 'Más opciones',
            onSelected: (accion) {
              if (accion == 'editar') {
                _editar(context, m);
              } else {
                _eliminar(context, m);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'editar', child: Text('Editar')),
              PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
            ],
          ),
        );
      },
    );
  }
}