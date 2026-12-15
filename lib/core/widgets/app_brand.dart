import 'package:material_ui/material_ui.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';

class AppBrand extends StatelessWidget {
  const AppBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(AppAssets.logo, width: 36, height: 36, fit: BoxFit.contain),
        const SizedBox(width: 12),
        const Text(
          'FlowAcademic.',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.8,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
