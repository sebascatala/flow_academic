import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/disponibilidad_semanal.dart';
import '../../domain/entities/franja_horaria.dart';
import '../../domain/repositories/disponibilidad_repository.dart';
import '../../domain/services/validador_disponibilidad.dart';

class DisponibilidadProvider extends ChangeNotifier {
  DisponibilidadProvider({
    required this.repositorio,
    required this.usuarioId,
  }) {
    _observar();
  }

  final DisponibilidadRepository repositorio;
  final String usuarioId;

  StreamSubscription<DisponibilidadSemanal?>? _sub;

  DisponibilidadSemanal _disponibilidad =
  DisponibilidadSemanal.vacia();

  bool _configurada = false;
  bool _cargando = true;
  bool _guardando = false;
  bool _disposed = false;

  String? _error;

  DisponibilidadSemanal get disponibilidad =>
      _disponibilidad;

  bool get configurada => _configurada;
  bool get cargando => _cargando;
  bool get guardando => _guardando;

  String? get error => _error;

  void _notificar() {
    if (!_disposed) notifyListeners();
  }

  void _observar() {
    _sub = repositorio.observar(usuarioId).listen(
          (datos) {
        _configurada = datos != null;

        _disponibilidad =
            datos ?? DisponibilidadSemanal.vacia();

        _cargando = false;
        _error = null;

        _notificar();
      },
      onError: (_) {
        _cargando = false;
        _error = 'No pudimos recuperar tu disponibilidad.';

        _notificar();
      },
    );
  }

  Future<void> reintentar() async {
    if (_guardando || _cargando) return;

    _cargando = true;
    _error = null;
    _notificar();

    await _sub?.cancel();

    if (!_disposed) {
      _observar();
    }
  }

  Future<void> agregarFranja({
    required int dia,
    required FranjaHoraria franja,
  }) async {
    final existentes =
    _disponibilidad.franjasDe(dia);

    final error = ValidadorDisponibilidad.validarFranja(
      inicio: franja.inicioMinutos,
      fin: franja.finMinutos,
      existentes: existentes,
    );

    if (error != null) {
      throw ArgumentError(error);
    }

    final nueva = _disponibilidad.actualizarDia(
      dia,
      [...existentes, franja],
    );

    await _guardar(nueva);
  }

  Future<void> eliminarFranja({
    required int dia,
    required FranjaHoraria franja,
  }) async {
    final franjas = _disponibilidad
        .franjasDe(dia)
        .where((f) => f != franja)
        .toList();

    final nueva = _disponibilidad.actualizarDia(
      dia,
      franjas,
    );

    await _guardar(nueva);
  }

  Future<void> _guardar(
      DisponibilidadSemanal nueva,
      ) async {
    if (_guardando || _cargando || _error != null) {
      throw StateError(
        'La disponibilidad no está lista para modificarse.',
      );
    }

    _guardando = true;
    _notificar();

    try {
      await repositorio.guardar(
        usuarioId,
        nueva,
      );

      if (!_disposed) {
        _disponibilidad = nueva;
        _configurada = true;
      }
    } finally {
      _guardando = false;
      _notificar();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}