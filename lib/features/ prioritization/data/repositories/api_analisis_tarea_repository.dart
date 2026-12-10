
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../academic/domain/entities/analisis_tarea.dart';
import '../../../academic/data/models/analisis_tarea_model.dart';
import '../../domain/repositories/analisis_tarea_repository.dart';
import '../../domain/exceptions/rate_limit_exception.dart';

class ApiAnalisisTareaRepository
    implements AnalisisTareaRepository {

  final String baseUrl;
  final Future<String?> Function() obtenerToken;

  const ApiAnalisisTareaRepository({
    required this.baseUrl,
    required this.obtenerToken,
  });

  @override
  Future<AnalisisTarea> analizar({
    required String titulo,
    required String descripcion,
    required String materia,
  }) async {

    final token = await obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'No existe una sesión autenticada.',
      );
    }

    final respuesta = await http.post(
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
    ).timeout(const Duration(seconds: 45));

    if (respuesta.statusCode == 401) {
      throw Exception(
        'Sesión inválida o expirada.',
      );
    }

    if (respuesta.statusCode == 429) {

      final retryAfter = respuesta.headers['retry-after'];

      final segundos = int.tryParse(
        retryAfter?.trim() ?? '',
      ) ?? 60;

      throw RateLimitException(
        segundosEspera: segundos > 0 ? segundos : 1,
      );
    }

    if (respuesta.statusCode != 200) {
      throw Exception(
        'Error de análisis: ${respuesta.statusCode}',
      );
    }

    final datos = jsonDecode(
      utf8.decode(respuesta.bodyBytes),
    ) as Map<String, dynamic>;

    return AnalisisTareaModel.fromMap(datos);
  }
}
