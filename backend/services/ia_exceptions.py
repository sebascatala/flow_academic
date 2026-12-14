class IAError(Exception):
    codigo = "IA_ERROR"
    mensaje = "Ocurrió un error en el servicio de inteligencia artificial."

    def __init__(self, mensaje: str | None = None):
        super().__init__(mensaje or self.mensaje)


class IATimeoutError(IAError):
    codigo = "IA_TIMEOUT"
    mensaje = "El servicio de IA tardó demasiado en responder."


class IANoDisponibleError(IAError):
    codigo = "IA_NO_DISPONIBLE"
    mensaje = "El servicio de IA no está disponible temporalmente."


class IACuotaAgotadaError(IAError):
    codigo = "IA_CUOTA_AGOTADA"
    mensaje = "El servicio de IA alcanzó su límite de uso."


class IARespuestaInvalidaError(IAError):
    codigo = "IA_RESPUESTA_INVALIDA"
    mensaje = "El servicio de IA devolvió una respuesta inválida."


class IAConfiguracionError(IAError):
    codigo = "IA_CONFIGURACION"
    mensaje = "El servicio de IA no está configurado correctamente."