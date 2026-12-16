import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/features/onboarding/'
    'presentation/pages/onboarding_gate.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

import '../providers/auth_provider.dart';
import 'login_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.paginaPrincipal,
  });

  final Widget paginaPrincipal;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<void> _sesion;

  @override
  void initState() {
    super.initState();

    _sesion = context
        .read<AuthProvider>()
        .cargarSesion();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _sesion,

      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.white,

            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.sage,
              ),
            ),
          );
        }

        final usuario =
            context.watch<AuthProvider>().usuario;

        if (usuario == null) {
          return const LoginPage();
        }

        return OnboardingGate(
          key: ValueKey(usuario.id),
          usuarioId: usuario.id,
          paginaPrincipal: widget.paginaPrincipal,
        );
      },
    );
  }
}