import 'package:shared_preferences/shared_preferences.dart';

class OnboardingStorage {
  final SharedPreferencesAsync _preferences =
  SharedPreferencesAsync();

  String _clave(String usuarioId) {
    return 'flowacademic_onboarding_v1_$usuarioId';
  }

  Future<bool> completado(String usuarioId) async {
    return await _preferences.getBool(
      _clave(usuarioId),
    ) ??
        false;
  }

  Future<void> marcarCompletado(
      String usuarioId,
      ) async {
    await _preferences.setBool(
      _clave(usuarioId),
      true,
    );
  }
}