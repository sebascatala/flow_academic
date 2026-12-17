import 'dart:math' as math;

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';

import '../entities/disponibilidad_semanal.dart';
import '../entities/sesion_trabajo.dart';
import '../entities/resultado_planificacion.dart';

class _BloqueDisponible {
  DateTime inicio;
  final DateTime fin;

  _BloqueDisponible({required this.inicio, required this.fin});

  DateTime get fecha => DateTime(inicio.year, inicio.month, inicio.day);

  int get minutosDisponibles => math.max(0, fin.difference(inicio).inMinutes);
}

class _ReglasSesion {
  final int maximoSesion;
  final int maximoDiario;
  final int descanso;

  const _ReglasSesion({
    required this.maximoSesion,
    required this.maximoDiario,
    required this.descanso,
  });
}

class _TareaEnPlanificacion {
  final Tarea tarea;
  final DateTime entrega;
  final _ReglasSesion reglas;

  int minutosPendientes;

  final Map<DateTime, int> cargaPorDia = {};

  _TareaEnPlanificacion({
    required this.tarea,
    required this.entrega,
    required this.reglas,
    required this.minutosPendientes,
  });
}
class MotorPlanificacion {
  final int maximoMinutosSesion;
  final int horizonteDias;

  static const int intervaloMinutos = 15;

  const MotorPlanificacion({
    this.maximoMinutosSesion = 90,
    this.horizonteDias = 365,
  }) : assert(maximoMinutosSesion > 0),
       assert(horizonteDias > 0);

  // PLANIFICACIÓN PRINCIPAL

  ResultadoPlanificacion planificar({
    required List<Tarea> tareas,
    required DisponibilidadSemanal disponibilidad,
    required Map<String, double> prioridades,
    required DateTime desde,
    List<SesionTrabajo> sesionesExistentes = const [],
  }) {
    final sesiones = <SesionTrabajo>[];
    final alertas = <TareaSinPlanificar>[];

    final pendientes = tareas
        .where((t) => t.estado == EstadoTarea.pendiente)
        .toList();

    pendientes.sort((a, b) {
      final prioridadA = prioridades[a.id] ?? 0;
      final prioridadB = prioridades[b.id] ?? 0;

      final orden = prioridadB.compareTo(prioridadA);

      if (orden != 0) return orden;

      final fecha = a.fechaEntrega.compareTo(b.fechaEntrega);

      if (fecha != 0) return fecha;

      return a.id.compareTo(b.id);
    });

    final inicio = _redondearIntervalo(desde);

    final limite = DateTime(
      inicio.year,
      inicio.month,
      inicio.day + horizonteDias,
    );

    final bloques = _generarBloques(
      disponibilidad: disponibilidad,
      desde: inicio,
      hasta: limite,
    );

    final cargaDiaria = <DateTime, int>{};
    final minutosReservados = <String, int>{};

    final sesionesEnCurso = sesionesExistentes
        .where(
          (s) => s.estadoEn(desde) == EstadoSesion.enCurso,
    )
        .toList();

    for (final sesion in sesionesEnCurso) {
      minutosReservados.update(
        sesion.tareaId,
            (valor) => valor + sesion.duracionMinutos,
        ifAbsent: () => sesion.duracionMinutos,
      );

      cargaDiaria.update(
        sesion.fecha,
            (valor) => valor + sesion.duracionMinutos,
        ifAbsent: () => sesion.duracionMinutos,
      );

      _reservarBloque(
        bloques: bloques,
        inicio: sesion.inicio,
        fin: sesion.fin,
      );
    }
    final tareasPlanificables = <_TareaEnPlanificacion>[];
    for (final tarea in pendientes) {
      final duracionRestante = tarea.duracionRestanteMinutos;

      final restante = duracionRestante == null
          ? null
          : math.max(
        0,
        duracionRestante -
            (minutosReservados[tarea.id] ?? 0),
      );

      if (!tarea.tieneDuracionEstimada || restante == null) {
        alertas.add(
          TareaSinPlanificar(
            tareaId: tarea.id,
            minutosPendientes: null,
            motivo: MotivoSinPlanificar.sinDuracion,
          ),
        );

        continue;
      }

      if (restante <= 0) continue;

      final entrega = DateTime(
        tarea.fechaEntrega.year,
        tarea.fechaEntrega.month,
        tarea.fechaEntrega.day + 1,
      );

      if (!entrega.isAfter(desde)) {
        alertas.add(
          TareaSinPlanificar(
            tareaId: tarea.id,
            minutosPendientes: restante,
            motivo: MotivoSinPlanificar.vencida,
          ),
        );

        continue;
      }

      if (disponibilidad.estaVacia) {
        alertas.add(
          TareaSinPlanificar(
            tareaId: tarea.id,
            minutosPendientes: restante,
            motivo: MotivoSinPlanificar.sinDisponibilidad,
          ),
        );

        continue;
      }

      final reglas = _obtenerReglas(tarea);

      final elemento = _TareaEnPlanificacion(
        tarea: tarea,
        entrega: entrega,
        reglas: reglas,
        minutosPendientes: restante,
      );

      // Contabilizar sesiones que ya están en curso.
      for (final sesion in sesionesEnCurso) {
        if (sesion.tareaId != tarea.id) continue;

        elemento.cargaPorDia.update(
          sesion.fecha,
              (valor) => valor + sesion.duracionMinutos,
          ifAbsent: () => sesion.duracionMinutos,
        );
      }

      tareasPlanificables.add(elemento);
    }

  // ETAPA 1: COBERTURA INICIAL

  final coberturaInicial = [...tareasPlanificables];

  coberturaInicial.sort((a, b) {
  final porEntrega = a.entrega.compareTo(b.entrega);

  if (porEntrega != 0) return porEntrega;

  final prioridadA = prioridades[a.tarea.id] ?? 0;
  final prioridadB = prioridades[b.tarea.id] ?? 0;

  final porPrioridad =
  prioridadB.compareTo(prioridadA);

  if (porPrioridad != 0) return porPrioridad;

  return a.tarea.id.compareTo(b.tarea.id);
  });

  for (final elemento in coberturaInicial) {
  _asignarTurno(
  elemento: elemento,
  bloques: bloques,
  sesiones: sesiones,
  cargaDiaria: cargaDiaria,
  respetarLimiteDiario: true,
  preferirInicioTemprano: true,
  );
  }

  // ETAPA 2: DISTRIBUCIÓN POR RONDAS

  _distribuirPorRondas(
  tareas: tareasPlanificables,
  bloques: bloques,
  sesiones: sesiones,
  cargaDiaria: cargaDiaria,
  respetarLimiteDiario: true,
  );

  // ETAPA 3: APROVECHAR CAPACIDAD ADICIONAL

  _distribuirPorRondas(
  tareas: tareasPlanificables,
  bloques: bloques,
  sesiones: sesiones,
  cargaDiaria: cargaDiaria,
  respetarLimiteDiario: false,
  );

  // GENERAR ALERTAS FINALES

  for (final elemento in tareasPlanificables) {
  if (elemento.minutosPendientes <= 0) continue;

  alertas.add(
  TareaSinPlanificar(
  tareaId: elemento.tarea.id,
  minutosPendientes: elemento.minutosPendientes,
  motivo: elemento.entrega.isAfter(limite)
  ? MotivoSinPlanificar.fueraDelHorizonte
      : MotivoSinPlanificar.tiempoInsuficiente,
  ),
  );
  }
    sesiones.sort((a, b) => a.inicio.compareTo(b.inicio));

    return ResultadoPlanificacion(sesiones: sesiones, alertas: alertas);
  }

  // REGLAS SEGÚN DIFICULTAD

  _ReglasSesion _obtenerReglas(Tarea tarea) {
    final dificultad = tarea.dificultad.clamp(1, 5);

    final reglas = switch (dificultad) {
      1 => const _ReglasSesion(
        maximoSesion: 90,
        maximoDiario: 180,
        descanso: 5,
      ),
      2 => const _ReglasSesion(
        maximoSesion: 75,
        maximoDiario: 150,
        descanso: 5,
      ),
      3 => const _ReglasSesion(
        maximoSesion: 60,
        maximoDiario: 120,
        descanso: 10,
      ),
      4 => const _ReglasSesion(
        maximoSesion: 45,
        maximoDiario: 90,
        descanso: 15,
      ),
      _ => const _ReglasSesion(
        maximoSesion: 30,
        maximoDiario: 60,
        descanso: 15,
      ),
    };

    return _ReglasSesion(
      maximoSesion: math.min(reglas.maximoSesion, maximoMinutosSesion),
      maximoDiario: reglas.maximoDiario,
      descanso: reglas.descanso,
    );
  }

  // PLANIFICACIÓN DE TAREAS FRAGMENTADAS

// DISTRIBUCIÓN POR RONDAS

void _distribuirPorRondas({
  required List<_TareaEnPlanificacion> tareas,
  required List<_BloqueDisponible> bloques,
  required List<SesionTrabajo> sesiones,
  required Map<DateTime, int> cargaDiaria,
  required bool respetarLimiteDiario,
}) {
  bool huboAvance;

  do {
    huboAvance = false;

    for (final elemento in tareas) {
      if (elemento.minutosPendientes <= 0) {
        continue;
      }

      final avance = _asignarTurno(
        elemento: elemento,
        bloques: bloques,
        sesiones: sesiones,
        cargaDiaria: cargaDiaria,
        respetarLimiteDiario: respetarLimiteDiario,
      );

      if (avance) {
        huboAvance = true;
      }
    }
  } while (huboAvance);
}

// ASIGNAR UN TURNO DE PLANIFICACIÓN

bool _asignarTurno({
  required _TareaEnPlanificacion elemento,
  required List<_BloqueDisponible> bloques,
  required List<SesionTrabajo> sesiones,
  required Map<DateTime, int> cargaDiaria,
  required bool respetarLimiteDiario,
  bool preferirInicioTemprano = false,
}) {
  if (elemento.minutosPendientes <= 0) {
    return false;
  }

  final anterior = elemento.minutosPendientes;

  if (!elemento.tarea.permiteFragmentacion) {
    elemento.minutosPendientes = _planificarContinua(
      tarea: elemento.tarea,
      minutos: elemento.minutosPendientes,
      entrega: elemento.entrega,
      bloques: bloques,
      sesiones: sesiones,
      cargaDiaria: cargaDiaria,
      reglas: elemento.reglas,
    );
  } else {
    elemento.minutosPendientes = _distribuir(
      tarea: elemento.tarea,
      pendientes: elemento.minutosPendientes,
      entrega: elemento.entrega,
      bloques: bloques,
      sesiones: sesiones,
      cargaDiaria: cargaDiaria,
      cargaTareaPorDia: elemento.cargaPorDia,
      reglas: elemento.reglas,
      respetarLimiteDiario: respetarLimiteDiario,
      preferirInicioTemprano: preferirInicioTemprano,
    );
  }

  return elemento.minutosPendientes < anterior;
}
  // DISTRIBUCIÓN EQUILIBRADA
// DISTRIBUCIÓN DE UNA SESIÓN

int _distribuir({
  required Tarea tarea,
  required int pendientes,
  required DateTime entrega,
  required List<_BloqueDisponible> bloques,
  required List<SesionTrabajo> sesiones,
  required Map<DateTime, int> cargaDiaria,
  required Map<DateTime, int> cargaTareaPorDia,
  required _ReglasSesion reglas,
  required bool respetarLimiteDiario,
  bool preferirInicioTemprano = false,
}) {
  if (pendientes <= 0) return 0;

  final candidatos = bloques.where((bloque) {
    if (!bloque.inicio.isBefore(entrega)) {
      return false;
    }

    if (_minutosHastaEntrega(bloque, entrega) <= 0) {
      return false;
    }

    if (respetarLimiteDiario) {
      final carga = cargaTareaPorDia[bloque.fecha] ?? 0;

      if (carga >= reglas.maximoDiario) {
        return false;
      }
    }

    return true;
  }).toList();

  if (candidatos.isEmpty) return pendientes;

  candidatos.sort((a, b) {
    // La primera sesión debe comenzar lo antes posible.
    if (preferirInicioTemprano) {
      return a.inicio.compareTo(b.inicio);
    }

    // Equilibrar la distribución de cada tarea.
    final cargaTareaA = cargaTareaPorDia[a.fecha] ?? 0;
    final cargaTareaB = cargaTareaPorDia[b.fecha] ?? 0;

    final porTarea = cargaTareaA.compareTo(cargaTareaB);

    if (porTarea != 0) return porTarea;

    // Equilibrar la carga académica total.
    final cargaA = cargaDiaria[a.fecha] ?? 0;
    final cargaB = cargaDiaria[b.fecha] ?? 0;

    final porCarga = cargaA.compareTo(cargaB);

    if (porCarga != 0) return porCarga;

    return a.inicio.compareTo(b.inicio);
  });

  final bloque = candidatos.first;
  final fecha = bloque.fecha;

  final disponibles = _minutosHastaEntrega(
    bloque,
    entrega,
  );

  int minutosSesion = math.min(
    pendientes,
    math.min(disponibles, reglas.maximoSesion),
  );

  if (respetarLimiteDiario) {
    final cargaActual = cargaTareaPorDia[fecha] ?? 0;

    final capacidadDiaria =
        reglas.maximoDiario - cargaActual;

    minutosSesion = math.min(
      minutosSesion,
      capacidadDiaria,
    );
  }

  if (minutosSesion <= 0) return pendientes;

  _registrarSesion(
    tarea: tarea,
    bloque: bloque,
    minutos: minutosSesion,
    descanso: reglas.descanso,
    sesiones: sesiones,
    cargaDiaria: cargaDiaria,
  );

  cargaTareaPorDia[fecha] =
      (cargaTareaPorDia[fecha] ?? 0) + minutosSesion;

  return pendientes - minutosSesion;
}

  // TAREAS QUE NO PERMITEN FRAGMENTACIÓN

  int _planificarContinua({
    required Tarea tarea,
    required int minutos,
    required DateTime entrega,
    required List<_BloqueDisponible> bloques,
    required List<SesionTrabajo> sesiones,
    required Map<DateTime, int> cargaDiaria,
    required _ReglasSesion reglas,
  }) {
    for (final bloque in bloques) {
      if (!bloque.inicio.isBefore(entrega)) continue;

      final disponibles = _minutosHastaEntrega(bloque, entrega);

      if (disponibles < minutos) continue;

      _registrarSesion(
        tarea: tarea,
        bloque: bloque,
        minutos: minutos,
        descanso: reglas.descanso,
        sesiones: sesiones,
        cargaDiaria: cargaDiaria,
      );

      return 0;
    }

    return minutos;
  }
// RESERVAR HORARIOS EXISTENTES

  void _reservarBloque({
    required List<_BloqueDisponible> bloques,
    required DateTime inicio,
    required DateTime fin,
  }) {
    final resultado = <_BloqueDisponible>[];

    for (final bloque in bloques) {
      final seSuperpone =
          bloque.inicio.isBefore(fin) &&
              bloque.fin.isAfter(inicio);

      if (!seSuperpone) {
        resultado.add(bloque);
        continue;
      }

      // Tiempo disponible antes de la sesión.
      if (bloque.inicio.isBefore(inicio)) {
        resultado.add(
          _BloqueDisponible(
            inicio: bloque.inicio,
            fin: inicio,
          ),
        );
      }

      // Tiempo disponible después de la sesión.
      if (bloque.fin.isAfter(fin)) {
        final siguienteInicio =
        _redondearIntervalo(fin);

        if (siguienteInicio.isBefore(bloque.fin)) {
          resultado.add(
            _BloqueDisponible(
              inicio: siguienteInicio,
              fin: bloque.fin,
            ),
          );
        }
      }
    }

    resultado.sort(
          (a, b) => a.inicio.compareTo(b.inicio),
    );

    bloques
      ..clear()
      ..addAll(resultado);
  }
  // REGISTRO DE SESIONES

  void _registrarSesion({
    required Tarea tarea,
    required _BloqueDisponible bloque,
    required int minutos,
    required int descanso,
    required List<SesionTrabajo> sesiones,
    required Map<DateTime, int> cargaDiaria,
  }) {
    final inicioSesion = bloque.inicio;

    final fecha = _soloFecha(inicioSesion);

    final finSesion = inicioSesion.add(Duration(minutes: minutos));

    sesiones.add(
      SesionTrabajo(tareaId: tarea.id, inicio: inicioSesion, fin: finSesion),
    );

    cargaDiaria[fecha] = (cargaDiaria[fecha] ?? 0) + minutos;

    final siguienteInicio = _redondearIntervalo(
      finSesion.add(Duration(minutes: descanso)),
    );

    bloque.inicio = siguienteInicio.isAfter(bloque.fin)
        ? bloque.fin
        : siguienteInicio;
  }

  // DISPONIBILIDAD ANTES DE LA ENTREGA

  int _minutosHastaEntrega(_BloqueDisponible bloque, DateTime entrega) {
    final finDisponible = bloque.fin.isBefore(entrega) ? bloque.fin : entrega;

    return math.max(0, finDisponible.difference(bloque.inicio).inMinutes);
  }

  // GENERACIÓN DE BLOQUES DISPONIBLES

  List<_BloqueDisponible> _generarBloques({
    required DisponibilidadSemanal disponibilidad,
    required DateTime desde,
    required DateTime hasta,
  }) {
    final bloques = <_BloqueDisponible>[];

    var dia = _soloFecha(desde);

    while (dia.isBefore(hasta)) {
      final franjas = disponibilidad.franjasDe(dia.weekday);

      for (final franja in franjas) {
        var inicio = DateTime(
          dia.year,
          dia.month,
          dia.day,
          0,
          franja.inicioMinutos,
        );

        var fin = DateTime(dia.year, dia.month, dia.day, 0, franja.finMinutos);

        if (inicio.isBefore(desde)) {
          inicio = desde;
        }

        if (fin.isAfter(hasta)) {
          fin = hasta;
        }

        inicio = _redondearIntervalo(inicio);

        if (fin.isAfter(inicio)) {
          bloques.add(_BloqueDisponible(inicio: inicio, fin: fin));
        }
      }

      dia = DateTime(dia.year, dia.month, dia.day + 1);
    }

    bloques.sort((a, b) => a.inicio.compareTo(b.inicio));

    return bloques;
  }

  // UTILIDADES TEMPORALES

  DateTime _soloFecha(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day);
  }

  DateTime _redondearIntervalo(DateTime fecha) {
    final base = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      fecha.hour,
      fecha.minute,
    );

    final minuto = base.isBefore(fecha)
        ? base.add(const Duration(minutes: 1))
        : base;

    final resto = minuto.minute % intervaloMinutos;

    if (resto == 0) return minuto;

    return minuto.add(Duration(minutes: intervaloMinutos - resto));
  }
}
