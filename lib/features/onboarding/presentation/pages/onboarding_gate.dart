import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

import '../../data/onboarding_storage.dart';
import 'onboarding_page.dart';

class OnboardingGate extends StatefulWidget {
  const OnboardingGate({
    super.key,
    required this.usuarioId,
    required this.paginaPrincipal,
  });

  final String usuarioId;
  final Widget paginaPrincipal;

  @override
  State<OnboardingGate> createState() =>
      _OnboardingGateState();
}

class _OnboardingGateState
    extends State<OnboardingGate> {
  final _storage = OnboardingStorage();

  bool _cargando = true;
  bool _completado = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();

    _consultar();
  }

  Future<void> _consultar() async {
    setState(() {
      _cargando = true;
      _error = false;
    });

    try {
      final completado = await _storage.completado(
        widget.usuarioId,
      );

      if (!mounted) return;

      setState(() {
        _completado = completado;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  Future<void> _finalizar() async {
    await _storage.marcarCompletado(
      widget.usuarioId,
    );

    if (!mounted) return;

    setState(() {
      _completado = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        backgroundColor: AppColors.white,

        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.sage,
          ),
        ),
      );
    }

    if (_error) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppColors.sage,
                  size: 40,
                ),

                const SizedBox(height: 16),

                const Text(
                  'No pudimos recuperar tus preferencias.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                OutlinedButton(
                  onPressed: _consultar,
                  child: const Text('Reintentar'),
                ),

                TextButton(
                  onPressed: () {
                    setState(() {
                      _error = false;
                      _completado = true;
                    });
                  },

                  child: const Text(
                    'Continuar sin introducción',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_completado) {
      return widget.paginaPrincipal;
    }

    return OnboardingPage(
      onFinalizar: _finalizar,
    );
  }
}