import 'package:material_ui/material_ui.dart';

class TareaColores {
  TareaColores._();

  static const Map<String, Color> paleta = {
    'sage': Color(0xFF788472),
    'dusty_blue': Color(0xFF849DB8),
    'clay': Color(0xFFC39B78),
    'lavender': Color(0xFFA79BBE),
    'dusty_rose': Color(0xFFC18C91),
    'soft_teal': Color(0xFF78A5A1),
    'muted_gold': Color(0xFFC5B477),
    'slate': Color(0xFF8C95A3),
    'terracotta': Color(0xFFBC8978),
  };

  static const Map<String, String> nombres = {
    'sage': 'Sage',
    'dusty_blue': 'Azul',
    'clay': 'Arena',
    'lavender': 'Lavanda',
    'dusty_rose': 'Rosa',
    'soft_teal': 'Turquesa',
    'muted_gold': 'Dorado',
    'slate': 'Gris azulado',
    'terracotta': 'Terracota',
  };

  static String automatico(String tareaId) {
    var hash = 0;

    for (final unidad in tareaId.codeUnits) {
      hash = (hash * 31 + unidad) & 0x7FFFFFFF;
    }

    final ids = paleta.keys.toList();

    return ids[hash % ids.length];
  }

  static String resolverId(
      String? colorId,
      String tareaId,
      ) {
    if (colorId != null &&
        paleta.containsKey(colorId)) {
      return colorId;
    }

    return automatico(tareaId);
  }

  static Color obtener(
      String? colorId,
      String tareaId,
      ) {
    return paleta[resolverId(colorId, tareaId)]!;
  }
}