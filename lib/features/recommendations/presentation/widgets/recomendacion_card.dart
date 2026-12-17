import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import '../../domain/entities/recomendacion.dart';

import 'recomendacion_filtros.dart';

class RecomendacionCard extends StatelessWidget {
  const RecomendacionCard({
    super.key,
    required this.recomendacion,
  });

  final Recomendacion recomendacion;

  Uri? _urlValida(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(valor.trim());

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      return null;
    }

    return uri;
  }

  IconData _icono(String tipo) {
    switch (tipo) {
      case 'Videos':
        return Icons.play_circle_outline;

      case 'Documentación':
        return Icons.description_outlined;

      case 'Tutoriales':
        return Icons.school_outlined;

      case 'Práctica':
        return Icons.code_rounded;

      case 'Libros':
        return Icons.menu_book_outlined;

      default:
        return Icons.article_outlined;
    }
  }

  Future<void> _abrirRecurso(
      BuildContext context,
      ) async {
    final mensajero = ScaffoldMessenger.of(context);

    final uri = _urlValida(recomendacion.url);

    try {
      if (uri == null) {
        throw const FormatException('URL inválida');
      }

      final abierto = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!abierto) {
        throw Exception('No se pudo abrir el recurso');
      }
    } catch (_) {
      if (!mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(
          content: Text(
            'No pudimos abrir este recurso. '
                'Inténtalo nuevamente.',
          ),
        ),
      );
    }
  }

  Widget _imagenAlternativa(String tipo) {
    return Container(
      color: AppColors.softSage,
      alignment: Alignment.center,
      child: Icon(
        _icono(tipo),
        size: 48,
        color: AppColors.sage,
      ),
    );
  }

  Widget _miniatura(String tipo) {
    final uri = _urlValida(recomendacion.miniatura);

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: uri == null
          ? _imagenAlternativa(tipo)
          : Image.network(
        uri.toString(),
        fit: BoxFit.cover,

        errorBuilder: (_, _, _) {
          return _imagenAlternativa(tipo);
        },

        loadingBuilder: (
            context,
            child,
            progreso,
            ) {
          if (progreso == null) {
            return child;
          }

          return _imagenAlternativa(tipo);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final tipo =
    RecomendacionFiltros.normalizarTipo(
      recomendacion.tipo,
    );

    final fuente =
    recomendacion.fuente.trim().isNotEmpty
        ? recomendacion.fuente
        : _urlValida(recomendacion.url)?.host ??
        'Fuente no disponible';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _miniatura(tipo),

          Padding(
            padding: const EdgeInsets.all(
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _icono(tipo),
                      size: 18,
                      color: AppColors.sage,
                    ),

                    const SizedBox(width: AppSpacing.sm),

                    Expanded(
                      child: Text(
                        tipo.toUpperCase(),
                        style: tema.labelSmall?.copyWith(
                          color: AppColors.deepSage,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                Text(
                  recomendacion.titulo,
                  style: tema.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                Row(
                  children: [
                    const Icon(
                      Icons.language,
                      size: 16,
                      color: AppColors.sage,
                    ),

                    const SizedBox(width: AppSpacing.sm),

                    Expanded(
                      child: Text(
                        fuente,
                        style: tema.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                const Divider(),

                const SizedBox(height: AppSpacing.sm),

                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () =>
                        _abrirRecurso(context),

                    child: const Row(
                      children: [
                        Expanded(
                          child: Text('Explorar recurso'),
                        ),

                        Icon(
                          Icons.north_east_rounded,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}