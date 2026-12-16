import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/widgets/app_brand.dart';

import '../widgets/onboarding_slide.dart';
import '../widgets/onboarding_indicator.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.onFinalizar,
  });

  final Future<void> Function() onFinalizar;

  @override
  State<OnboardingPage> createState() =>
      _OnboardingPageState();
}

class _OnboardingPageState
    extends State<OnboardingPage> {
  final _controller = PageController();

  int _actual = 0;

  bool _finalizando = false;

  static const _slides = [
    OnboardingSlide(
      indice: 0,
      titulo: 'Todo comienza con el orden.',
      descripcion:
      'Organiza tus materias y reúne tus '
          'responsabilidades académicas en un solo lugar.',
    ),

    OnboardingSlide(
      indice: 1,
      titulo: 'Un paso a la vez.',
      descripcion:
      'Descubre qué tareas necesitan tu atención '
          'mediante la priorización inteligente.',
    ),

    OnboardingSlide(
      indice: 2,
      titulo: 'Aprende a tu ritmo.',
      descripcion:
      'Explora recursos relacionados con tus tareas '
          'y encuentra nuevas formas de comprender.',
    ),
  ];

  bool get _ultima => _actual == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    if (_finalizando) return;

    if (_ultima) {
      await _finalizar();
      return;
    }

    await _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _finalizar() async {
    if (_finalizando) return;

    setState(() {
      _finalizando = true;
    });

    try {
      await widget.onFinalizar();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No pudimos guardar tu preferencia. '
                'Inténtalo nuevamente.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _finalizando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 480,
            ),

            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                24, 24, 24, 24,
              ),

              child: Column(
                children: [
                  _encabezado(),

                  const SizedBox(height: 24),

                  Expanded(
                    child: PageView(
                      controller: _controller,

                      onPageChanged: (indice) {
                        setState(() {
                          _actual = indice;
                        });
                      },

                      children: _slides,
                    ),
                  ),

                  const SizedBox(height: 24),

                  OnboardingIndicator(
                    total: _slides.length,
                    actual: _actual,
                  ),

                  const SizedBox(height: 32),

                  _acciones(),

                  const SizedBox(height: 16),

                  Text(
                    'Todo fluye cuando hay orden.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _encabezado() {
    return Row(
      children: [
        const Expanded(
          child: AppBrand(),
        ),

        Text(
          '${_actual + 1} de ${_slides.length}',
          style: const TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _acciones() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        FilledButton(
          onPressed: _finalizando
              ? null
              : _continuar,

          style: FilledButton.styleFrom(
            minimumSize: const Size(
              double.infinity,
              54,
            ),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          child: _finalizando
              ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.white,
            ),
          )
              : Text(
            _ultima
                ? 'Comenzar'
                : 'Continuar',
          ),
        ),

        const SizedBox(height: 8),

        if (!_ultima)
          TextButton(
            onPressed: _finalizando
                ? null
                : _finalizar,

            child: const Text(
              'Omitir introducción',
            ),
          )
        else
          TextButton(
            onPressed: _finalizando
                ? null
                : () {
              _controller.previousPage(
                duration: const Duration(
                  milliseconds: 300,
                ),
                curve: Curves.easeInOut,
              );
            },

            child: const Text('Volver'),
          ),
      ],
    );
  }
}