import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../academic/domain/entities/analisis_tarea.dart';
import '../../../academic/data/models/analisis_tarea_model.dart';
import '../../domain/repositories/analisis_tarea_repository.dart';
import '../../domain/exceptions/rate_limit_exception.dart';
import '../../domain/exceptions/ia_exception.dart';

class ApiAnalisisTareaRepository
  implements AnalisisTareaRepository {

  final String baseUrl;
  final Future<String?> Function() obtenerToken;
  final http.Client? clienteHttp;

  const ApiAnalisisTareaRepository({
    required this.baseUrl,
    required this.obtenerToken,
    this.clienteHttp,
  });

  @override
  Future<AnalisisTarea> analizar({
    required String titulo,
    required String descripcion,
    required String materia,
  }) async {

    final token = await obtenerToken();

    if (token == null || token.isEmpty) {
      throw const IAAutenticacionException();
    }

    final http.Response respuesta;

    try {
      final post = clienteHttp?.post ?? http.post;

      respuesta = await post(
        Uri.parse('$baseUrl/analizar-tarea'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'titulo': titulo,
          'descripcion': descripcion,
          'materia': materia,
        }),
      ).timeout(
        const Duration(seconds: 45),
      );

    } on TimeoutException {
      throw const IATimeoutException();

    } on http.ClientException {
      throw const IAConexionException();
    }

    if (respuesta.statusCode != 200) {
      throw _interpretarError(respuesta);
    }

    try {

      final datos = jsonDecode(
        utf8.decode(respuesta.bodyBytes),
      ) as Map<String, dynamic>;

      return AnalisisTareaModel.fromMap(datos);

    } catch (_) {
      throw const IARespuestaInvalidaException();
    }
  }

  IAException _interpretarError(
      http.Response respuesta,
      ) {

    final codigo = _obtenerCodigoError(respuesta);

    switch (respuesta.statusCode) {

      case 401:
        return const IAAutenticacionException();

      case 422:
        return const IADatosInvalidosException();

      case 429:
        return RateLimitException(
          segundosEspera: _obtenerSegundosEspera(
            respuesta,
            valorPredeterminado: 60,
          ),
        );

      case 500:
        if (codigo == 'IA_CONFIGURACION') {
          return const IAConfiguracionException();
        }

        return const IADesconocidaException();

      case 502:
        if (codigo == 'IA_RESPUESTA_INVALIDA') {
          return const IARespuestaInvalidaException();
        }

        return const IADesconocidaException();

      case 503:

        switch (codigo) {

          case 'IA_CUOTA_AGOTADA':
            return const IACuotaAgotadaException();

          case 'IA_SERVIDOR_OCUPADO':
            return IAServidorOcupadoException(
              segundosEspera: _obtenerSegundosEspera(
                respuesta,
                valorPredeterminado: 5,
              ),
            );

          case 'IA_NO_DISPONIBLE':
          default:
            return const IANoDisponibleException();
        }

      case 504:
        return const IATimeoutException();

      default:
        return const IADesconocidaException();
    }
  }

  String? _obtenerCodigoError(
      http.Response respuesta,
      ) {

    try {

      final datos = jsonDecode(
        utf8.decode(respuesta.bodyBytes),
      );

      if (datos is Map<String, dynamic>) {

        final detalle = datos['detail'];

        if (detalle is Map<String, dynamic>) {

          final codigo = detalle['codigo'];

          if (codigo is String) {
            return codigo;
          }
        }
      }

    } catch (_) {
      return null;
    }

    return null;
  }

  int _obtenerSegundosEspera(
      http.Response respuesta, {
        required int valorPredeterminado,
      }) {

    final retryAfter = respuesta.headers['retry-after'];

    final segundos = int.tryParse(
      retryAfter?.trim() ?? '',
    ) ?? valorPredeterminado;

    return segundos > 0 ? segundos : 1;
  }
}