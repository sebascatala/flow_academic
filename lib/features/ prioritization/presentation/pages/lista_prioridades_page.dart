import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flow_academic/features/ prioritization/domain/entities/tarea_priorizada.dart';
import '../providers/prioridades_provider.dart';
import '../widgets/tarea_priorizada_card.dart';
import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';
import '../../domain/exceptions/ia_exception.dart';

class ListaPrioridadesPage extends StatelessWidget {
  const ListaPrioridadesPage({
    super.key,
    required this.onNuevaTarea,
    required this.onEditar,
    required this.onVerRecomendaciones,
    this.titulo = 'Prioridades',
    this.acciones = const [],
  });

  final VoidCallback onNuevaTarea;
  final void Function(Tarea tarea) onEditar;
  final void Function(Tarea tarea) onVerRecomendaciones;
  final String titulo;
  final List<Widget> acciones;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PrioridadesProvider>();
    final tareas = context.watch<TareasProvider>();
    final vacio = !p.cargando && p.error == null && p.prioridades.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(titulo), actions: acciones),
      body: _cuerpo(context, p, tareas, vacio),
      floatingActionButton: vacio
          ? null
          : FloatingActionButton.extended(
        onPressed: onNuevaTarea,
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
    );
  }

  Future<void> _regenerar(
      BuildContext context,
      TareaPriorizada item,
      ) async {
    final tareas = context.read<TareasProvider>();
    final mensajero = ScaffoldMessenger.of(context);

    try {
      await tareas.regenerarAnalisis(item.tarea);

      if (!mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(
          content: Text(
            'Análisis de IA actualizado correctamente.',
          ),
        ),
      );

    } on IAException catch (e) {
      if (!mensajero.mounted) return;

      mensajero.showSnackBar(
        SnackBar(
          content: Text(e.mensaje),
        ),
      );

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

  Widget _cuerpo(BuildContext context, PrioridadesProvider p, TareasProvider tareas, bool vacio) {
    if (p.cargando) return const Center(child: CircularProgressIndicator());
    if (p.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(p.error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (vacio) return _Vacio(onNuevaTarea: onNuevaTarea);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: p.prioridades.length,
      itemBuilder: (context, i) {
        final item = p.prioridades[i];

        return Column(
          key: ValueKey(item.tarea.id),
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TareaPriorizadaCard(
              item: item,
              onCompletar: () => _completar(context, p, item),
              onEditar: () => onEditar(item.tarea),
              onEliminar: () => _eliminar(context, item),
              onRegenerar: () => _regenerar(context, item),
              regenerando: tareas.estaRegenerando(item.tarea.id),
              segundosEsperaIA: tareas.segundosEsperaIA,
              servidorOcupadoIA: tareas.servidorOcupadoIA,
            ),
            TextButton.icon(
              onPressed: () => onVerRecomendaciones(item.tarea),
              icon: const Icon(Icons.school_outlined),
              label: const Text('Ver recursos'),
            ),
          ],
        );
      },
    );
  }
  Future<void> _eliminar(
      BuildContext context,
      TareaPriorizada item,
      ) async {
    final tareas = context.read<TareasProvider>();
    final mensajero = ScaffoldMessenger.of(context);

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text(
          '¿Deseas eliminar "${item.tarea.titulo}"?',
        ),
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
        const SnackBar(
          content: Text('Tarea eliminada correctamente.'),
        ),
      );
    } catch (_) {
      if (!mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(
          content: Text('No se pudo eliminar la tarea.'),
        ),
      );
    }
  }
  Future<void> _completar(
      BuildContext context, PrioridadesProvider p, TareaPriorizada item) async {
    final mensajero = ScaffoldMessenger.of(context);
    try {
      await p.completar(item.tarea.id);
      mensajero.showSnackBar(
        SnackBar(content: Text('Tarea completada: "${item.tarea.titulo}".')),
      );
    } catch (_) {
      mensajero.showSnackBar(
        const SnackBar(
            content: Text('No se pudo completar la tarea. Intenta de nuevo.')),
      );
    }
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.onNuevaTarea});
  final VoidCallback onNuevaTarea;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.task_alt, size: 64),
            const SizedBox(height: 16),
            Text('No tienes tareas pendientes',
                style: tema.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Cuando registres una tarea, aquí verás cuál atender primero.',
                style: tema.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onNuevaTarea,
              child: const Text('Nueva tarea'),
            ),
          ],
        ),
      ),
    );
  }
}