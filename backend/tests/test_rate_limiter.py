
import pytest

from unittest.mock import patch
from concurrent.futures import ThreadPoolExecutor

from fastapi import HTTPException
from security.rate_limiter import RateLimiter


@pytest.fixture
def limiter():
    return RateLimiter(
        max_solicitudes=10,
        ventana_segundos=60,
    )


def test_primera_solicitud_permitida(limiter):
    limiter.verificar("usuario-1")


def test_diez_solicitudes_permitidas(limiter):
    for _ in range(10):
        limiter.verificar("usuario-1")


def test_limite_superado(limiter):
    for _ in range(10):
        limiter.verificar("usuario-1")

    with pytest.raises(HTTPException) as error:
        limiter.verificar("usuario-1")

    assert error.value.status_code == 429


def test_mensaje_limite_superado(limiter):
    for _ in range(10):
        limiter.verificar("usuario-1")

    with pytest.raises(HTTPException) as error:
        limiter.verificar("usuario-1")

    assert error.value.detail == (
        "Demasiadas solicitudes. "
        "Intenta nuevamente mas tarde."
    )


def test_retry_after(limiter):
    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=100.0,
    ):
        for _ in range(10):
            limiter.verificar("usuario-1")

    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=120.0,
    ):
        with pytest.raises(HTTPException) as error:
            limiter.verificar("usuario-1")

    assert error.value.headers["Retry-After"] == "40"


def test_usuarios_independientes(limiter):
    for _ in range(10):
        limiter.verificar("usuario-1")

    with pytest.raises(HTTPException):
        limiter.verificar("usuario-1")

    limiter.verificar("usuario-2")


def test_ventana_expirada(limiter):
    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=100.0,
    ):
        for _ in range(10):
            limiter.verificar("usuario-1")

    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=160.0,
    ):
        limiter.verificar("usuario-1")


def test_ventana_no_expirada(limiter):
    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=100.0,
    ):
        for _ in range(10):
            limiter.verificar("usuario-1")

    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=159.0,
    ):
        with pytest.raises(HTTPException) as error:
            limiter.verificar("usuario-1")

    assert error.value.status_code == 429
    assert error.value.headers["Retry-After"] == "1"


def test_ventana_deslizante(limiter):
    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=100.0,
    ):
        for _ in range(5):
            limiter.verificar("usuario-1")

    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=130.0,
    ):
        for _ in range(5):
            limiter.verificar("usuario-1")

    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=160.0,
    ):
        for _ in range(5):
            limiter.verificar("usuario-1")

        with pytest.raises(HTTPException) as error:
            limiter.verificar("usuario-1")

    assert error.value.status_code == 429


def test_limpieza_registros_expirados(limiter):
    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=100.0,
    ):
        limiter.verificar("usuario-1")

    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=161.0,
    ):
        limiter.verificar("usuario-2")

    assert "usuario-1" not in limiter._solicitudes
    assert "usuario-2" in limiter._solicitudes


@pytest.mark.parametrize(
    "max_solicitudes, ventana_segundos",
    [
        (0, 60),
        (-1, 60),
        (10, 0),
        (10, -1),
    ],
)
def test_configuracion_invalida(
        max_solicitudes,
        ventana_segundos,
):
    with pytest.raises(ValueError):
        RateLimiter(
            max_solicitudes=max_solicitudes,
            ventana_segundos=ventana_segundos,
        )


def test_solicitudes_concurrentes(limiter):

    def enviar_solicitud(_):
        try:
            limiter.verificar("usuario-1")
            return 200
        except HTTPException as error:
            return error.status_code

    with patch(
            "security.rate_limiter.time.monotonic",
            return_value=100.0,
    ):
        with ThreadPoolExecutor(max_workers=20) as executor:
            resultados = list(
                executor.map(enviar_solicitud, range(20))
            )

    assert resultados.count(200) == 10
    assert resultados.count(429) == 10
