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
    required this.perfil,
    required this.onLogout,
    this.floatingActionButton,
  });

  final Widget prioridades;
  final Widget materias;
  final Widget calendario;
  final Widget perfil;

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
        final isDesktop =
            constraints.maxWidth >= desktopBreakpoint;

        final esPerfil =
            _selectedSection == AppSection.perfil;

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
              if (!esPerfil)
                IconButton(
                  tooltip: 'Cerrar sesión',

                  icon: const Icon(
                    Icons.logout_rounded,
                  ),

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
                    widget.perfil,
                  ],
                ),
              ),
            ],
          ),

          bottomNavigationBar:
          isDesktop ? null : navigation,

          floatingActionButton: esPerfil
              ? null
              : widget.floatingActionButton,
        );
      },
    );
  }
}