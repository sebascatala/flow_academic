import 'package:material_ui/material_ui.dart';

import 'app_navigation.dart';
import 'app_brand.dart';
import '../theme/app_colors.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.prioridades,
    required this.materias,
    required this.calendario,
    required this.onLogout,
    this.floatingActionButton,
  });

  final Widget prioridades;
  final Widget materias;
  final Widget calendario;
  final VoidCallback onLogout;
  final Widget? floatingActionButton;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppSection _selectedSection = AppSection.prioridades;

  static const double desktopBreakpoint = 900;

  void _seleccionar(AppSection section) {
    if (_selectedSection == section) return;

    setState(() {
      _selectedSection = section;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= desktopBreakpoint;

        final navigation = AppNavigation(
          selectedSection: _selectedSection,
          onSelected: _seleccionar,
          onLogout: widget.onLogout,
          isDesktop: isDesktop,
        );

        return Scaffold(
          backgroundColor: AppColors.background,

          appBar: isDesktop
              ? null
              : AppBar(
                  title: const AppBrand(),
                  actions: [
                    IconButton(
                      tooltip: 'Cerrar sesión',
                      icon: const Icon(Icons.logout_rounded),
                      onPressed: widget.onLogout,
                    ),
                  ],
                ),

          body: Row(
            children: [
              if (isDesktop) navigation,

              Expanded(
                key: const ValueKey('app-content'),
                child: IndexedStack(
                  index: _selectedSection.index,
                  children: [
                    widget.prioridades,
                    widget.materias,
                    widget.calendario,
                  ],
                ),
              ),
            ],
          ),

          bottomNavigationBar: isDesktop ? null : navigation,

          floatingActionButton: widget.floatingActionButton,
        );
      },
    );
  }
}
