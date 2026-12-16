import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/widgets/app_form_header.dart';

class DisponibilidadEncabezado extends StatelessWidget {
  const DisponibilidadEncabezado({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppFormHeader(
      icono: Icons.calendar_month_outlined,
      etiqueta: 'ENCUENTRA TU RITMO',
      titulo: 'Tu disponibilidad.',
      descripcion:
      'Organiza tu semana respetando tu tiempo '
          'personal. FlowAcademic distribuirá tus '
          'tareas en los momentos que elijas.',
    );
  }
}