import pytest

from concurrent.futures import ThreadPoolExecutor
from threading import Event, Barrier

from security.concurrency_limiter import (
    ConcurrencyLimiter,
    ConcurrencyLimitError,
)


def test_configuracion_valida():

    limiter = ConcurrencyLimiter(
        max_simultaneas=3
    )

    assert limiter.max_simultaneas == 3


@pytest.mark.parametrize("limite", [0, -1, -10])
def test_configuracion_invalida(limite):

    with pytest.raises(ValueError):

        ConcurrencyLimiter(
            max_simultaneas=limite
        )


def test_adquirir_permiso():

    limiter = ConcurrencyLimiter(
        max_simultaneas=1
    )

    with limiter.adquirir():

        assert limiter.max_simultaneas == 1


def test_permitir_tres_solicitudes():

    limiter = ConcurrencyLimiter(
        max_simultaneas=3
    )

    with limiter.adquirir():
        with limiter.adquirir():
            with limiter.adquirir():
                pass


def test_rechazar_cuarta_solicitud():

    limiter = ConcurrencyLimiter(
        max_simultaneas=3
    )

    with limiter.adquirir():
        with limiter.adquirir():
            with limiter.adquirir():

                with pytest.raises(
                        ConcurrencyLimitError
                ):

                    with limiter.adquirir():
                        pass


def test_liberar_permiso():

    limiter = ConcurrencyLimiter(
        max_simultaneas=1
    )

    with limiter.adquirir():
        pass

    with limiter.adquirir():
        pass


def test_liberar_permiso_despues_de_excepcion():

    limiter = ConcurrencyLimiter(
        max_simultaneas=1
    )

    with pytest.raises(RuntimeError):

        with limiter.adquirir():

            raise RuntimeError(
                "Error simulado de Gemini"
            )

    with limiter.adquirir():
        pass


def test_rechazo_no_altera_permisos():

    limiter = ConcurrencyLimiter(
        max_simultaneas=1
    )

    with limiter.adquirir():

        for _ in range(5):

            with pytest.raises(
                    ConcurrencyLimitError
            ):

                with limiter.adquirir():
                    pass

    with limiter.adquirir():
        pass


def test_solicitudes_concurrentes():

    limiter = ConcurrencyLimiter(
        max_simultaneas=3
    )

    barrera = Barrier(4)
    liberar = Event()

    def solicitud():

        with limiter.adquirir():

            barrera.wait(timeout=5)

            if not liberar.wait(timeout=5):
                raise TimeoutError(
                    "Tiempo de prueba agotado"
                )

            return "completada"

    with ThreadPoolExecutor(
            max_workers=4
    ) as executor:

        futuros = [
            executor.submit(solicitud)
            for _ in range(3)
        ]

        try:

            barrera.wait(timeout=5)

            with pytest.raises(
                    ConcurrencyLimitError
            ):

                with limiter.adquirir():
                    pass

        finally:

            liberar.set()

        resultados = [
            futuro.result(timeout=5)
            for futuro in futuros
        ]

    assert resultados == [
        "completada",
        "completada",
        "completada",
    ]

    with limiter.adquirir():
        pass