import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';
import 'package:flow_academic/core/theme/tarea_colores.dart';

import 'package:flow_academic/core/widgets/app_form_section.dart';

class TareaPlanificacion extends StatelessWidget {
  const TareaPlanificacion({
    super.key,
    required this.horasController,
    required this.minutosController,
    required this.colorId,
    required this.permiteFragmentacion,
    required this.habilitado,
    required this.onColorChanged,
    required this.onFragmentacionChanged,
  });

  final TextEditingController horasController;
  final TextEditingController minutosController;

  final String? colorId;
  final bool permiteFragmentacion;
  final bool habilitado;

  final ValueChanged<String?> onColorChanged;
  final ValueChanged<bool> onFragmentacionChanged;

  String? _validarHoras(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return null;
    }

    final horas = int.tryParse(valor.trim());

    if (horas == null || horas < 0) {
      return 'Valor inválido';
    }

    if (horas > 999) {
      return 'Máximo 999 h';
    }

    return null;
  }

  String? _validarMinutos(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return null;
    }

    final minutos = int.tryParse(valor.trim());

    if (minutos == null ||
        minutos < 0 ||
        minutos > 59) {
      return 'Entre 0 y 59';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return AppFormSection(
      icono: Icons.schedule_rounded,
      titulo: 'Planificación',
      descripcion:
      'Dale a esta tarea el tiempo que necesita.',
      children: [
        Text(
          'Duración estimada',
          style: tema.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: horasController,
                enabled: habilitado,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,

                decoration: const InputDecoration(
                  labelText: 'Horas',
                  hintText: '0',
                  suffixText: 'h',
                ),

                validator: _validarHoras,
              ),
            ),

            const SizedBox(width: AppSpacing.md),

            Expanded(
              child: TextFormField(
                controller: minutosController,
                enabled: habilitado,
                keyboardType: TextInputType.number,

                decoration: const InputDecoration(
                  labelText: 'Minutos',
                  hintText: '0',
                  suffixText: 'min',
                ),

                validator: _validarMinutos,
              ),
            ),
          ],
        ),

        Text(
          'Indica cuánto tiempo necesitas para '
              'completar la tarea. Puedes dejarlo vacío '
              'si todavía no conoces su duración.',

          style: tema.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        const Divider(),

        Text(
          'Color en el calendario',
          style: tema.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _colorAutomatico(),

            ...TareaColores.paleta.entries.map(
                  (entrada) => _opcionColor(
                id: entrada.key,
                color: entrada.value,
              ),
            ),
          ],
        ),

        Text(
          colorId == null
              ? 'FlowAcademic asignará un color '
              'automáticamente.'
              : 'Color seleccionado: '
              '${TareaColores.nombres[colorId] ?? colorId}',

          style: tema.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        const Divider(),

        SwitchListTile(
          contentPadding: EdgeInsets.zero,

          value: permiteFragmentacion,

          onChanged: habilitado
              ? onFragmentacionChanged
              : null,

          title: const Text(
            'Dividir en varias sesiones',
          ),

          subtitle: Text(
            permiteFragmentacion
                ? 'Distribuye el trabajo entre '
                'diferentes momentos disponibles.'
                : 'Reserva una única sesión continua.',
          ),
        ),

        _vistaPrevia(context),
      ],
    );
  }

  Widget _colorAutomatico() {
    final seleccionado = colorId == null;

    return Tooltip(
      message: 'Color automático',

      child: Semantics(
        label: 'Color automático',
        selected: seleccionado,
        button: true,

        child: InkWell(
          borderRadius: BorderRadius.circular(28),

          onTap: habilitado
              ? () => onColorChanged(null)
              : null,

          child: Container(
            width: 48,
            height: 48,

            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceSecondary,

              border: Border.all(
                color: seleccionado
                    ? AppColors.deepSage
                    : AppColors.border,

                width: seleccionado ? 2 : 1,
              ),
            ),

            child: Icon(
              Icons.auto_awesome,
              color: AppColors.deepSage,
              size: 21,
            ),
          ),
        ),
      ),
    );
  }

  Widget _opcionColor({
    required String id,
    required Color color,
  }) {
    final seleccionado = colorId == id;

    final nombre =
        TareaColores.nombres[id] ?? id;

    return Tooltip(
      message: nombre,

      child: Semantics(
        label: nombre,
        selected: seleccionado,
        button: true,

        child: InkWell(
          borderRadius: BorderRadius.circular(28),

          onTap: habilitado
              ? () => onColorChanged(id)
              : null,

          child: Container(
            width: 48,
            height: 48,

            padding: const EdgeInsets.all(4),

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              border: Border.all(
                color: seleccionado
                    ? AppColors.deepSage
                    : Colors.transparent,

                width: 2,
              ),
            ),

            child: Container(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),

              child: seleccionado
                  ? const Icon(
                Icons.check_rounded,
                color: AppColors.textPrimary,
                size: 20,
              )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _vistaPrevia(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        horasController,
        minutosController,
      ]),

      builder: (context, child) {
        final horas =
            int.tryParse(horasController.text) ?? 0;

        final minutos =
            int.tryParse(minutosController.text) ?? 0;

        final total = horas * 60 + minutos;

        final valido = horas >= 0 &&
            horas <= 999 &&
            minutos >= 0 &&
            minutos <= 59 &&
            total > 0;

        final color = TareaColores.obtener(
          colorId,
          'vista-previa',
        );

        final tema = Theme.of(context).textTheme;

        final String duracion;

        if (!valido) {
          duracion = 'Duración sin definir';
        } else if (horas == 0) {
          duracion = '$minutos min';
        } else if (minutos == 0) {
          duracion = '$horas h';
        } else {
          duracion = '$horas h $minutos min';
        }

        return Container(
          padding: const EdgeInsets.all(
            AppSpacing.md,
          ),

          decoration: BoxDecoration(
            color: AppColors.surfaceSecondary,

            borderRadius: BorderRadius.circular(
              AppSpacing.radiusMedium,
            ),
          ),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              Text(
                'VISTA PREVIA',

                style: tema.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(
                height: AppSpacing.md,
              ),

              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(
                  AppSpacing.md,
                ),

                decoration: BoxDecoration(
                  color: color,

                  borderRadius:
                  BorderRadius.circular(
                    AppSpacing.radiusSmall,
                  ),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.textPrimary,
                    ),

                    const SizedBox(
                      width: AppSpacing.sm,
                    ),

                    Expanded(
                      child: Text(
                        duracion,

                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: AppSpacing.sm,
              ),

              Text(
                permiteFragmentacion
                    ? 'Planificación flexible'
                    : 'Sesión continua',

                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}