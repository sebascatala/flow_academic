import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';
import 'package:flow_academic/core/widgets/app_background.dart';
import 'package:flow_academic/core/widgets/app_content.dart';

import '../../domain/entities/franja_horaria.dart';

import '../providers/disponibilidad_provider.dart';

import '../widgets/disponibilidad_encabezado.dart';
import '../widgets/disponibilidad_resumen.dart';
import '../widgets/disponibilidad_dia_card.dart';
import '../widgets/franja_horaria_dialog.dart';

class DisponibilidadPage extends StatelessWidget {
  const DisponibilidadPage({super.key});

  static const _dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  Future<void> _agregar(
      BuildContext context,
      int dia,
      ) async {
    final provider =
    context.read<DisponibilidadProvider>();

    final franja = await showDialog<FranjaHoraria>(
      context: context,

      builder: (_) => FranjaHorariaDialog(
        dia: _dias[dia - 1],

        existentes:
        provider.disponibilidad.franjasDe(dia),
      ),
    );

    if (franja == null || !context.mounted) return;

    try {
      await provider.agregarFranja(
        dia: dia,
        franja: franja,
      );
    } catch (_) {
      if (!context.mounted) return;

      _mostrarError(context);
    }
  }

  Future<void> _eliminar(
      BuildContext context,
      int dia,
      FranjaHoraria franja,
      ) async {
    try {
      await context
          .read<DisponibilidadProvider>()
          .eliminarFranja(
        dia: dia,
        franja: franja,
      );
    } catch (_) {
      if (!context.mounted) return;

      _mostrarError(context);
    }
  }

  void _mostrarError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'No pudimos actualizar tu disponibilidad. '
              'Intenta nuevamente.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
    context.watch<DisponibilidadProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Disponibilidad semanal'),
      ),

      body: AppBackground(
        child: AppContent(
          child: _contenido(context, provider),
        ),
      ),
    );
  }

  Widget _contenido(
      BuildContext context,
      DisponibilidadProvider provider,
      ) {
    if (provider.cargando) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.sage,
        ),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(
                Icons.info_outline,
                size: 40,
                color: AppColors.warning,
              ),

              const SizedBox(height: AppSpacing.md),

              Text(
                provider.error!,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.md),

              OutlinedButton(
                onPressed: provider.reintentar,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          const DisponibilidadEncabezado(),

          const SizedBox(height: AppSpacing.xl),

          DisponibilidadResumen(
            disponibilidad: provider.disponibilidad,
          ),

          const SizedBox(height: AppSpacing.lg),

          if (!provider.configurada)
            const Padding(
              padding: EdgeInsets.only(
                bottom: AppSpacing.lg,
              ),

              child: Text(
                'Añade tus primeros horarios disponibles '
                    'para comenzar a planificar tu semana.',
              ),
            ),

          if (provider.guardando)
            const LinearProgressIndicator(
              color: AppColors.sage,
            ),

          const SizedBox(height: AppSpacing.md),

          LayoutBuilder(
            builder: (context, constraints) {
              final columnas =
              constraints.maxWidth >= 680 ? 2 : 1;

              final ancho = columnas == 2
                  ? (constraints.maxWidth -
                  AppSpacing.md) / 2
                  : constraints.maxWidth;

              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,

                children: List.generate(7, (index) {
                  final dia = index + 1;

                  return SizedBox(
                    width: ancho,

                    child: DisponibilidadDiaCard(
                      nombre: _dias[index],

                      franjas: provider.disponibilidad
                          .franjasDe(dia),

                      habilitado: !provider.guardando,

                      onAgregar: () =>
                          _agregar(context, dia),

                      onEliminar: (franja) =>
                          _eliminar(context, dia, franja),
                    ),
                  );
                }),
              );
            },
          ),

          const SizedBox(height: AppSpacing.xl),

          const Row(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(
                Icons.cloud_done_outlined,
                color: AppColors.sage,
                size: 18,
              ),

              SizedBox(width: AppSpacing.sm),

              Flexible(
                child: Text(
                  'Tus cambios se guardan automáticamente.',

                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}