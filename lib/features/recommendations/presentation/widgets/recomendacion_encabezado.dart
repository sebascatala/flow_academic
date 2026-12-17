import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/widgets/app_form_header.dart';

class RecomendacionEncabezado extends StatelessWidget {
  const RecomendacionEncabezado({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppFormHeader(
      icono: Icons.menu_book_outlined,
      etiqueta: 'APRENDE A TU RITMO',
      titulo: 'Explora. Aprende. Avanza.',
      descripcion:
      'Recursos seleccionados para acompañar '
          'tu aprendizaje.',
    );
  }
}