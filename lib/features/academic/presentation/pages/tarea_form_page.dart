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
    this.fechaInicial,
  });

  final List<Materia> materias;
  final Future<void> Function(Tarea tarea) onGuardar;

  /// Si viene, el formulario edita esa tarea; si no, crea una nueva.
  final Tarea? tareaInicial;

  /// Fecha preseleccionada al crear desde el calendario.
  final DateTime? fechaInicial;

  @override
  State<TareaFormPage> createState() => _TareaFormPageState();
}

class _TareaFormPageState extends State<TareaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _horasCtrl = TextEditingController();
  final _minutosCtrl = TextEditingController();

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
      final duracion = t.duracionEstimadaMinutos;

      if (duracion != null && duracion > 0) {
        _horasCtrl.text = (duracion ~/ 60).toString();

        _minutosCtrl.text = (duracion % 60).toString();
      }

      _colorId = t.colorId;

      _permiteFragmentacion =
          t.permiteFragmentacion;
      for (final m in widget.materias) {
        if (m.id == t.materiaId) {
          _materia = m;
        }
      }
    } else {
      final fecha = widget.fechaInicial;

      if (fecha != null) {
        final ahora = DateTime.now();

        final hoy = DateTime(ahora.year, ahora.month, ahora.day);

        final seleccionada = DateTime(fecha.year, fecha.month, fecha.day);

        final limite = DateTime(ahora.year + 2);

        if (!seleccionada.isBefore(hoy) && !seleccionada.isAfter(limite)) {
          _fechaEntrega = seleccionada;
        }
      }
    }
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();

    _horasCtrl.dispose();
    _minutosCtrl.dispose();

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
    if (_guardando) return;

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

    final tarea = Tarea(
      id: id,
      materiaId: _materia!.id,
      titulo: _tituloCtrl.text.trim(),
      descripcion: _descCtrl.text.trim(),
      fechaEntrega: _fechaEntrega!,
      dificultad: _dificultad!,
      importancia: _importancia!,

      estado:
      original?.estado ?? EstadoTarea.pendiente,

      analisisIA: original?.analisisIA,

      // Planificación
      duracionEstimadaMinutos:
      totalMinutos > 0 ? totalMinutos : null,

      duracionCompletadaMinutos:
      original?.duracionCompletadaMinutos ?? 0,

      colorId: TareaColores.resolverId(
        _colorId,
        id,
      ),

      permiteFragmentacion:
      _permiteFragmentacion,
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

      validator: (valor) => ValidadoresTarea.fecha(
        valor,
        original: widget.tareaInicial?.fechaEntrega,
      ),

      builder: (campo) {
        return Material(
          color: AppColors.surface,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),

            onTap: _guardando
                ? null
                : () => _elegirFecha(campo),

            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Fecha de entrega',
                suffixIcon: const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.sage,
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
            ),
          ),
        );
      },
    );
  }
  Widget _mensajeInteligenciaArtificial(
      BuildContext context,
      ) {
    final tema = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.auto_awesome,
            color: AppColors.sage,
            size: 22,
          ),

          const SizedBox(width: AppSpacing.md),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Priorización inteligente',
                  style: tema.titleSmall?.copyWith(
                    color: AppColors.deepSage,
                    fontWeight: FontWeight.w600,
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
              valor: _importancia,
              habilitado: !_guardando,

              onChanged: (valor) {
                setState(() {
                  _importancia = valor;
                });
              },

              validator: ValidadoresTarea.importancia,
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        AppFormSection(
          icono: Icons.notes_rounded,
          titulo: 'Contexto adicional',
          descripcion:
          'Añade información que ayude a comprender '
              'mejor tu responsabilidad.',
          children: [
            TextFormField(
              controller: _descCtrl,
              enabled: !_guardando,
              textCapitalization:
              TextCapitalization.sentences,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText:
                'Describe los requisitos, objetivos '
                    'o detalles relevantes...',
                alignLabelWithHint: true,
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
