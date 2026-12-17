import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';
import 'package:flow_academic/core/widgets/app_background.dart';
import 'package:flow_academic/core/widgets/app_content.dart';

import '../../domain/entities/materia.dart';
import '../../domain/entities/tarea.dart';

import '../providers/materias_provider.dart';
import '../providers/tareas_provider.dart';

import '../widgets/materia_progreso.dart';
import '../widgets/materia_informacion.dart';
import '../widgets/materia_tarea_card.dart';

enum _FiltroTareas { pendientes, completadas }

enum _AccionMateria { editar, eliminar }

class MateriaDetallePage extends StatefulWidget {
  const MateriaDetallePage({
    super.key,
    required this.materiaId,
    required this.onEditarTarea,
    required this.onEditarMateria,
    required this.onEliminarMateria,
  });

  final String materiaId;

  final ValueChanged<Tarea> onEditarTarea;
  final ValueChanged<Materia> onEditarMateria;

  final Future<bool> Function(Materia materia)
  onEliminarMateria;

  @override
  State<MateriaDetallePage> createState() =>
      _MateriaDetallePageState();
}

class _MateriaDetallePageState
    extends State<MateriaDetallePage> {

  _FiltroTareas _filtro = _FiltroTareas.pendientes;

  final Set<String> _completando = {};

  bool _eliminando = false;

  Future<void> _completar(Tarea tarea) async {
    final provider = context.read<TareasProvider>();

    if (_completando.contains(tarea.id) ||
        provider.estaRegenerando(tarea.id) ||
        tarea.estado == EstadoTarea.completada) {
      return;
    }

    final mensajero = ScaffoldMessenger.of(context);

    setState(() {
      _completando.add(tarea.id);
    });

    try {
      await provider.marcarCompletada(tarea.id);

      if (!mounted || !mensajero.mounted) return;

      mensajero.showSnackBar(
        SnackBar(
          content: Text(
            'Tarea completada: "${tarea.titulo}".',
          ),
        ),
      );
    } catch (_) {
      if (!mounted || !mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo completar la tarea.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _completando.remove(tarea.id);
        });
      }
    }
  }

  Future<void> _eliminar(Materia materia) async {
    if (_eliminando) return;

    setState(() {
      _eliminando = true;
    });

    try {
      final eliminada =
      await widget.onEliminarMateria(materia);

      if (!mounted) return;

      if (eliminada) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          _eliminando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final materiasProvider =
    context.watch<MateriasProvider>();

    final tareasProvider =
    context.watch<TareasProvider>();

    Materia? materia;

    for (final item in materiasProvider.materias) {
      if (item.id == widget.materiaId) {
        materia = item;
        break;
      }
    }

    final materiaActual = materia;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tus materias'),
        actions: [
          if (materiaActual != null)
            PopupMenuButton<_AccionMateria>(
              tooltip: 'Opciones de materia',
              enabled: !_eliminando,
              onSelected: (accion) {
                switch (accion) {
                  case _AccionMateria.editar:
                    widget.onEditarMateria(
                      materiaActual,
                    );
                    break;

                  case _AccionMateria.eliminar:
                    _eliminar(materiaActual);
                    break;
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _AccionMateria.editar,
                  child: Text('Editar materia'),
                ),
                PopupMenuItem(
                  value: _AccionMateria.eliminar,
                  child: Text(
                    'Eliminar materia',
                    style: TextStyle(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),

      body: AppBackground(
        child: AppContent(
          child: _contenido(
            context,
            materiaActual,
            materiasProvider,
            tareasProvider,
          ),
        ),
      ),
    );
  }

  Widget _contenido(
      BuildContext context,
      Materia? materia,
      MateriasProvider materiasProvider,
      TareasProvider tareasProvider,
      ) {
    if (materiasProvider.cargando ||
        tareasProvider.cargando ||
        _eliminando) {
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

    if (materia == null) {
      return const Center(
        child: Text('Esta materia ya no está disponible.'),
      );
    }

    final tema = Theme.of(context).textTheme;

    final tareas = tareasProvider.tareas
        .where(
          (tarea) => tarea.materiaId == materia.id,
    )
        .toList();

    final pendientes = tareas
        .where(
          (tarea) =>
      tarea.estado == EstadoTarea.pendiente,
    )
        .toList()
      ..sort(
            (a, b) =>
            a.fechaEntrega.compareTo(b.fechaEntrega),
      );

    final completadas = tareas
        .where(
          (tarea) =>
      tarea.estado == EstadoTarea.completada,
    )
        .toList()
      ..sort(
            (a, b) =>
            b.fechaEntrega.compareTo(a.fechaEntrega),
      );

    final visibles =
    _filtro == _FiltroTareas.pendientes
        ? pendientes
        : completadas;

    final detalle = [
      if (materia.codigo.isNotEmpty)
        materia.codigo,

      if (materia.creditos > 0)
        '${materia.creditos} créditos',
    ].join(' · ');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.softSage,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              color: AppColors.deepSage,
              size: 32,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          Text(
            'TU ESPACIO DE APRENDIZAJE',
            style: tema.labelMedium?.copyWith(
              color: AppColors.deepSage,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            materia.nombre,
            style: tema.headlineLarge,
          ),

          if (detalle.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),

            Text(
              detalle,
              style: tema.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.xl),

          MateriaProgreso(
            promedio: materia.promedio,
            pendientes: pendientes.length,
            completadas: completadas.length,
          ),

          const SizedBox(height: AppSpacing.lg),

          MateriaInformacion(
            materia: materia,
          ),

          const SizedBox(height: AppSpacing.xl),

          Text(
            'Tus tareas.',
            style: tema.headlineSmall,
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            'Cada responsabilidad, un paso más.',
            style: tema.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(
                  'Pendientes (${pendientes.length})',
                ),
                selected:
                _filtro == _FiltroTareas.pendientes,
                selectedColor: AppColors.softSage,
                onSelected: (_) {
                  setState(() {
                    _filtro = _FiltroTareas.pendientes;
                  });
                },
              ),

              ChoiceChip(
                label: Text(
                  'Completadas (${completadas.length})',
                ),
                selected:
                _filtro == _FiltroTareas.completadas,
                selectedColor: AppColors.softSage,
                onSelected: (_) {
                  setState(() {
                    _filtro = _FiltroTareas.completadas;
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          if (visibles.isEmpty)
            _estadoVacio(context)
          else
            for (final tarea in visibles)
              Padding(
                key: ValueKey(tarea.id),
                padding: const EdgeInsets.only(
                  bottom: AppSpacing.sm,
                ),
                child: MateriaTareaCard(
                  tarea: tarea,

                  onEditar: () =>
                      widget.onEditarTarea(tarea),

                  onCompletar: () =>
                      _completar(tarea),

                  procesando:
                  _completando.contains(tarea.id) ||
                      tareasProvider.estaRegenerando(
                        tarea.id,
                      ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _estadoVacio(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final pendientes =
        _filtro == _FiltroTareas.pendientes;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            pendientes
                ? Icons.task_alt
                : Icons.history,
            size: 40,
            color: AppColors.sage,
          ),

          const SizedBox(height: AppSpacing.md),

          Text(
            pendientes
                ? 'Todo está en orden.'
                : 'Tu progreso comienza aquí.',
            style: tema.titleMedium,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            pendientes
                ? 'No tienes tareas pendientes en esta materia.'
                : 'Las tareas completadas aparecerán aquí.',
            style: tema.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}