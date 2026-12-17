import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({
    super.key,
    required this.total,
    required this.actual,
  });

  final int total;
  final int actual;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Pantalla ${actual + 1} de $total',

      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: const Duration(
                milliseconds: 250,
              ),

              curve: Curves.easeInOut,

              margin: const EdgeInsets.symmetric(
                horizontal: 4,
              ),

              width: i == actual ? 28 : 8,
              height: 8,

              decoration: BoxDecoration(
                color: i == actual
                    ? AppColors.sage
                    : AppColors.border,

                borderRadius: BorderRadius.circular(20),
              ),
            ),
        ],
      ),
    );
  }
}