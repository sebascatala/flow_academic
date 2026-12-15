import 'package:material_ui/material_ui.dart';

import '../../domain/entities/materia.dart';
import '../../domain/entities/tarea.dart';
import '../../domain/validadores_tarea.dart';

import 'package:provider/provider.dart';

import '../providers/tareas_provider.dart';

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
    if (elegida != null) {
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

    setState(() {
      _guardando = true;
      _errorGuardado = null;
    });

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

    try {
      await widget.onGuardar(tarea);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorGuardado = 'No se pudo guardar la tarea. Revisa tu conexión e intenta de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _indicadorProcesamiento(BuildContext context, bool analizando) {
    final colores = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            analizando ? Icons.auto_awesome : Icons.cloud_upload,
            size: 32,
            color: colores.onPrimaryContainer,
          ),

          const SizedBox(height: 12),

          Text(
            analizando
                ? 'Analizando tarea con inteligencia artificial...'
                : 'Guardando tarea...',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colores.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 12),

          const LinearProgressIndicator(),

          const SizedBox(height: 12),

          Text(
            analizando
                ? 'Estimando la complejidad, el esfuerzo y el tiempo necesario.'
                : 'Almacenando la información de tu tarea.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colores.onPrimaryContainer),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sinMaterias = widget.materias.isEmpty;
    final analizando = context.watch<TareasProvider>().analizando;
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
                  child: Text(
                    'Primero registra una materia para poder crear tareas.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              TextFormField(
                controller: _tituloCtrl,
                decoration: const InputDecoration(
                  labelText: 'Título de la tarea',
                  border: OutlineInputBorder(),
                ),
                validator: ValidadoresTarea.titulo,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Materia>(
                initialValue: _materia,
                decoration: const InputDecoration(
                  labelText: 'Materia',
                  border: OutlineInputBorder(),
                ),
                items: widget.materias
                    .map(
                      (m) => DropdownMenuItem(value: m, child: Text(m.nombre)),
                    )
                    .toList(),
                onChanged: (m) => setState(() => _materia = m),
                validator: ValidadoresTarea.materia,
              ),
              const SizedBox(height: 16),
              FormField<DateTime>(
                initialValue: _fechaEntrega,
                validator: (valor) => ValidadoresTarea.fecha(
                  valor,
                  original: widget.tareaInicial?.fechaEntrega,
                ),
                builder: (campo) => InkWell(
                  onTap: () => _elegirFecha(campo),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Fecha de entrega',
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today),
                      errorText: campo.errorText,
                    ),
                    child: Text(
                      _fechaEntrega == null
                          ? 'Elige una fecha'
                          : _textoFecha(_fechaEntrega!),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _dificultad,
                hint: const Text('Elige una dificultad'),
                decoration: const InputDecoration(
                  labelText: 'Dificultad (1 a 5)',
                  border: OutlineInputBorder(),
                ),
                items: [1, 2, 3, 4, 5]
                    .map(
                      (d) =>
                          DropdownMenuItem(value: d, child: Text('Nivel $d')),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _dificultad = v),
                validator: ValidadoresTarea.dificultad,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _importancia,
                hint: const Text('Elige una importancia'),
                decoration: const InputDecoration(
                  labelText: 'Importancia (1 a 5)',
                  border: OutlineInputBorder(),
                ),
                items: [1, 2, 3, 4, 5]
                    .map(
                      (i) =>
                          DropdownMenuItem(value: i, child: Text('Nivel $i')),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _importancia = v),
                validator: ValidadoresTarea.importancia,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              if (_errorGuardado != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorGuardado!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              if (_guardando) ...[
                _indicadorProcesamiento(context, analizando),
                const SizedBox(height: 16),
              ],
              FilledButton.icon(
                onPressed: (_guardando || sinMaterias) ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _guardando
                      ? (analizando ? 'Analizando...' : 'Guardando...')
                      : (_editando ? 'Guardar cambios' : 'Guardar tarea'),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
