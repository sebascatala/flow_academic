from contextlib import contextmanager
from threading import BoundedSemaphore


class ConcurrencyLimitError(Exception):
    pass


class ConcurrencyLimiter:

    def __init__(self, max_simultaneas: int = 3):

        if max_simultaneas <= 0:
            raise ValueError(
                "El limite de concurrencia debe ser positivo"
            )

        self.max_simultaneas = max_simultaneas

        self._semaforo = BoundedSemaphore(
            value=max_simultaneas
        )

    @contextmanager
    def adquirir(self):

        adquirido = self._semaforo.acquire(
            blocking=False
        )

        if not adquirido:
            raise ConcurrencyLimitError(
                "El servidor de IA esta ocupado"
            )

        try:
            yield

        finally:
            self._semaforo.release()


concurrency_limiter = ConcurrencyLimiter(
    max_simultaneas=3,
)