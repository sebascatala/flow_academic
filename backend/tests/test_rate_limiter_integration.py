
import pytest

from unittest.mock import patch
from fastapi.testclient import TestClient

from main import app
from security.firebase_auth import verificar_token
from security.rate_limiter import RateLimiter
from schemas.tarea_schema import AnalisisTarea


@pytest.fixture
def entorno():
    limiter = RateLimiter(
        max_solicitudes=10,
        ventana_segundos=60,
    )

    usuario = {"id": "usuario-prueba-1"}

    overrides_originales = app.dependency_overrides.copy()

    app.dependency_overrides[verificar_token] = (
        lambda: usuario["id"]
    )

    try:
        with patch("main.rate_limiter", limiter):
            with TestClient(app) as client:
                yield client, usuario, limiter
    finally:
        app.dependency_overrides.clear()
        app.dependency_overrides.update(
            overrides_originales
        )


@pytest.fixture
def tarea_valida():
    return {
        "titulo": "Proyecto de base de datos",
        "descripcion": "Disenar una base de datos relacional",
        "materia": "Bases de Datos",
    }


@pytest.fixture
def analisis_valido():
    return AnalisisTarea(
        complejidad=4,
        esfuerzo=4,
        tiempo_estimado_minutos=180,
        temas=["SQL", "Bases de datos"],
        requiere_investigacion=True,
        requiere_practica=True,
        justificacion="Requiere conocimientos tecnicos.",
    )


def test_endpoint_permite_diez_solicitudes(
        entorno,
        tarea_valida,
        analisis_valido,
):
    client, _, _ = entorno

    with patch("main.analizar_tarea") as mock:
        mock.return_value = analisis_valido

        for _ in range(10):
            respuesta = client.post(
                "/analizar-tarea",
                json=tarea_valida,
            )

            assert respuesta.status_code == 200

        assert mock.call_count == 10


def test_endpoint_bloquea_solicitud_numero_once(
        entorno,
        tarea_valida,
        analisis_valido,
):
    client, _, _ = entorno

    with patch("main.analizar_tarea") as mock:
        mock.return_value = analisis_valido

        for _ in range(10):
            client.post(
                "/analizar-tarea",
                json=tarea_valida,
            )

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 429
        assert "detail" in respuesta.json()

        assert mock.call_count == 10


def test_endpoint_incluye_retry_after(
        entorno,
        tarea_valida,
        analisis_valido,
):
    client, _, _ = entorno

    with patch("main.analizar_tarea") as mock:
        mock.return_value = analisis_valido

        for _ in range(10):
            client.post(
                "/analizar-tarea",
                json=tarea_valida,
            )

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 429
        assert "Retry-After" in respuesta.headers

        segundos = int(
            respuesta.headers["Retry-After"]
        )

        assert 1 <= segundos <= 60


def test_endpoint_limites_independientes(
        entorno,
        tarea_valida,
        analisis_valido,
):
    client, usuario, _ = entorno

    with patch("main.analizar_tarea") as mock:
        mock.return_value = analisis_valido

        for _ in range(10):
            client.post(
                "/analizar-tarea",
                json=tarea_valida,
            )

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 429

        usuario["id"] = "usuario-prueba-2"

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 200
        assert mock.call_count == 11


def test_endpoint_solicitud_invalida_no_consume_limite(
        entorno,
        tarea_valida,
        analisis_valido,
):
    client, _, _ = entorno

    with patch("main.analizar_tarea") as mock:
        mock.return_value = analisis_valido

        for _ in range(10):
            respuesta = client.post(
                "/analizar-tarea",
                json={"titulo": ""},
            )

            assert respuesta.status_code == 422

        mock.assert_not_called()

        for _ in range(10):
            respuesta = client.post(
                "/analizar-tarea",
                json=tarea_valida,
            )

            assert respuesta.status_code == 200

        assert mock.call_count == 10


def test_endpoint_sin_token_no_consume_limite(
        entorno,
        tarea_valida,
):
    client, _, limiter = entorno

    app.dependency_overrides.pop(
        verificar_token, None
    )

    with patch("main.analizar_tarea") as mock:
        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 401

        mock.assert_not_called()

        assert not limiter._solicitudes
