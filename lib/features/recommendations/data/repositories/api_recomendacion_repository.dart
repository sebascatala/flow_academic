import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/recomendacion.dart';
import '../../domain/repositories/recomendacion_repository.dart';

class ApiRecomendacionRepository implements RecomendacionRepository {
  final String baseUrl;
  final Future<String?> Function() obtenerToken;

  const ApiRecomendacionRepository({
    required this.baseUrl,
    required this.obtenerToken,
  });

  @override
  Future<List<Recomendacion>> recomendar({
    required String titulo,
    required String descripcion,
    required String materia,
  }) async {
    final token = await obtenerToken();
    if (token == null) {
      throw const RecomendacionException('Vuelve a iniciar sesión.');
    }

    try {
      final r = await http
          .post(
            Uri.parse('$baseUrl/recomendar-recursos'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'titulo': titulo,
              'descripcion': descripcion,
              'materia': materia,
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (r.statusCode == 429) {
        throw const RecomendacionException(
          'Demasiadas solicitudes. Espera un minuto.',
        );
      }
      if (r.statusCode != 200) {
        throw const RecomendacionException(
          'No se pudieron obtener recomendaciones.',
        );
      }

      final datos =
          jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      return [
        for (final m in datos['recursos'] as List)
          Recomendacion(
            tipo: m['tipo'] as String,
            titulo: m['titulo'] as String,
            url: m['url'] as String,
            fuente: m['fuente'] as String? ?? '',
            miniatura: m['miniatura'] as String?,
          ),
      ];
    } on TimeoutException {
      throw const RecomendacionException('El servidor tardó demasiado.');
    } on http.ClientException {
      throw const RecomendacionException('No hay conexión con el servidor.');
    }
  }
}
