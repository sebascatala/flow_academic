import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'app_brand.dart';

enum AppSection {
  prioridades,
  materias,
  calendario,
  perfil,
}

class AppNavigation extends StatelessWidget {
  const AppNavigation({
    super.key,
    required this.selectedSection,
    required this.onSelected,
    required this.onLogout,
    required this.isDesktop,
  });

  final AppSection selectedSection;
  final ValueChanged<AppSection> onSelected;
  final VoidCallback onLogout;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return isDesktop
        ? _desktopNavigation(context)
        : _mobileNavigation();
  }

  Widget _desktopNavigation(BuildContext context) {
    return Container(
      width: 260,

      decoration: const BoxDecoration(
        color: AppColors.white,

        border: Border(
          right: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),

      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                20, 28, 16, 32,
              ),

              child: AppBrand(),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
              ),

              child: Text(
                'ESPACIO ACADÉMICO',

                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            const SizedBox(height: 16),

            _destination(
              section: AppSection.prioridades,
              icon: Icons.checklist_rounded,
              label: 'Prioridades',
            ),

            _destination(
              section: AppSection.materias,
              icon: Icons.menu_book_outlined,
              label: 'Materias',
            ),

            _destination(
              section: AppSection.calendario,
              icon: Icons.calendar_month_outlined,
              label: 'Calendario',
            ),

            const Spacer(),

            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
              ),

              child: Divider(),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
              ),

              child: Text(
                'ESPACIO PERSONAL',

                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            const SizedBox(height: 8),

            _destination(
              section: AppSection.perfil,
              icon: Icons.person_outline_rounded,
              label: 'Mi perfil',
            ),

            Padding(
              padding: const EdgeInsets.all(12),

              child: ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.textSecondary,
                ),

                title: const Text('Cerrar sesión'),

                onTap: onLogout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _destination({
    required AppSection section,
    required IconData icon,
    required String label,
  }) {
    final selected = selectedSection == section;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),

      child: Material(
        color: selected
            ? AppColors.softSage
            : Colors.transparent,

        borderRadius: BorderRadius.circular(8),

        child: ListTile(
          selected: selected,
          selectedColor: AppColors.deepSage,
          iconColor: AppColors.textSecondary,
          textColor: AppColors.textSecondary,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),

          leading: Icon(icon),

          title: Text(
            label,

            style: TextStyle(
              fontWeight: selected
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),

          onTap: () => onSelected(section),
        ),
      ),
    );
  }

  Widget _mobileNavigation() {
    return NavigationBar(
      height: 72,
      elevation: 0,

      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.softSage,

      selectedIndex: selectedSection.index,

      onDestinationSelected: (index) {
        onSelected(AppSection.values[index]);
      },

      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.checklist_rounded),
          label: 'Prioridades',
        ),

        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          selectedIcon: Icon(Icons.menu_book),
          label: 'Materias',
        ),

        NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          selectedIcon: Icon(Icons.calendar_month),
          label: 'Calendario',
        ),

        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Perfil',
        ),
      ],
    );
  }
}