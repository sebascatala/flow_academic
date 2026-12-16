import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

class RecomendacionFiltros extends StatelessWidget {
  const RecomendacionFiltros({
    super.key,
    required this.tipos,
    required this.seleccionado,
    required this.onSeleccionar,
  });

  final List<String> tipos;

  final String? seleccionado;

  final ValueChanged<String?> onSeleccionar;

  static String normalizarTipo(String tipo) {
    final valor = tipo.trim().toLowerCase();

    switch (valor) {
      case 'video':
      case 'videos':
      case 'vídeo':
      case 'youtube':
        return 'Videos';

      case 'article':
      case 'articulo':
      case 'artículo':
      case 'artículos':
        return 'Artículos';

      case 'documentation':
      case 'documentacion':
      case 'documentación':
        return 'Documentación';

      case 'tutorial':
      case 'tutoriales':
        return 'Tutoriales';

      case 'exercise':
      case 'ejercicio':
      case 'practica':
      case 'práctica':
        return 'Práctica';

      case 'book':
      case 'libro':
      case 'libros':
        return 'Libros';

      case '':
        return 'Otros';

      default:
        return valor[0].toUpperCase() +
            valor.substring(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _filtro(
          'Todos',
          seleccionado == null,
              () => onSeleccionar(null),
        ),

        for (final tipo in tipos)
          _filtro(
            tipo,
            seleccionado == tipo,
                () => onSeleccionar(tipo),
          ),
      ],
    );
  }

  Widget _filtro(
      String titulo,
      bool activo,
      VoidCallback onTap,
      ) {
    return ChoiceChip(
      label: Text(titulo),
      selected: activo,
      showCheckmark: false,
      selectedColor: AppColors.deepSage,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        color: activo
            ? AppColors.white
            : AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
      side: BorderSide(
        color: activo
            ? AppColors.deepSage
            : AppColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      onSelected: (_) => onTap(),
    );
  }
}