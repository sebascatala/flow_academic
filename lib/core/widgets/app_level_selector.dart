import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppLevelSelector extends FormField<int> {
  AppLevelSelector({
    super.key,
    required String titulo,
    required List<String> niveles,
    required int? valor,
    required ValueChanged<int> onChanged,
    FormFieldValidator<int>? validator,
    bool habilitado = true,
  }) : assert(niveles.length == 5),
        super(
        initialValue: valor,
        validator: validator,
        enabled: habilitado,
        builder: (campo) {
          final context = campo.context;
          final tema = Theme.of(context).textTheme;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: tema.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  for (int i = 1; i <= 5; i++) ...[
                    if (i > 1)
                      const SizedBox(
                        width: AppSpacing.sm,
                      ),

                    Expanded(
                      child: Semantics(
                        selected: campo.value == i,
                        label: '$titulo: nivel $i, '
                            '${niveles[i - 1]}',
                        button: true,
                        child: Material(
                          color: campo.value == i
                              ? AppColors.deepSage
                              : AppColors.surfaceSecondary,
                          borderRadius:
                          BorderRadius.circular(8),
                          child: InkWell(
                            borderRadius:
                            BorderRadius.circular(8),
                            onTap: habilitado
                                ? () {
                              campo.didChange(i);
                              onChanged(i);
                            }
                                : null,
                            child: Container(
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.circular(8),
                                border: Border.all(
                                  color: campo.value == i
                                      ? AppColors.deepSage
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(
                                '$i',
                                style: tema.titleMedium
                                    ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: campo.value == i
                                      ? AppColors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      niveles.first,
                      style: tema.bodySmall,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      niveles.last,
                      textAlign: TextAlign.end,
                      style: tema.bodySmall,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              Text(
                campo.value == null
                    ? 'Selecciona un nivel'
                    : 'Nivel ${campo.value} · '
                    '${niveles[campo.value! - 1]}',
                style: tema.bodySmall?.copyWith(
                  color: AppColors.deepSage,
                  fontWeight: FontWeight.w600,
                ),
              ),

              if (campo.hasError) ...[
                const SizedBox(height: AppSpacing.sm),

                Text(
                  campo.errorText!,
                  style: tema.bodySmall?.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
            ],
          );
        },
      );
}