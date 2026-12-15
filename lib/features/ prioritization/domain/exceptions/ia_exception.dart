class IAException implements Exception {
  final String codigo;
  final String mensaje;

  const IAException({required this.codigo, required this.mensaje});

  @override
  String toString() => mensaje;
}

class IAAutenticacionException extends IAException {
  const IAAutenticacionException()
    : super(
        codigo: 'IA_AUTENTICACION',
        mensaje:
            'Tu sesión no es válida o ha expirado. '
            'Inicia sesión nuevamente.',
      );
}

class IATimeoutException extends IAException {
  const IATimeoutException()
    : super(
        codigo: 'IA_TIMEOUT',
        mensaje:
            'El servicio de IA tardó demasiado '
            'en responder. Intenta nuevamente.',
      );
}

class IANoDisponibleException extends IAException {
  const IANoDisponibleException()
    : super(
        codigo: 'IA_NO_DISPONIBLE',
        mensaje:
            'El servicio de IA no está disponible '
            'temporalmente.',
      );
}

class IACuotaAgotadaException extends IAException {
  const IACuotaAgotadaException()
    : super(
        codigo: 'IA_CUOTA_AGOTADA',
        mensaje:
            'El servicio de IA alcanzó su límite '
            'de uso. Intenta más tarde.',
      );
}

class IARespuestaInvalidaException extends IAException {
  const IARespuestaInvalidaException()
    : super(
        codigo: 'IA_RESPUESTA_INVALIDA',
        mensaje:
            'El servicio de IA devolvió una '
            'respuesta inválida. Intenta nuevamente.',
      );
}

class IAConfiguracionException extends IAException {
  const IAConfiguracionException()
    : super(
        codigo: 'IA_CONFIGURACION',
        mensaje:
            'El servicio de IA no está disponible '
            'en este momento.',
      );
}

class IAServidorOcupadoException extends IAException {
  final int segundosEspera;

  const IAServidorOcupadoException({required this.segundosEspera})
    : super(
        codigo: 'IA_SERVIDOR_OCUPADO',
        mensaje:
            'Hay demasiados análisis en curso. '
            'Intenta nuevamente en unos segundos.',
      );
}

class IAConexionException extends IAException {
  const IAConexionException()
    : super(
        codigo: 'IA_CONEXION',
        mensaje:
            'No se pudo conectar con el servicio '
            'de IA. Comprueba tu conexión.',
      );
}

class IADatosInvalidosException extends IAException {
  const IADatosInvalidosException()
    : super(
        codigo: 'IA_DATOS_INVALIDOS',
        mensaje:
            'Los datos de la tarea no son válidos '
            'para realizar el análisis.',
      );
}

class IADesconocidaException extends IAException {
  const IADesconocidaException()
    : super(
        codigo: 'IA_ERROR',
        mensaje:
            'No se pudo realizar el análisis de IA. '
            'Intenta nuevamente.',
      );
}
