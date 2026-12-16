import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import 'package:flow_academic/core/widgets/app_background.dart';
import 'package:flow_academic/core/widgets/app_content.dart';
import 'package:flow_academic/core/widgets/app_brand.dart';

import '../../domain/entities/recomendacion.dart';

import '../providers/recomendaciones_provider.dart';

import '../widgets/recomendacion_encabezado.dart';
import '../widgets/recomendacion_contexto.dart';
import '../widgets/recomendacion_card.dart';
import '../widgets/recomendacion_filtros.dart';
import '../widgets/recomendacion_cargando.dart';
import '../widgets/recomendacion_estado.dart';

class RecomendacionPage extends StatefulWidget {
  const RecomendacionPage({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.materia,
  });

  final String titulo;
  final String descripcion;
  final String materia;

  @override
  State<RecomendacionPage> createState() =>
      _RecomendacionPageState();
}

class _RecomendacionPageState
    extends State<RecomendacionPage> {

  String? _filtro;

  bool _iniciada = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cargar();
      }
    });
  }

  Future<void> _cargar({
    bool forzar = false,
  }) async {
    final provider =
    context.read<RecomendacionesProvider>();

    setState(() {
      _filtro = null;
      _iniciada = true;
    });

    await provider.cargar(
      widget.titulo,
      widget.descripcion,
      widget.materia,
      forzar: forzar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
    context.watch<RecomendacionesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const AppBrand(),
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
      RecomendacionesProvider provider,
      ) {
    final tema = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xxl,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RecomendacionEncabezado(),

          const SizedBox(height: AppSpacing.xl),

          RecomendacionContexto(
            titulo: widget.titulo,
            materia: widget.materia,
          ),

          const SizedBox(height: AppSpacing.xl),

          if (!_iniciada || provider.cargando)
            const RecomendacionCargando()
          else if (provider.error != null &&
              provider.recomendaciones.isEmpty)
            RecomendacionEstado(
              icono: Icons.cloud_off_outlined,
              titulo: 'No pudimos cargar tus recursos.',
              descripcion: provider.error!,
              textoBoton: 'Intentar de nuevo',
              onAccion: () => _cargar(forzar: true),
            )
          else if (provider.recomendaciones.isEmpty)
              RecomendacionEstado(
                icono: Icons.menu_book_outlined,
                titulo: 'Un espacio por descubrir.',
                descripcion:
                'Todavía no encontramos recursos '
                    'relacionados con esta tarea.',
                textoBoton: 'Buscar recursos',
                onAccion: () => _cargar(forzar: true),
              )
            else ...[
                if (provider.error != null) ...[
                  _avisoActualizacion(context),

                  const SizedBox(height: AppSpacing.lg),
                ],

                _biblioteca(
                  context,
                  provider.recomendaciones,
                ),

                const SizedBox(height: AppSpacing.xl),

                Center(
                  child: OutlinedButton.icon(
                    onPressed: () => _cargar(forzar: true),

                    icon: const Icon(Icons.refresh_rounded),

                    label: const Text(
                      'Actualizar recomendaciones',
                    ),
                  ),
                ),
              ],

          const SizedBox(height: AppSpacing.xxl),

          Center(
            child: Text(
              'Todo fluye cuando hay orden.',
              style: tema.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avisoActualizacion(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(
          AppSpacing.radiusMedium,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.warning,
          ),

          const SizedBox(width: AppSpacing.md),

          Expanded(
            child: Text(
              'No pudimos actualizar los recursos. '
                  'Estamos mostrando las recomendaciones '
                  'disponibles anteriormente.',
              style: tema.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _biblioteca(
      BuildContext context,
      List<Recomendacion> recomendaciones,
      ) {
    final tema = Theme.of(context).textTheme;

    final tipos = recomendaciones
        .map(
          (r) => RecomendacionFiltros.normalizarTipo(
        r.tipo,
      ),
    )
        .toSet()
        .toList()
      ..sort();

    final filtroActivo = tipos.contains(_filtro)
        ? _filtro
        : null;

    final visibles = recomendaciones.where((r) {
      if (filtroActivo == null) return true;

      return RecomendacionFiltros.normalizarTipo(
        r.tipo,
      ) ==
          filtroActivo;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tu biblioteca.',
                style: tema.headlineSmall,
              ),
            ),

            Text(
              visibles.length == 1
                  ? '1 recurso'
                  : '${visibles.length} recursos',
              style: tema.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          'Encuentra nuevas formas de comprender.',
          style: tema.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        RecomendacionFiltros(
          tipos: tipos,
          seleccionado: filtroActivo,

          onSeleccionar: (tipo) {
            setState(() {
              _filtro = tipo;
            });
          },
        ),

        const SizedBox(height: AppSpacing.lg),

        LayoutBuilder(
          builder: (context, constraints) {
            final columnas =
            constraints.maxWidth >= 680 ? 2 : 1;

            const espacio = AppSpacing.md;

            final ancho =
                (constraints.maxWidth -
                    espacio * (columnas - 1)) /
                    columnas;

            return Wrap(
              spacing: espacio,
              runSpacing: espacio,

              children: [
                for (final recurso in visibles)
                  SizedBox(
                    width: ancho,

                    child: RecomendacionCard(
                      recomendacion: recurso,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}