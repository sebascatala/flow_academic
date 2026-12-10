
import json
import pytest

from unittest.mock import MagicMock, patch
from pydantic import ValidationError

from schemas.tarea_schema import TareaRequest, AnalisisTarea
from services.gemini_service import analizar_tarea


@pytest.fixture
def tarea():
    return TareaRequest(
        titulo="Desarrollo de API REST",
        descripcion="Implementar autenticacion JWT y pruebas",
        materia="Ingenieria de Software"
    )


@pytest.fixture
def datos_validos():
    return {
        "complejidad": 4,
        "esfuerzo": 4,
        "tiempo_estimado_minutos": 240,
        "temas": [
            "API REST",
            "Autenticacion JWT",
            "Pruebas unitarias"
        ],
        "requiere_investigacion": True,
        "requiere_practica": True,
        "justificacion": "Requiere conocimientos de backend."
    }


@pytest.fixture
def cliente_mock(monkeypatch):
    monkeypatch.setenv("GEMINI_API_KEY", "clave-de-prueba")
    monkeypatch.setenv("GEMINI_MODEL", "modelo-de-prueba")

    with patch("services.gemini_service.genai.Client") as mock:
        cliente = MagicMock()
        mock.return_value = cliente

        yield cliente


def test_analisis_correcto(tarea, datos_validos, cliente_mock):
    cliente_mock.models.generate_content.return_value.text = (
        json.dumps(datos_validos)
    )

    resultado = analizar_tarea(tarea)

    assert isinstance(resultado, AnalisisTarea)
    assert resultado.complejidad == 4
    assert resultado.esfuerzo == 4
    assert resultado.tiempo_estimado_minutos == 240
    assert resultado.requiere_practica is True

    cliente_mock.models.generate_content.assert_called_once()
    cliente_mock.close.assert_called_once()


def test_respuesta_vacia(tarea, cliente_mock):
    cliente_mock.models.generate_content.return_value.text = None

    with pytest.raises(RuntimeError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_json_invalido(tarea, cliente_mock):
    cliente_mock.models.generate_content.return_value.text = (
        "Esto no es un JSON valido"
    )

    with pytest.raises(ValidationError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_complejidad_fuera_de_rango(
        tarea, datos_validos, cliente_mock
):
    datos_validos["complejidad"] = 8

    cliente_mock.models.generate_content.return_value.text = (
        json.dumps(datos_validos)
    )

    with pytest.raises(ValidationError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_respuesta_incompleta(
        tarea, datos_validos, cliente_mock
):
    del datos_validos["esfuerzo"]

    cliente_mock.models.generate_content.return_value.text = (
        json.dumps(datos_validos)
    )

    with pytest.raises(ValidationError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_error_de_conexion(tarea, cliente_mock):
    cliente_mock.models.generate_content.side_effect = (
        ConnectionError("Error de conexion simulado")
    )

    with pytest.raises(ConnectionError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_sin_api_key(tarea, cliente_mock, monkeypatch):
    monkeypatch.delenv("GEMINI_API_KEY", raising=False)

    with pytest.raises(RuntimeError):
        analizar_tarea(tarea)

    cliente_mock.models.generate_content.assert_not_called()


def test_sin_modelo(tarea, cliente_mock, monkeypatch):
    monkeypatch.delenv("GEMINI_MODEL", raising=False)

    with pytest.raises(RuntimeError):
        analizar_tarea(tarea)

    cliente_mock.models.generate_content.assert_not_called()


def test_datos_enviados_a_gemini(
        tarea, datos_validos, cliente_mock
):
    cliente_mock.models.generate_content.return_value.text = (
        json.dumps(datos_validos)
    )

    analizar_tarea(tarea)

    argumentos = (
        cliente_mock.models.generate_content.call_args.kwargs
    )

    contenido = json.loads(argumentos["contents"])

    assert contenido["titulo"] == tarea.titulo
    assert contenido["descripcion"] == tarea.descripcion
    assert contenido["materia"] == tarea.materia
    assert argumentos["model"] == "modelo-de-prueba"
