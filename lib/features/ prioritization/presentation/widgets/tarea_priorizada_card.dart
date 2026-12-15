import 'package:material_ui/material_ui.dart';
import 'package:flow_academic/features/ prioritization/domain/entities/tarea_priorizada.dart';
import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

String textoVencimiento(int dias) {
  if (dias == 0) return 'vence hoy';
  if (dias == 1) return 'vence mañana';
  if (dias > 1) return 'vence en $dias días';
  if (dias == -1) return 'venció ayer';
  return 'venció hace ${-dias} días';
}

class TareaPriorizadaCard extends StatelessWidget {
  const TareaPriorizadaCard({
    super.key,
    required this.item,
    required this.onCompletar,
    required this.onEditar,
    required this.onEliminar,
    required this.onRegenerar,
    required this.onVerRecursos,
    this.regenerando = false,
    this.segundosEsperaIA = 0,
    this.servidorOcupadoIA = false,
  });

  final TareaPriorizada item;
  final VoidCallback onCompletar;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;
  final VoidCallback onRegenerar;
  final bool regenerando;
  final int segundosEsperaIA;
  final bool servidorOcupadoIA;
  final VoidCallback onVerRecursos;

  bool get iaBloqueada => segundosEsperaIA > 0;
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final t = item.tarea;
    final analisis = t.analisisIA;
    final primera = item.posicion == 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        side: BorderSide(color: primera ? AppColors.sage : AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: primera ? AppColors.deepSage : AppColors.softSage,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.posicion.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: primera ? AppColors.white : AppColors.deepSage,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                if (primera)
                  Expanded(
                    child: Text(
                      'TU SIGUIENTE PRIORIDAD',
                      style: tema.textTheme.labelMedium?.copyWith(
                        color: AppColors.deepSage,
                        letterSpacing: 0.8,
                      ),
                    ),
                  )
                else
                  const Spacer(),

                PopupMenuButton<String>(
                  tooltip: 'Más opciones',
                  enabled: !regenerando,
                  onSelected: (accion) {
                    if (accion == 'editar') {
                      onEditar();
                    } else if (accion == 'eliminar') {
                      onEliminar();
                    } else if (accion == 'regenerar') {
                      onRegenerar();
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'editar', child: Text('Editar')),
                    PopupMenuItem(
                      value: 'regenerar',
                      enabled: t.descripcion.trim().isNotEmpty && !iaBloqueada,
                      child: Text(
                        analisis == null
                            ? 'Generar análisis de IA'
                            : 'Regenerar análisis de IA',
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'eliminar',
                      child: Text('Eliminar'),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              t.titulo,
              style: primera
                  ? tema.textTheme.titleLarge
                  : tema.textTheme.titleMedium,
            ),

            const SizedBox(height: 6),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(item.nombreMateria, style: tema.textTheme.bodyMedium),
                Text(
                  '· ${textoVencimiento(item.factores.diasRestantes)}',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: item.factores.diasRestantes < 0
                        ? AppColors.error
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              'Dificultad ${t.dificultad}/5 · '
              'Importancia ${t.importancia}/5',
              style: tema.textTheme.bodySmall,
            ),

            if (analisis != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 16,
                    color: AppColors.deepSage,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_formatearTiempo(analisis.tiempoEstimadoMinutos)} estimadas',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: AppColors.deepSage,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),

            ExpansionTile(
              key: PageStorageKey('detalle_${t.id}_$primera'),
              initiallyExpanded: primera,
              maintainState: true,
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text(
                'Detalles de la tarea',
                style: tema.textTheme.labelLarge,
              ),
              children: [
                if (analisis != null)
                  _analisisIA(context)
                else
                  _sinAnalisisIA(context),

                const SizedBox(height: 8),

                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 8),
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: const Text('¿Por qué este orden?'),
                  children: _explicacion(context),
                ),
              ],
            ),

            const Divider(),

            const SizedBox(height: 8),

            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                TextButton.icon(
                  onPressed: onVerRecursos,
                  icon: const Icon(Icons.school_outlined, size: 18),
                  label: const Text('Ver recursos'),
                ),

                FilledButton.icon(
                  onPressed: regenerando ? null : onCompletar,
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Completar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _avisoRateLimit(BuildContext context) {
    final tema = Theme.of(context);

    final titulo = servidorOcupadoIA
        ? 'Servidor temporalmente ocupado'
        : 'Límite de solicitudes alcanzado';

    final mensaje = servidorOcupadoIA
        ? 'Hay demasiados análisis en curso. '
              'Intenta nuevamente en $segundosEsperaIA segundos.'
        : 'Podrás solicitar otro análisis en '
              '$segundosEsperaIA segundos.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tema.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            servidorOcupadoIA ? Icons.cloud_queue : Icons.schedule,
            color: tema.colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: tema.textTheme.titleSmall?.copyWith(
                    color: tema.colorScheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mensaje,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onTertiaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sinAnalisisIA(BuildContext context) {
    final tema = Theme.of(context);
    final tieneDescripcion = item.tarea.descripcion.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tema.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: tema.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  regenerando
                      ? 'Analizando tarea...'
                      : 'Análisis de IA no disponible',
                  style: tema.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (regenerando) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            const Text(
              'Estimando la complejidad, el esfuerzo '
              'y el tiempo necesario.',
            ),
          ] else if (iaBloqueada) ...[
            _avisoRateLimit(context),
            const SizedBox(height: 12),
            Center(
              child: FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.schedule),
                label: Text('Reintentar en $segundosEsperaIA s'),
              ),
            ),
          ] else ...[
            Text(
              tieneDescripcion
                  ? 'Genera un análisis para obtener una '
                        'estimación de complejidad, esfuerzo y tiempo.'
                  : 'Agrega una descripción a la tarea '
                        'para generar un análisis de IA.',
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Center(
              child: FilledButton.icon(
                onPressed: tieneDescripcion && !iaBloqueada
                    ? onRegenerar
                    : null,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generar análisis de IA'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _analisisIA(BuildContext context) {
    final analisis = item.tarea.analisisIA!;
    final tema = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tema.colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tema.colorScheme.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: tema.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Análisis de inteligencia artificial',
                  style: tema.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _indicadorIA(
                  context,
                  'Complejidad',
                  '${analisis.complejidad}/5',
                ),
              ),
              Expanded(
                child: _indicadorIA(
                  context,
                  'Esfuerzo',
                  '${analisis.esfuerzo}/5',
                ),
              ),
              Expanded(
                child: _indicadorIA(
                  context,
                  'Tiempo estimado',
                  _formatearTiempo(analisis.tiempoEstimadoMinutos),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            shape: const Border(),
            collapsedShape: const Border(),
            title: Text(
              'Ver detalles del análisis',
              style: tema.textTheme.bodyMedium,
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Temas identificados',
                  style: tema.textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: analisis.temas
                      .map(
                        (etiquetaTema) => Chip(
                          label: Text(etiquetaTema),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              if (analisis.requiereInvestigacion)
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Icon(Icons.search),
                  title: Text('Requiere investigación'),
                ),
              if (analisis.requierePractica)
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Icon(Icons.edit_note),
                  title: Text('Requiere práctica'),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Justificación del análisis',
                  style: tema.textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  analisis.justificacion,
                  style: tema.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Estimación generada por IA. Puede variar según '
                'los conocimientos y el ritmo del estudiante.',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
          const Divider(),

          if (regenerando) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Regenerando análisis de IA...',
                style: tema.textTheme.bodySmall,
              ),
            ),
          ] else if (iaBloqueada) ...[
            const SizedBox(height: 8),
            _avisoRateLimit(context),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: null,
                icon: const Icon(Icons.schedule),
                label: Text('Reintentar en $segundosEsperaIA s'),
              ),
            ),
          ] else
            Center(
              child: TextButton.icon(
                onPressed: item.tarea.descripcion.trim().isNotEmpty
                    ? onRegenerar
                    : null,
                icon: const Icon(Icons.refresh),
                label: const Text('Regenerar análisis'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _indicadorIA(BuildContext context, String titulo, String valor) {
    final tema = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: tema.textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          valor,
          style: tema.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: tema.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  String _formatearTiempo(int minutos) {
    final horas = minutos ~/ 60;
    final restantes = minutos % 60;

    if (horas == 0) {
      return '$restantes min';
    }

    if (restantes == 0) {
      return '$horas h';
    }

    return '$horas h $restantes min';
  }

  List<Widget> _explicacion(BuildContext context) {
    final f = item.factores;
    final analisis = item.tarea.analisisIA;

    final promedio = ((1 - f.rendimientoBajo) * 100).round();

    final detalle = <String, String>{
      'Fecha de entrega': textoVencimiento(f.diasRestantes),
      'Importancia': '${item.tarea.importancia} de 5',
      'Dificultad': '${item.tarea.dificultad} de 5',
      'Rendimiento en la materia': 'Promedio $promedio de 100',
      if (analisis != null)
        'Análisis de IA':
            'Complejidad ${analisis.complejidad}/5 · '
            'Esfuerzo ${analisis.esfuerzo}/5',
    };

    return [
      for (final e in item.aportes.entries)
        _FilaFactor(
          nombre: e.key,
          detalle: detalle[e.key] ?? '',
          porcentaje: item.puntaje > 0 ? e.value / item.puntaje : 0,
        ),
      const SizedBox(height: 12),
      const Divider(),
      const SizedBox(height: 4),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Puntaje de prioridad: '
          '${(item.puntaje * 100).toStringAsFixed(1)}/100',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        f.tieneAnalisisIA
            ? 'Orden calculado mediante una regla híbrida '
                  'que combina factores académicos y análisis de IA.'
            : 'Orden calculado mediante la regla tradicional '
                  'de priorización.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 4),
      Text(
        'Los pesos de priorización son provisionales.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ];
  }
}

class _FilaFactor extends StatelessWidget {
  const _FilaFactor({
    required this.nombre,
    required this.detalle,
    required this.porcentaje,
  });

  final String nombre;
  final String detalle;
  final double porcentaje;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(nombre, style: tema.bodyMedium)),
              Text(
                '${(porcentaje * 100).round()} % del puntaje',
                style: tema.bodySmall,
              ),
            ],
          ),
          Text(detalle, style: tema.bodySmall),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: porcentaje.clamp(0.0, 1.0).toDouble()),
        ],
      ),
    );
  }
}
