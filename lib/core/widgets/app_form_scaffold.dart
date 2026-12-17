import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

import 'app_background.dart';
import 'app_brand.dart';

class AppFormScaffold extends StatelessWidget {
  const AppFormScaffold({
    super.key,
    required this.formKey,
    required this.children,
    this.guardando = false,
  });

  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final bool guardando;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !guardando,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !guardando,
          title: const AppBrand(),
        ),
        body: AppBackground(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.formMaxWidth,
                ),
                child: Form(
                  key: formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}