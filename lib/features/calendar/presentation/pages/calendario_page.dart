import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/widgets/app_background.dart';
import 'package:flow_academic/core/widgets/app_content.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';
import 'package:flow_academic/features/academic/presentation/providers/materias_provider.dart';

import 'package:flow_academic/features/planning/domain/entities/sesion_trabajo.dart';
import 'package:flow_academic/features/planning/presentation/providers/planificacion_provider.dart';

import '../widgets/calendario_encabezado.dart';
import '../widgets/calendario_mensual.dart';
import '../widgets/agenda_diaria.dart';

import '../widgets/calendario_selector_vista.dart';
import '../widgets/calendario_encabezado_semanal.dart';
import '../widgets/calendario_semanal.dart';
import '../widgets/calendario_resumen.dart';
import '../widgets/calendario_alertas.dart';

class CalendarioPage extends StatefulWidget {
  const CalendarioPage({
    super.key,
    required this.onEditar,
    this.onFechaSeleccionada,
  });

  final ValueChanged<Tarea> onEditar;
  final ValueChanged<DateTime>? onFechaSeleccionada;

  @override
  State<CalendarioPage> createState() =>
      _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  late DateTime _mesVisible;
  late DateTime _fechaSeleccionada;
  late DateTime _semanaVisible;

  VistaCalendario _vista = VistaCalendario.semanal;

  final Set<String> _completando = {};

  @override
  void initState() {
    super.initState();

    final hoy = DateTime.now();

    _mesVisible = DateTime(
      hoy.year,
      hoy.month,
    );

    _fechaSeleccionada = _soloFecha(hoy);

    _semanaVisible = _inicioSemana(hoy);
  }

  DateTime _soloFecha(DateTime fecha) {
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
    );
  }

  DateTime _inicioSemana(DateTime fecha) {
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day - (fecha.weekday - 1),
    );
  }

  // NAVEGACIÓN SEMANAL

  void _cambiarSemana(int cantidad) {
    setState(() {
      _semanaVisible = DateTime(
        _semanaVisible.year,
        _semanaVisible.month,
        _semanaVisible.day + cantidad * 7,
      );
    });
  }

  void _irASemanaActual() {
    setState(() {
      _semanaVisible =
          _inicioSemana(DateTime.now());
    });
  }

  // NAVEGACIÓN MENSUAL

  void _cambiarMes(int cantidad) {
    setState(() {
      _mesVisible = DateTime(
        _mesVisible.year,
        _mesVisible.month + cantidad,
      );

      final ultimoDia = DateTime(
        _mesVisible.year,
        _mesVisible.month + 1,
        0,
      ).day;

      final dia =
      _fechaSeleccionada.day > ultimoDia
          ? ultimoDia
          : _fechaSeleccionada.day;

      _fechaSeleccionada = DateTime(
        _mesVisible.year,
        _mesVisible.month,
        dia,
      );
    });

    widget.onFechaSeleccionada?.call(
      _fechaSeleccionada,
    );
  }

  void _irAHoy() {
    final hoy = DateTime.now();

    setState(() {
      _mesVisible = DateTime(
        hoy.year,
        hoy.month,
      );

      _fechaSeleccionada = _soloFecha(hoy);
    });

    widget.onFechaSeleccionada?.call(
      _fechaSeleccionada,
    );
  }

  void _seleccionarFecha(DateTime fecha) {
    setState(() {
      _fechaSeleccionada = _soloFecha(fecha);

      _mesVisible = DateTime(
        fecha.year,
        fecha.month,
      );
    });

    widget.onFechaSeleccionada?.call(
      _fechaSeleccionada,
    );
  }

  Map<DateTime, List<Tarea>> _agruparTareas(
      List<Tarea> tareas,
      ) {
    final resultado = <DateTime, List<Tarea>>{};

    for (final tarea in tareas) {
      final fecha = _soloFecha(
        tarea.fechaEntrega,
      );

      resultado
          .putIfAbsent(fecha, () => [])
          .add(tarea);
    }

    return resultado;
  }

  // COMPLETAR TAREA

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
        SnackBar(
          content: Text(
            'Tarea completada: "${tarea.titulo}".',
          ),
        ),
      );
    } catch (_) {
      if (!mounted || !mensajero.mounted) return;

      mensajero.showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo completar la tarea.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _completando.remove(tarea.id);
        });
      }
    }
  }

  // DETALLE DE SESIÓN

  String _hora(DateTime fecha) {
    final h = fecha.hour.toString().padLeft(2, '0');
    final m = fecha.minute.toString().padLeft(2, '0');

    return '$h:$m';
  }

  Future<void> _mostrarSesion(
      Tarea tarea,
      SesionTrabajo sesion,
      ) async {
    final editar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(tarea.titulo),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'Sesión de trabajo',
                style: Theme.of(dialogContext)
                    .textTheme
                    .titleSmall,
              ),
              const SizedBox(height: 16),
              Text(
                'Fecha: ${sesion.inicio.day}/'
                    '${sesion.inicio.month}/'
                    '${sesion.inicio.year}',
              ),
              const SizedBox(height: 8),
              Text(
                'Horario: ${_hora(sesion.inicio)}'
                    ' – ${_hora(sesion.fin)}',
              ),
              const SizedBox(height: 8),
              Text(
                'Duración: '
                    '${sesion.duracionMinutos} minutos',
              ),
              if (tarea.descripcion.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(tarea.descripcion),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cerrar'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Editar tarea'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (editar == true) {
      widget.onEditar(tarea);
    }
  }

  // INTERFAZ PRINCIPAL

  @override
  Widget build(BuildContext context) {
    final tareasProvider =
    context.watch<TareasProvider>();

    final materiasProvider =
    context.watch<MateriasProvider>();

    final planificacion =
    context.watch<PlanificacionProvider>();

    final tema = Theme.of(context).textTheme;

    return AppBackground(
      child: AppContent(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            16,
            24,
            16,
            100,
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'TU ESPACIO ACADÉMICO',
                style: tema.labelMedium?.copyWith(
                  color: AppColors.deepSage,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tu calendario.',
                style: tema.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Organiza tu tiempo, encuentra tu ritmo.',
                style: tema.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),

              CalendarioSelectorVista(
                vista: _vista,
                onChanged: (valor) {
                  setState(() {
                    _vista = valor;
                  });
                },
              ),

              const SizedBox(height: 24),

              if (_vista == VistaCalendario.semanal)
                _contenidoSemanal(planificacion)
              else
                _contenidoMensual(
                  context,
                  tareasProvider,
                  materiasProvider,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // CONTENIDO SEMANAL

  Widget _contenidoSemanal(
      PlanificacionProvider planificacion,
      ) {
    if (planificacion.cargando) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (planificacion.error != null) {
      return Column(
        children: [
          Text(planificacion.error!),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: planificacion.recalcular,
            child: const Text('Recalcular'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalendarioEncabezadoSemanal(
          inicioSemana: _semanaVisible,
          onAnterior: () => _cambiarSemana(-1),
          onSiguiente: () => _cambiarSemana(1),
          onHoy: _irASemanaActual,
        ),

        const SizedBox(height: 24),

        if (!planificacion.tieneDisponibilidad) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.softSage,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Configura tu disponibilidad desde '
                  'tu perfil para comenzar a planificar.',
            ),
          ),
          const SizedBox(height: 16),
        ],

        CalendarioResumen(
          inicioSemana: _semanaVisible,
          planificacion: planificacion,
        ),

        const SizedBox(height: 24),

        CalendarioSemanal(
          inicioSemana: _semanaVisible,
          planificacion: planificacion,
          onSesionSeleccionada: _mostrarSesion,
        ),

        const SizedBox(height: 16),

        const Text(
          'Las franjas verdes claras representan '
              'tu disponibilidad configurada. '
              'Los bloques de colores representan '
              'sesiones de trabajo.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),

        if (planificacion
            .sesionesDeSemana(_semanaVisible)
            .isEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'No hay sesiones planificadas '
                'para esta semana.',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],

        const SizedBox(height: 24),

        CalendarioAlertas(
          planificacion: planificacion,
          onEditar: widget.onEditar,
        ),
      ],
    );
  }

  // CONTENIDO MENSUAL

  Widget _contenidoMensual(
      BuildContext context,
      TareasProvider tareasProvider,
      MateriasProvider materiasProvider,
      ) {
    if (tareasProvider.cargando ||
        materiasProvider.cargando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final error =
        tareasProvider.error ??
            materiasProvider.error;

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            error,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final tareasPorFecha =
    _agruparTareas(tareasProvider.tareas);

    final tareasDelDia =
        tareasPorFecha[_fechaSeleccionada] ?? [];

    final nombresMaterias = {
      for (final materia in materiasProvider.materias)
        materia.id: materia.nombre,
    };

    final calendario = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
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
      _completando.contains(id) ||
          tareasProvider.estaRegenerando(id),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final amplio =
            constraints.maxWidth >= 800;

        if (amplio) {
          return Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: calendario,
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 4,
                child: agenda,
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment:
          CrossAxisAlignment.stretch,
          children: [
            calendario,
            const SizedBox(height: 32),
            agenda,
          ],
        );
      },
    );
  }
}