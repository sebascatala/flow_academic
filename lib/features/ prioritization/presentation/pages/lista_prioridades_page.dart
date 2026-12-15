import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flow_academic/features/ prioritization/domain/entities/tarea_priorizada.dart';

import '../providers/prioridades_provider.dart';
import '../widgets/tarea_priorizada_card.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';

import '../../domain/exceptions/ia_exception.dart';

import 'package:flow_academic/core/widgets/app_scaffold.dart';
import 'package:flow_academic/core/widgets/app_content.dart';
import 'package:flow_academic/core/widgets/app_brand.dart';
import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/widgets/app_create_menu.dart';

class ListaPrioridadesPage extends StatelessWidget {
  const ListaPrioridadesPage({
    super.key,
    required this.onNuevaTarea,
    required this.onNuevaMateria,
    required this.onEditar,
    required this.onVerRecomendaciones,
    this.titulo = 'Prioridades',
    this.acciones = const [],
  });

  final VoidCallback onNuevaTarea;
  final VoidCallback onNuevaMateria;
  final void Function(Tarea tarea) onEditar;
  final void Function(Tarea tarea) onVerRecomendaciones;
  final String titulo;
  final List<Widget> acciones;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PrioridadesProvider>();
    final tareas = context.watch<TareasProvider>();

    final vacio = !p.cargando && p.error == null && p.prioridades.isEmpty;

    return AppScaffold(
      appBar: AppBar(title: const AppBrand(), actions: acciones),
      body: AppContent(child: _cuerpo(context, p, tareas, vacio)),
      floatingActionButton: AppCreateMenu(
        onNuevaTarea: onNuevaTarea,
        onNuevaMateria: onNuevaMateria,
      ),
    );
  }

  Future<void> _regenerar(BuildContext context, TareaPriorizada item) async {
    final tareas = context.read<TareasProvider>();
    final mensajero = ScaffoldMessenger.of(context);

    try {
      await tareas.regenerarAnalisis(item.tarea);

      if (!mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(
          content: Text('Análisis de IA actualizado correctamente.'),
        ),
      );
    } on IAException catch (e) {
      if (!mensajero.mounted) return;

      mensajero.showSnackBar(SnackBar(content: Text(e.mensaje)));
    } catch (_) {
      if (!mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo actualizar el análisis de IA. '
            'Intenta nuevamente.',
          ),
        ),
      );
    }
  }

  Widget _cuerpo(
    BuildContext context,
    PrioridadesProvider p,
    TareasProvider tareas,
    bool vacio,
  ) {
    if (p.cargando) return const Center(child: CircularProgressIndicator());
    if (p.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(p.error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (vacio) return const _Vacio();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
      itemCount: p.prioridades.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          final tema = Theme.of(context);

          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TU ESPACIO ACADÉMICO',
                  style: tema.textTheme.labelMedium?.copyWith(
                    color: AppColors.deepSage,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 8),

                Text('Tus prioridades.', style: tema.textTheme.headlineLarge),

                const SizedBox(height: 8),

                Text(
                  'Un paso a la vez, a tu ritmo.',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.prioridades.length == 1
                            ? '1 tarea pendiente'
                            : '${p.prioridades.length} tareas pendientes',
                        style: tema.textTheme.bodySmall,
                      ),
                    ),
                    const Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: AppColors.deepSage,
                    ),
                    const SizedBox(width: 6),
                    Text('Orden inteligente', style: tema.textTheme.labelSmall),
                  ],
                ),
              ],
            ),
          );
        }

        final item = p.prioridades[i - 1];

        return TareaPriorizadaCard(
          key: ValueKey(item.tarea.id),
          item: item,
          onCompletar: () => _completar(context, p, item),
          onEditar: () => onEditar(item.tarea),
          onEliminar: () => _eliminar(context, item),
          onRegenerar: () => _regenerar(context, item),
          onVerRecursos: () => onVerRecomendaciones(item.tarea),
          regenerando: tareas.estaRegenerando(item.tarea.id),
          segundosEsperaIA: tareas.segundosEsperaIA,
          servidorOcupadoIA: tareas.servidorOcupadoIA,
        );
      },
    );
  }

  Future<void> _eliminar(BuildContext context, TareaPriorizada item) async {
    final tareas = context.read<TareasProvider>();
    final mensajero = ScaffoldMessenger.of(context);

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Deseas eliminar "${item.tarea.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await tareas.eliminar(item.tarea.id);

      if (!mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(content: Text('Tarea eliminada correctamente.')),
      );
    } catch (_) {
      if (!mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar la tarea.')),
      );
    }
  }

  Future<void> _completar(
    BuildContext context,
    PrioridadesProvider p,
    TareaPriorizada item,
  ) async {
    final mensajero = ScaffoldMessenger.of(context);
    try {
      await p.completar(item.tarea.id);
      mensajero.showSnackBar(
        SnackBar(content: Text('Tarea completada: "${item.tarea.titulo}".')),
      );
    } catch (_) {
      mensajero.showSnackBar(
        const SnackBar(
          content: Text('No se pudo completar la tarea. Intenta de nuevo.'),
        ),
      );
    }
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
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
                Icons.task_alt,
                size: 40,
                color: AppColors.deepSage,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Un espacio para empezar.',
              style: tema.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'No tienes tareas pendientes.',
              style: tema.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Cuando estés listo, utiliza el botón Crear '
              'para organizar tus responsabilidades.',
              style: tema.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
