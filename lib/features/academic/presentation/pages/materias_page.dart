import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flow_academic/core/widgets/confirmar_dialogo.dart';

import '../../domain/entities/materia.dart';
import '../providers/materias_provider.dart';
import 'materia_form_page.dart';

class MateriasPage extends StatelessWidget {
  const MateriasPage({super.key});

  void _nueva(BuildContext context) {
    final provider = context.read<MateriasProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MateriaFormPage(onGuardar: provider.crear),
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
          content: Text('No se pudo eliminar la materia. Intenta de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MateriasProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mis materias')),
      body: _cuerpo(context, p),
      floatingActionButton: p.materias.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _nueva(context),
              icon: const Icon(Icons.add),
              label: const Text('Nueva materia'),
            ),
    );
  }

  Widget _cuerpo(BuildContext context, MateriasProvider p) {
    if (p.cargando) return const Center(child: CircularProgressIndicator());

    if (p.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(p.error!, textAlign: TextAlign.center),
        ),
      );
    }

    if (p.materias.isEmpty) {
      final tema = Theme.of(context).textTheme;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.menu_book_outlined, size: 64),
              const SizedBox(height: 16),
              Text(
                'Aún no tienes materias',
                style: tema.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Registra tus materias para poder crear tareas.',
                style: tema.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => _nueva(context),
                child: const Text('Nueva materia'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: p.materias.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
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
