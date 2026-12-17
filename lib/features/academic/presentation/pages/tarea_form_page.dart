import 'package:material_ui/material_ui.dart';

import '../../domain/entities/materia.dart';
import '../../domain/entities/tarea.dart';
import '../../domain/validadores_tarea.dart';

import 'package:provider/provider.dart';
import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import 'package:flow_academic/core/widgets/app_form_scaffold.dart';
import 'package:flow_academic/core/widgets/app_form_header.dart';
import 'package:flow_academic/core/widgets/app_form_section.dart';
import 'package:flow_academic/core/widgets/app_level_selector.dart';

import '../widgets/tarea_procesamiento.dart';
import '../providers/tareas_provider.dart';

import 'package:flow_academic/core/theme/tarea_colores.dart';

import '../widgets/tarea_planificacion.dart';

class TareaFormPage extends StatefulWidget {
  const TareaFormPage({
    super.key,
    required this.materias,
    required this.onGuardar,
    this.tareaInicial,
  });

  final List<Materia> materias;
  final Future<void> Function(Tarea tarea) onGuardar;

  /// Si viene, el formulario edita esa tarea; si no, crea una nueva.
  final Tarea? tareaInicial;

  @override
  State<TareaFormPage> createState() => _TareaFormPageState();
}

class _TareaFormPageState extends State<TareaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String? _colorId;
  bool _permiteFragmentacion = true;
  Materia? _materia;
  int? _dificultad;
  int? _importancia;
  DateTime? _fechaEntrega;
  bool _guardando = false;
  String? _errorGuardado;

  bool get _editando => widget.tareaInicial != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tareaInicial;
    if (t != null) {
      _tituloCtrl.text = t.titulo;
      _descCtrl.text = t.descripcion;
      _fechaEntrega = t.fechaEntrega;
      _dificultad = t.dificultad;
      _importancia = t.importancia;
      // Si la materia ya no existe, queda sin elegir y el formulario la pide
      for (final m in widget.materias) {
        if (m.id == t.materiaId) _materia = m;
      }
    }
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }
  Future<void> _elegirFecha(FormFieldState<DateTime> campo) async {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final actual = _fechaEntrega;
    // Al editar una tarea vencida, el calendario debe aceptar su fecha actual
    final primera = (actual != null && actual.isBefore(hoy))
        ? DateTime(actual.year, actual.month, actual.day)
        : hoy;
    final elegida = await showDatePicker(
      context: context,
      initialDate: actual ?? hoy.add(const Duration(days: 1)),
      firstDate: primera,
      lastDate: DateTime(ahora.year + 2),
    );
    if (elegida != null && mounted && campo.mounted) {
      setState(() => _fechaEntrega = elegida);
      campo.didChange(elegida);
    }
  }

  String _textoFecha(DateTime f) {
    final hoy = DateTime.now();
    final dias = DateTime(
      f.year,
      f.month,
      f.day,
    ).difference(DateTime(hoy.year, hoy.month, hoy.day)).inDays;
    final fecha =
        '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year}';
    final cuando = dias == 0
        ? 'vence hoy'
        : dias == 1
        ? 'vence mañana'
        : dias > 1
        ? 'vence en $dias días'
        : 'venció hace ${-dias} días';
    return '$fecha · $cuando';
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final horas =
        int.tryParse(_horasCtrl.text.trim()) ?? 0;

    final minutos =
        int.tryParse(_minutosCtrl.text.trim()) ?? 0;

    final totalMinutos = horas * 60 + minutos;

    final original = widget.tareaInicial;

    final id = original?.id ??
        DateTime.now()
            .millisecondsSinceEpoch
            .toString();

    final original = widget.tareaInicial;
    final tarea = Tarea(
      id: original?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      materiaId: _materia!.id,
      titulo: _tituloCtrl.text.trim(),
      descripcion: _descCtrl.text.trim(),
      fechaEntrega: _fechaEntrega!,
      dificultad: _dificultad!,
      importancia: _importancia!,
      estado: original?.estado ?? EstadoTarea.pendiente,
    );

    setState(() {
      _guardando = true;
      _errorGuardado = null;
    });

    try {
      await widget.onGuardar(tarea);

      if (!mounted) return;

      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorGuardado =
        'No se pudo guardar la tarea. '
            'Revisa tu conexión e intenta de nuevo.';
      });
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }
  Widget _campoFecha() {
    return FormField<DateTime>(
      initialValue: _fechaEntrega,

  @override
  Widget build(BuildContext context) {
    final sinMaterias = widget.materias.isEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar tarea' : 'Nueva tarea')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (sinMaterias)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text('Primero registra una materia para poder crear tareas.',
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
                errorText: campo.errorText,
                enabled: !_guardando,
              ),
              child: Text(
                _fechaEntrega == null
                    ? 'Selecciona una fecha'
                    : _textoFecha(_fechaEntrega!),
                style: TextStyle(
                  color: _fechaEntrega == null
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              FormField<DateTime>(
                initialValue: _fechaEntrega,
                validator: (valor) => ValidadoresTarea.fecha(valor,
                    original: widget.tareaInicial?.fechaEntrega),
                builder: (campo) => InkWell(
                  onTap: () => _elegirFecha(campo),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Fecha de entrega',
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today),
                      errorText: campo.errorText,
                    ),
                    child: Text(_fechaEntrega == null
                        ? 'Elige una fecha'
                        : _textoFecha(_fechaEntrega!)),
                  ),
                ),

                const SizedBox(height: AppSpacing.xs),

                Text(
                  'FlowAcademic utiliza esta información '
                      'para comprender mejor la complejidad '
                      'y el esfuerzo de tu tarea.',
                  style: tema.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    final sinMaterias = widget.materias.isEmpty;

    final analizando =
        context.watch<TareasProvider>().analizando;

    return AppFormScaffold(
      formKey: _formKey,
      guardando: _guardando,
      children: [
        AppFormHeader(
          icono: Icons.assignment_outlined,
          etiqueta: 'UN PASO A LA VEZ',
          titulo: _editando
              ? 'Editar tarea.'
              : 'Nueva tarea.',
          descripcion: _editando
              ? 'Ajusta tus responsabilidades a tu ritmo.'
              : 'Dale un lugar a cada responsabilidad.',
        ),

        const SizedBox(height: AppSpacing.xl),

        if (sinMaterias) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.warning,
                ),

                SizedBox(width: AppSpacing.md),

                Expanded(
                  child: Text(
                    'Primero registra una materia '
                        'para poder crear tareas.',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
        ],
        TareaPlanificacion(
          horasController: _horasCtrl,

          minutosController: _minutosCtrl,

          colorId: _colorId,

          permiteFragmentacion:
          _permiteFragmentacion,

          habilitado: !_guardando,

          onColorChanged: (valor) {
            setState(() {
              _colorId = valor;
            });
          },

          onFragmentacionChanged: (valor) {
            setState(() {
              _permiteFragmentacion = valor;
            });
          },
        ),

        const SizedBox(height: AppSpacing.lg),
        AppFormSection(

          icono: Icons.assignment_outlined,
          titulo: 'Información esencial',
          children: [
            TextFormField(
              controller: _tituloCtrl,
              enabled: !_guardando,
              textCapitalization:
              TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Título de la tarea',
                hintText: '¿Qué necesitas hacer?',
              ),
              validator: ValidadoresTarea.titulo,
            ),

            DropdownButtonFormField<Materia>(
              initialValue: _materia,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Materia',
              ),
              hint: const Text('Selecciona una materia'),
              items: widget.materias.map((materia) {
                return DropdownMenuItem(
                  value: materia,
                  child: Text(
                    materia.nombre,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),

              onChanged: _guardando
                  ? null
                  : (materia) {
                setState(() {
                  _materia = materia;
                });
              },

              validator: ValidadoresTarea.materia,
            ),

            _campoFecha(),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        AppFormSection(
          icono: Icons.tune_rounded,
          titulo: 'Organiza tu esfuerzo',
          descripcion:
          'Define cómo percibes la dificultad '
              'y la importancia de esta tarea.',
          children: [
            AppLevelSelector(
              titulo: 'Dificultad',
              niveles: const [
                'Muy sencilla',
                'Sencilla',
                'Moderada',
                'Compleja',
                'Muy compleja',
              ],
              valor: _dificultad,
              habilitado: !_guardando,

              onChanged: (valor) {
                setState(() {
                  _dificultad = valor;
                });
              },

              validator: ValidadoresTarea.dificultad,
            ),

            const Divider(),

            AppLevelSelector(
              titulo: 'Importancia',
              niveles: const [
                'Muy baja',
                'Baja',
                'Moderada',
                'Alta',
                'Muy alta',
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: (_guardando || sinMaterias) ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(_editando ? 'Guardar cambios' : 'Guardar tarea'),
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),

            _mensajeInteligenciaArtificial(context),
          ],
        ),

        if (_errorGuardado != null) ...[
          const SizedBox(height: AppSpacing.md),

          Text(
            _errorGuardado!,
            style: TextStyle(
              color: AppColors.error,
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.xl),

        if (_guardando) ...[
          TareaProcesamiento(
            analizando: analizando,
          ),

          const SizedBox(height: AppSpacing.md),
        ],

        FilledButton.icon(
          onPressed: (_guardando || sinMaterias)
              ? null
              : _guardar,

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
                ? analizando
                ? 'Analizando...'
                : 'Guardando...'
                : _editando
                ? 'Guardar cambios'
                : 'Guardar tarea',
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
