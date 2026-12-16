import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import '../../domain/entities/franja_horaria.dart';
import '../../domain/services/validador_disponibilidad.dart';

class FranjaHorariaDialog extends StatefulWidget {
  const FranjaHorariaDialog({
    super.key,
    required this.dia,
    required this.existentes,
  });

  final String dia;
  final List<FranjaHoraria> existentes;

  @override
  State<FranjaHorariaDialog> createState() =>
      _FranjaHorariaDialogState();
}

class _FranjaHorariaDialogState
    extends State<FranjaHorariaDialog> {

  int _inicio = 480;
  int _fin = 600;

  String? _error;

  Future<void> _seleccionarHora(bool esInicio) async {
    final actual = esInicio ? _inicio : _fin;

    final seleccion = await showTimePicker(
      context: context,

      initialTime: TimeOfDay(
        hour: actual == 1440 ? 0 : actual ~/ 60,
        minute: actual % 60,
      ),

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),

          child: child!,
        );
      },
    );

    if (seleccion == null || !mounted) return;

    final minutos =
        seleccion.hour * 60 + seleccion.minute;

    setState(() {
      if (esInicio) {
        _inicio = minutos;
      } else {
        _fin = minutos == 0 ? 1440 : minutos;
      }

      _error = null;
    });
  }

  void _confirmar() {
    final error = ValidadorDisponibilidad.validarFranja(
      inicio: _inicio,
      fin: _fin,
      existentes: widget.existentes,
    );

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.pop(
      context,

      FranjaHoraria(
        inicioMinutos: _inicio,
        finMinutos: _fin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Horario del ${widget.dia.toLowerCase()}'),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            const Text(
              'Selecciona un momento en el que puedas '
                  'dedicar tiempo a tus tareas.',
            ),

            const SizedBox(height: AppSpacing.lg),

            _selector(
              titulo: 'Desde',
              minutos: _inicio,
              onTap: () => _seleccionarHora(true),
            ),

            const SizedBox(height: AppSpacing.md),

            _selector(
              titulo: 'Hasta',
              minutos: _fin,
              onTap: () => _seleccionarHora(false),
            ),

            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),

              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),

        FilledButton(
          onPressed: _confirmar,
          child: const Text('Añadir'),
        ),
      ],
    );
  }

  Widget _selector({
    required String titulo,
    required int minutos,
    required VoidCallback onTap,
  }) {
    return OutlinedButton(
      onPressed: onTap,

      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),

        child: Row(
          children: [
            const Icon(Icons.schedule_rounded),

            const SizedBox(width: AppSpacing.sm),

            Expanded(child: Text(titulo)),

            Text(
              FranjaHoraria.formatearHora(minutos),
            ),
          ],
        ),
      ),
    );
  }
}