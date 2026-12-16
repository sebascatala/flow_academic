import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_spacing.dart';

class PerfilSeccion extends StatelessWidget {
  const PerfilSeccion({
    super.key,
    required this.titulo,
    required this.children,
  });

  final String titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Text(
          titulo,

          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        Card(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}