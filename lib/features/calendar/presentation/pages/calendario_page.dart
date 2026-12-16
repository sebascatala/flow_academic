import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/widgets/app_background.dart';
import 'package:flow_academic/core/widgets/app_content.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';
import 'package:flow_academic/features/academic/presentation/providers/materias_provider.dart';

import '../widgets/calendario_encabezado.dart';
import '../widgets/calendario_mensual.dart';
import '../widgets/agenda_diaria.dart';

class CalendarioPage extends StatefulWidget {
  const CalendarioPage({
    super.key,
    required this.onEditar,
    this.onFechaSeleccionada,
  });

  final ValueChanged<Tarea> onEditar;
  final ValueChanged<DateTime>? onFechaSeleccionada;

  @override
  State<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  late DateTime _mesVisible;
  late DateTime _fechaSeleccionada;

  final Set<String> _completando = {};

  @override
  void initState() {
    super.initState();

    final hoy = DateTime.now();

    _mesVisible = DateTime(hoy.year, hoy.month);
    _fechaSeleccionada = _soloFecha(hoy);
  }

  DateTime _soloFecha(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day);
  }

  void _cambiarMes(int cantidad) {
    setState(() {
      _mesVisible = DateTime(_mesVisible.year, _mesVisible.month + cantidad);

      final ultimoDia = DateTime(
        _mesVisible.year,
        _mesVisible.month + 1,
        0,
      ).day;

      final dia = _fechaSeleccionada.day > ultimoDia
          ? ultimoDia
          : _fechaSeleccionada.day;

      _fechaSeleccionada = DateTime(_mesVisible.year, _mesVisible.month, dia);
    });

    widget.onFechaSeleccionada?.call(_fechaSeleccionada);
  }

  void _irAHoy() {
    final hoy = DateTime.now();

    setState(() {
      _mesVisible = DateTime(hoy.year, hoy.month);
      _fechaSeleccionada = _soloFecha(hoy);
    });

    widget.onFechaSeleccionada?.call(_fechaSeleccionada);
  }

  void _seleccionarFecha(DateTime fecha) {
    setState(() {
      _fechaSeleccionada = _soloFecha(fecha);
      _mesVisible = DateTime(fecha.year, fecha.month);
    });

    widget.onFechaSeleccionada?.call(_fechaSeleccionada);
  }

  Map<DateTime, List<Tarea>> _agruparTareas(List<Tarea> tareas) {
    final resultado = <DateTime, List<Tarea>>{};

    for (final tarea in tareas) {
      final fecha = _soloFecha(tarea.fechaEntrega);

      resultado.putIfAbsent(fecha, () => []).add(tarea);
    }

    return resultado;
  }

  Future<void> _completar(Tarea tarea) async {
    final provider = context.read<TareasProvider>();

    if (_completando.contains(tarea.id) ||
        provider.estaRegenerando(tarea.id) ||
        tarea.estado == EstadoTarea.completada) {
      return;
    }

    final mensajero = ScaffoldMessenger.of(context);

    setState(() {
      _completando.add(tarea.id);
    });

    try {
      await provider.marcarCompletada(tarea.id);

      if (!mounted || !mensajero.mounted) return;

      mensajero.showSnackBar(
        SnackBar(content: Text('Tarea completada: "${tarea.titulo}".')),
      );
    } catch (_) {
      if (!mounted || !mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(content: Text('No se pudo completar la tarea.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _completando.remove(tarea.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tareasProvider = context.watch<TareasProvider>();
    final materiasProvider = context.watch<MateriasProvider>();

    return AppBackground(
      child: AppContent(
        child: _contenido(context, tareasProvider, materiasProvider),
      ),
    );
  }

  Widget _contenido(
    BuildContext context,
    TareasProvider tareasProvider,
    MateriasProvider materiasProvider,
  ) {
    if (tareasProvider.cargando || materiasProvider.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = tareasProvider.error ?? materiasProvider.error;

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(error, textAlign: TextAlign.center),
        ),
      );
    }

    final tema = Theme.of(context).textTheme;

    final tareasPorFecha = _agruparTareas(tareasProvider.tareas);

    final tareasDelDia = tareasPorFecha[_fechaSeleccionada] ?? [];

    final nombresMaterias = {
      for (final materia in materiasProvider.materias)
        materia.id: materia.nombre,
    };

    final calendario = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          CalendarioEncabezado(
            mes: _mesVisible,
            onAnterior: () => _cambiarMes(-1),
            onSiguiente: () => _cambiarMes(1),
            onHoy: _irAHoy,
          ),
          const SizedBox(height: 24),
          CalendarioMensual(
            mes: _mesVisible,
            fechaSeleccionada: _fechaSeleccionada,
            tareasPorFecha: tareasPorFecha,
            onSeleccionar: _seleccionarFecha,
          ),
        ],
      ),
    );

    final agenda = AgendaDiaria(
      fecha: _fechaSeleccionada,
      tareas: tareasDelDia,
      nombresMaterias: nombresMaterias,
      onEditar: widget.onEditar,
      onCompletar: _completar,
      estaProcesando: (id) =>
          _completando.contains(id) || tareasProvider.estaRegenerando(id),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TU ESPACIO ACADÉMICO',
            style: tema.labelMedium?.copyWith(
              color: AppColors.deepSage,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text('Tu calendario.', style: tema.headlineLarge),
          const SizedBox(height: 8),
          Text(
            'Organiza tu tiempo, encuentra tu ritmo.',
            style: tema.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 32),
          LayoutBuilder(
            builder: (context, constraints) {
              final amplio = constraints.maxWidth >= 800;

              if (amplio) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: calendario),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: agenda),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [calendario, const SizedBox(height: 32), agenda],
              );
            },
          ),
        ],
      ),
    );
  }
}
