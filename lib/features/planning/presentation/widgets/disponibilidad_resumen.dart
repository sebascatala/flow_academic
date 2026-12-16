import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import '../../domain/entities/disponibilidad_semanal.dart';

class DisponibilidadResumen extends StatelessWidget {
  const DisponibilidadResumen({
    super.key,
    required this.disponibilidad,
  });

  final DisponibilidadSemanal disponibilidad;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final total = disponibilidad.minutosSemanales;
    final horas = total ~/ 60;
    final minutos = total % 60;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(AppSpacing.lg),

      decoration: BoxDecoration(
        color: AppColors.softSage,

        borderRadius: BorderRadius.circular(
          AppSpacing.radiusLarge,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'DISPONIBILIDAD SEMANAL',

            style: tema.labelMedium?.copyWith(
              color: AppColors.deepSage,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            '$horas h${minutos > 0 ? ' $minutos min' : ''}',

            style: tema.headlineLarge?.copyWith(
              color: AppColors.deepSage,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            '${disponibilidad.diasDisponibles} '
                'de 7 días disponibles',

            style: tema.bodyMedium?.copyWith(
              color: AppColors.deepSage,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          Row(
            children: List.generate(7, (index) {
              final disponible = disponibilidad
                  .franjasDe(index + 1)
                  .isNotEmpty;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                  ),

                  child: Column(
                    children: [
                      Container(
                        height: 8,

                        decoration: BoxDecoration(
                          color: disponible
                              ? AppColors.sage
                              : AppColors.white,

                          borderRadius:
                          BorderRadius.circular(4),
                        ),
                      ),

                      const SizedBox(
                        height: AppSpacing.sm,
                      ),

                      Text(
                        ['L', 'M', 'X', 'J', 'V', 'S', 'D']
                        [index],

                        style: tema.labelSmall,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}