import 'ia_exception.dart';

class RateLimitException extends IAException {
  final int segundosEspera;

  const RateLimitException({required this.segundosEspera})
    : super(
        codigo: 'IA_RATE_LIMIT',
        mensaje:
            'Límite de solicitudes alcanzado. '
            'Intenta nuevamente en $segundosEspera segundos.',
      );
}
