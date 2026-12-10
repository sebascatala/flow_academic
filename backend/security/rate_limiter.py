
import time
import math

from collections import deque
from threading import Lock

from fastapi import HTTPException, status


class RateLimiter:

    def __init__(
            self,
            max_solicitudes: int = 10,
            ventana_segundos: int = 60,
    ):
        if max_solicitudes <= 0 or ventana_segundos <= 0:
            raise ValueError("Configuracion de limite invalida")

        self.max_solicitudes = max_solicitudes
        self.ventana_segundos = ventana_segundos

        self._solicitudes: dict[str, deque[float]] = {}
        self._lock = Lock()

    def verificar(self, usuario_id: str) -> None:

        with self._lock:

            ahora = time.monotonic()

            limite = ahora - self.ventana_segundos

            # Eliminar registros expirados
            for uid, registros in list(
                    self._solicitudes.items()
            ):
                while registros and registros[0] <= limite:
                    registros.popleft()

                if not registros:
                    del self._solicitudes[uid]

            historial = self._solicitudes.setdefault(
                usuario_id,
                deque(),
            )

            # Verificar el limite del usuario
            if len(historial) >= self.max_solicitudes:

                espera = max(
                    1,
                    math.ceil(
                        historial[0]
                        + self.ventana_segundos
                        - ahora
                    ),
                )

                raise HTTPException(
                    status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                    detail=(
                        "Demasiadas solicitudes. "
                        "Intenta nuevamente mas tarde."
                    ),
                    headers={
                        "Retry-After": str(espera)
                    },
                )

            historial.append(ahora)


rate_limiter = RateLimiter(
    max_solicitudes=10,
    ventana_segundos=60,
)
