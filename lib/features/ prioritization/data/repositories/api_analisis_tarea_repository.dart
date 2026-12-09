import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../academic/domain/entities/analisis_tarea.dart';
import '../../../academic/data/models/analisis_tarea_model.dart';
import '../../domain/repositories/analisis_tarea_repository.dart';

class ApiAnalisisTareaRepository
    implements AnalisisTareaRepository {

  final String baseUrl;

  const ApiAnalisisTareaRepository({
    required this.baseUrl,
  });

  @override
  Future<AnalisisTarea> analizar({
    required String titulo,
    required String descripcion,
    required String materia,
  }) async {

    final respuesta = await http.post(
      Uri.parse('$baseUrl/analizar-tarea'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'titulo': titulo,
        'descripcion': descripcion,
        'materia': materia,
      }),
    ).timeout(const Duration(seconds: 45));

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