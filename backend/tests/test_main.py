
import pytest

from unittest.mock import patch
from fastapi.testclient import TestClient

from main import app
from schemas.tarea_schema import AnalisisTarea


client = TestClient(app)


@pytest.fixture
def tarea_valida():
    return {
        "titulo": "Desarrollo de una API REST",
        "descripcion": "Implementar autenticacion JWT",
        "materia": "Ingenieria de Software"
    }


@pytest.fixture
def analisis_valido():
    return AnalisisTarea(
        complejidad=4,
        esfuerzo=4,
        tiempo_estimado_minutos=240,
        temas=[
            "API REST",
            "Autenticacion JWT"
        ],
        requiere_investigacion=True,
        requiere_practica=True,
        justificacion="Requiere conocimientos de backend."
    )


def test_endpoint_inicio():
    respuesta = client.get("/")

    assert respuesta.status_code == 200
    assert respuesta.json() == {
        "mensaje": "FlowAcademic API funcionando"
    }


def test_analizar_tarea_correctamente(
        tarea_valida, analisis_valido
):
    with patch("main.analizar_tarea") as mock:
        mock.return_value = analisis_valido

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida
        )

        assert respuesta.status_code == 200

        datos = respuesta.json()

        assert datos == analisis_valido.model_dump()

        mock.assert_called_once()


@pytest.mark.parametrize("titulo", ["", "   ", "a" * 201])
def test_titulo_invalido(titulo, tarea_valida):
    tarea_valida["titulo"] = titulo

    with patch("main.analizar_tarea") as mock:
        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida
        )

        assert respuesta.status_code == 422

        mock.assert_not_called()


def test_solicitud_sin_titulo(tarea_valida):
    del tarea_valida["titulo"]

    with patch("main.analizar_tarea") as mock:
        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida
        )

        assert respuesta.status_code == 422

        mock.assert_not_called()


def test_descripcion_demasiado_larga(tarea_valida):
    tarea_valida["descripcion"] = "a" * 5001

    with patch("main.analizar_tarea") as mock:
        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida
        )

        assert respuesta.status_code == 422

        mock.assert_not_called()


def test_error_servicio_gemini(tarea_valida):
    with patch("main.analizar_tarea") as mock:
        mock.side_effect = RuntimeError(
            "Error simulado de Gemini"
        )

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida
        )

        assert respuesta.status_code == 502

        assert respuesta.json() == {
            "detail": "No se pudo analizar la tarea"
        }

        mock.assert_called_once()


def test_endpoint_inexistente():
    respuesta = client.get("/endpoint-inexistente")

    assert respuesta.status_code == 404


def test_metodo_no_permitido():
    respuesta = client.get("/analizar-tarea")

    assert respuesta.status_code == 405


def test_cors_localhost():
    respuesta = client.options(
        "/analizar-tarea",
        headers={
            "Origin": "http://localhost:58081",
            "Access-Control-Request-Method": "POST",
            "Access-Control-Request-Headers": "content-type"
        }
    )

    assert respuesta.status_code == 200

    assert respuesta.headers[
               "access-control-allow-origin"
           ] == "http://localhost:58081"


def test_cors_origen_no_permitido():
    respuesta = client.options(
        "/analizar-tarea",
        headers={
            "Origin": "https://sitio-no-autorizado.example",
            "Access-Control-Request-Method": "POST"
        }
    )

    assert respuesta.status_code == 400

    assert (
            "access-control-allow-origin"
            not in respuesta.headers
    )
