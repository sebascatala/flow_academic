import 'package:material_ui/material_ui.dart';

class ColoresPlanificacion {
  ColoresPlanificacion._();

  static const Map<String, Color> paleta = {
    'sage': Color(0xFF788472),
    'ocean': Color(0xFF7898B5),
    'lavender': Color(0xFFA08DB8),
    'terracotta': Color(0xFFC28D79),
    'ochre': Color(0xFFC4A46C),
    'rose': Color(0xFFC18FA3),
    'teal': Color(0xFF75A6A0),
    'slate': Color(0xFF8793A6),
  };

  static String idAutomatico(String tareaId) {
    int hash = 0;

    for (final unidad in tareaId.codeUnits) {
      hash = (hash * 31 + unidad) & 0x7FFFFFFF;
    }

    final ids = paleta.keys.toList();

    return ids[hash % ids.length];
  }

  static Color obtener({
    required String tareaId,
    String? colorId,
  }) {
    return paleta[colorId] ??
        paleta[idAutomatico(tareaId)]!;
  }
}