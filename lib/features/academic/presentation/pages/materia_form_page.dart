import 'package:material_ui/material_ui.dart';

import '../../domain/entities/materia.dart';

import 'package:flow_academic/features/academic/domain/validadores_materia.dart';
import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import 'package:flow_academic/core/widgets/app_form_scaffold.dart';
import 'package:flow_academic/core/widgets/app_form_header.dart';
import 'package:flow_academic/core/widgets/app_form_section.dart';

class MateriaFormPage extends StatefulWidget {
  const MateriaFormPage({super.key, required this.onGuardar, this.materiaInicial});

  final Future<void> Function(Materia materia) onGuardar;

  /// Si viene, el formulario edita esa materia; si no, crea una nueva.
  final Materia? materiaInicial;
  @override
  State<MateriaFormPage> createState() => _MateriaFormPageState();
}

class _MateriaFormPageState extends State<MateriaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _codigo = TextEditingController();
  final _docente = TextEditingController();
  final _creditos = TextEditingController();
  final _promedio = TextEditingController();
  bool _guardando = false;
  String? _errorGuardado;
  bool get _editando => widget.materiaInicial != null;

  @override
  void initState() {
    super.initState();
    final m = widget.materiaInicial;
    if (m != null) {
      _nombre.text = m.nombre;
      _codigo.text = m.codigo;
      _docente.text = m.docente;
      _creditos.text = m.creditos > 0 ? '${m.creditos}' : '';
      _promedio.text =
      m.promedio == m.promedio.roundToDouble() ? '${m.promedio.round()}' : '${m.promedio}';
    }
  }
  @override
  void dispose() {
    _nombre.dispose();
    _codigo.dispose();
    _docente.dispose();
    _creditos.dispose();
    _promedio.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _guardando = true;
      _errorGuardado = null;
    });

    final materia = Materia(
      id: widget.materiaInicial?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombre.text.trim(),
      codigo: _codigo.text.trim(),
      docente: _docente.text.trim(),
      creditos: int.tryParse(_creditos.text.trim()) ?? 0,
      // 70 = valor neutro, el mismo que usa Materia por defecto
      promedio:
          double.tryParse(_promedio.text.trim().replaceAll(',', '.')) ?? 70,
    );

    try {
      await widget.onGuardar(materia);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorGuardado = 'No se pudo guardar la materia. Revisa tu conexión e intenta de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
  Widget _indicadorPromedio(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _promedio,
      builder: (context, valor, _) {
        final texto = valor.text.trim();

        final esNeutro = texto.isEmpty;

        final numero = esNeutro
            ? 70.0
            : double.tryParse(
          texto.replaceAll(',', '.'),
        );

        final valido = numero != null &&
            numero.isFinite &&
            numero >= 0 &&
            numero <= 100;

        if (!valido) {
          return Text(
            'Introduce un promedio entre 0 y 100.',
            style: tema.bodySmall?.copyWith(
              color: AppColors.error,
            ),
          );
        }

        final promedio = numero;

        final textoPromedio =
        promedio == promedio.roundToDouble()
            ? '${promedio.round()}'
            : promedio.toString();

        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                esNeutro
                    ? 'Valor neutro de priorización'
                    : 'Promedio ingresado',
                style: tema.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    textoPromedio,
                    style: tema.headlineMedium?.copyWith(
                      color: AppColors.deepSage,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(width: AppSpacing.xs),

                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '/ 100',
                      style: tema.bodySmall,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: promedio / 100,
                  minHeight: 6,
                  backgroundColor: AppColors.softSage,
                  valueColor:
                  const AlwaysStoppedAnimation<Color>(
                    AppColors.sage,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar materia' : 'Nueva materia')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nombre,
                decoration: const InputDecoration(
                    labelText: 'Nombre de la materia', border: OutlineInputBorder()),
                validator: ValidadoresMateria.nombre,
              ),
              validator: ValidadoresMateria.nombre,
            ),

            TextFormField(
              controller: _codigo,
              enabled: !_guardando,
              decoration: const InputDecoration(
                labelText: 'Código (opcional)',
                hintText: 'Ej. INF-301',
              ),
            ),

            TextFormField(
              controller: _docente,
              enabled: !_guardando,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Docente (opcional)',
                hintText: 'Nombre del docente',
              ),
            ),

            TextFormField(
              controller: _creditos,
              enabled: !_guardando,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Créditos (opcional)',
                hintText: 'Ej. 5',
              ),
              validator: ValidadoresMateria.creditos,
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        AppFormSection(
          icono: Icons.bar_chart_rounded,
          titulo: 'Rendimiento académico',
          descripcion:
          'Este dato ayuda a personalizar '
              'la priorización de tus tareas.',
          children: [
            TextFormField(
              controller: _promedio,
              enabled: !_guardando,
              keyboardType:
              const TextInputType.numberWithOptions(
                decimal: true,
              ),
              if (_errorGuardado != null) ...[
                const SizedBox(height: 12),
                Text(_errorGuardado!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(_editando ? 'Guardar cambios' : 'Guardar materia'),
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
              validator: ValidadoresMateria.promedio,
            ),

            _indicadorPromedio(context),

            Text(
              'Si todavía no conoces tu promedio, '
                  'utilizaremos 70 como valor neutro '
                  'para la priorización.',
              style: tema.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),

        if (_errorGuardado != null) ...[
          const SizedBox(height: AppSpacing.md),

          Text(
            _errorGuardado!,
            style: TextStyle(color: AppColors.error),
          ),
        ],

        const SizedBox(height: AppSpacing.xl),

        FilledButton.icon(
          onPressed: _guardando ? null : _guardar,
          icon: _guardando
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          )
              : const Icon(Icons.check_rounded),
          label: Text(
            _guardando
                ? 'Guardando...'
                : _editando
                ? 'Guardar cambios'
                : 'Guardar materia',
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          'Todo fluye cuando hay orden.',
          textAlign: TextAlign.center,
          style: tema.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
