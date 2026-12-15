import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum _OpcionCreacion { tarea, materia }

class AppCreateMenu extends StatelessWidget {
  const AppCreateMenu({
    super.key,
    required this.onNuevaTarea,
    required this.onNuevaMateria,
  });

  final VoidCallback onNuevaTarea;
  final VoidCallback onNuevaMateria;

  Future<void> _mostrarMenu(BuildContext context) async {
    final boton = context.findRenderObject() as RenderBox;

    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;

    final posicion = boton.localToGlobal(Offset.zero, ancestor: overlay);

    final opcion = await showMenu<_OpcionCreacion>(
      context: context,
      color: AppColors.surface,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      constraints: const BoxConstraints(minWidth: 260, maxWidth: 320),
      position: RelativeRect.fromLTRB(
        posicion.dx,
        posicion.dy - 180,
        overlay.size.width - posicion.dx - boton.size.width,
        overlay.size.height - posicion.dy + 12,
      ),
      items: const [
        PopupMenuItem(
          value: _OpcionCreacion.tarea,
          height: 76,
          child: _OpcionMenu(
            icono: Icons.assignment_outlined,
            titulo: 'Nueva tarea',
            descripcion: 'Organiza una responsabilidad',
          ),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: _OpcionCreacion.materia,
          height: 76,
          child: _OpcionMenu(
            icono: Icons.menu_book_outlined,
            titulo: 'Nueva materia',
            descripcion: 'Amplía tu espacio académico',
          ),
        ),
      ],
    );

    if (!context.mounted) return;

    switch (opcion) {
      case _OpcionCreacion.tarea:
        onNuevaTarea();
        break;

      case _OpcionCreacion.materia:
        onNuevaMateria();
        break;

      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        return FloatingActionButton.extended(
          onPressed: () => _mostrarMenu(context),
          icon: const Icon(Icons.add),
          label: const Text('Crear'),
          tooltip: 'Crear tarea o materia',
        );
      },
    );
  }
}

class _OpcionMenu extends StatelessWidget {
  const _OpcionMenu({
    required this.icono,
    required this.titulo,
    required this.descripcion,
  });

  final IconData icono;
  final String titulo;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.softSage,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icono, color: AppColors.deepSage, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: tema.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                descripcion,
                style: tema.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
