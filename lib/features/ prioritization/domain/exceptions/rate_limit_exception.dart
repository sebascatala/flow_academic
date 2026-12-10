
class RateLimitException implements Exception {
  final int segundosEspera;

  const RateLimitException({
    required this.segundosEspera,
  });

  @override
  String toString() {
    return 'Límite de solicitudes alcanzado. '
        'Intenta nuevamente en $segundosEspera segundos.';
  }
}
