import json
from unittest.mock import MagicMock, patch

import pytest
import httpx2
from google.genai import errors

from schemas.tarea_schema import AnalisisTarea, TareaRequest
from services.gemini_service import analizar_tarea
from services.ia_exceptions import (
    IAConfiguracionError,
    IACuotaAgotadaError,
    IAError,
    IANoDisponibleError,
    IARespuestaInvalidaError,
    IATimeoutError,
)


@pytest.fixture
def tarea():
    return TareaRequest(
        titulo="Desarrollo de API REST",
        descripcion="Implementar autenticacion JWT y pruebas",
        materia="Ingenieria de Software",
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
            "Pruebas unitarias",
        ],
        "requiere_investigacion": True,
        "requiere_practica": True,
        "justificacion": "Requiere conocimientos de backend.",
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

    with pytest.raises(IARespuestaInvalidaError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_json_invalido(tarea, cliente_mock):
    cliente_mock.models.generate_content.return_value.text = (
        "Esto no es un JSON valido"
    )

    with pytest.raises(IARespuestaInvalidaError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_complejidad_fuera_de_rango(
        tarea, datos_validos, cliente_mock
):
    datos_validos["complejidad"] = 8

    cliente_mock.models.generate_content.return_value.text = (
        json.dumps(datos_validos)
    )

    with pytest.raises(IARespuestaInvalidaError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_respuesta_incompleta(
        tarea, datos_validos, cliente_mock
):
    del datos_validos["esfuerzo"]

    cliente_mock.models.generate_content.return_value.text = (
        json.dumps(datos_validos)
    )

    with pytest.raises(IARespuestaInvalidaError):
        analizar_tarea(tarea)

    cliente_mock.close.assert_called_once()


def test_error_de_conexion(tarea, cliente_mock):
    cliente_mock.models.generate_content.side_effect = (
        ConnectionError("Error de conexion simulado")
    )

    with patch("services.gemini_service.time.sleep") as espera:
        with pytest.raises(IANoDisponibleError):
            analizar_tarea(tarea)

        assert (
                cliente_mock.models.generate_content.call_count
                == 2
        )

        espera.assert_called_once_with(1)

    cliente_mock.close.assert_called_once()


def test_sin_api_key(tarea, cliente_mock, monkeypatch):
    monkeypatch.delenv("GEMINI_API_KEY", raising=False)

    with pytest.raises(IAConfiguracionError):
        analizar_tarea(tarea)

    cliente_mock.models.generate_content.assert_not_called()


def test_sin_modelo(tarea, cliente_mock, monkeypatch):
    monkeypatch.delenv("GEMINI_MODEL", raising=False)

    with pytest.raises(IAConfiguracionError):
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


def test_recuperacion_despues_de_error_temporal(
        tarea, datos_validos, cliente_mock
):
    respuesta = MagicMock()
    respuesta.text = json.dumps(datos_validos)

    cliente_mock.models.generate_content.side_effect = [
        ConnectionError("Error temporal"),
        respuesta,
    ]

    with patch("services.gemini_service.time.sleep") as espera:
        resultado = analizar_tarea(tarea)

        assert isinstance(resultado, AnalisisTarea)

        assert (
                cliente_mock.models.generate_content.call_count
                == 2
        )

        espera.assert_called_once_with(1)

    cliente_mock.close.assert_called_once()


def test_timeout_persistente(tarea, cliente_mock):
    cliente_mock.models.generate_content.side_effect = (
        TimeoutError("Tiempo de espera agotado")
    )

    with patch("services.gemini_service.time.sleep"):
        with pytest.raises(IATimeoutError):
            analizar_tarea(tarea)

    assert (
            cliente_mock.models.generate_content.call_count
            == 2
    )

    cliente_mock.close.assert_called_once()


def test_no_reintentar_json_invalido(
        tarea, cliente_mock
):
    cliente_mock.models.generate_content.return_value.text = (
        "JSON invalido"
    )

    with patch("services.gemini_service.time.sleep") as espera:
        with pytest.raises(IARespuestaInvalidaError):
            analizar_tarea(tarea)

        espera.assert_not_called()

    cliente_mock.models.generate_content.assert_called_once()
    cliente_mock.close.assert_called_once()


def test_no_reintentar_respuesta_vacia(
        tarea, cliente_mock
):
    cliente_mock.models.generate_content.return_value.text = None

    with patch("services.gemini_service.time.sleep") as espera:
        with pytest.raises(IARespuestaInvalidaError):
            analizar_tarea(tarea)

        espera.assert_not_called()

    cliente_mock.models.generate_content.assert_called_once()
    cliente_mock.close.assert_called_once()


def test_no_reintentar_error_permanente(
        tarea, cliente_mock
):
    cliente_mock.models.generate_content.side_effect = (
        ValueError("Error permanente simulado")
    )

    with patch("services.gemini_service.time.sleep") as espera:
        with pytest.raises(IAError):
            analizar_tarea(tarea)

        espera.assert_not_called()

    cliente_mock.models.generate_content.assert_called_once()
    cliente_mock.close.assert_called_once()


@pytest.mark.parametrize(
    "codigo",
    [500, 502, 503, 504],
)
def test_reintentar_error_http_temporal(
        codigo, tarea, datos_validos, cliente_mock
):
    error = errors.ServerError(
        codigo,
        {
            "error": {
                "code": codigo,
                "message": "Error temporal simulado",
                "status": "UNAVAILABLE",
            }
        },
    )

    respuesta = MagicMock()
    respuesta.text = json.dumps(datos_validos)

    cliente_mock.models.generate_content.side_effect = [
        error,
        respuesta,
    ]

    with patch(
            "services.gemini_service.time.sleep"
    ) as espera:
        resultado = analizar_tarea(tarea)

        assert isinstance(resultado, AnalisisTarea)

        assert (
                cliente_mock.models.generate_content.call_count
                == 2
        )

        espera.assert_called_once_with(1)

    cliente_mock.close.assert_called_once()


@pytest.mark.parametrize(
    "codigo, excepcion_esperada",
    [
        (400, IAConfiguracionError),
        (401, IAConfiguracionError),
        (403, IAConfiguracionError),
        (404, IAConfiguracionError),
        (429, IACuotaAgotadaError),
    ],
)
def test_no_reintentar_error_http_cliente(
        codigo,
        excepcion_esperada,
        tarea,
        cliente_mock,
):

    error = errors.ClientError(
        codigo,
        {
            "error": {
                "code": codigo,
                "message": "Error de cliente simulado",
            }
        },
    )

    cliente_mock.models.generate_content.side_effect = error

    with patch(
            "services.gemini_service.time.sleep"
    ) as espera:

        with pytest.raises(excepcion_esperada):
            analizar_tarea(tarea)

        espera.assert_not_called()

    cliente_mock.models.generate_content.assert_called_once()
    cliente_mock.close.assert_called_once()


def test_error_http_503_persistente(
        tarea, cliente_mock
):
    error = errors.ServerError(
        503,
        {
            "error": {
                "code": 503,
                "message": "Servicio no disponible",
                "status": "UNAVAILABLE",
            }
        },
    )

    cliente_mock.models.generate_content.side_effect = error

    with patch(
            "services.gemini_service.time.sleep"
    ) as espera:
        with pytest.raises(IANoDisponibleError):
            analizar_tarea(tarea)

        espera.assert_called_once_with(1)

    assert (
            cliente_mock.models.generate_content.call_count
            == 2
    )

    cliente_mock.close.assert_called_once()


@pytest.mark.parametrize(
    "codigo, excepcion_esperada",
    [
        (500, IANoDisponibleError),
        (502, IANoDisponibleError),
        (503, IANoDisponibleError),
        (504, IATimeoutError),
    ],
)
def test_clasificar_error_http_persistente(
        codigo,
        excepcion_esperada,
        tarea,
        cliente_mock,
):
    error = errors.ServerError(
        codigo,
        {
            "error": {
                "code": codigo,
                "message": "Error persistente simulado",
            }
        },
    )

    cliente_mock.models.generate_content.side_effect = error

    with patch(
            "services.gemini_service.time.sleep"
    ) as espera:
        with pytest.raises(excepcion_esperada):
            analizar_tarea(tarea)

        espera.assert_called_once_with(1)

    assert (
            cliente_mock.models.generate_content.call_count == 2
    )

    cliente_mock.close.assert_called_once()
def test_httpx2_error_conexion_persistente(
        tarea, cliente_mock
):

    error_original = httpx2.ConnectError(
        "Error de conexion simulado"
    )

    cliente_mock.models.generate_content.side_effect = (
        error_original
    )

    with patch(
            "services.gemini_service.time.sleep"
    ) as espera:

        with pytest.raises(IANoDisponibleError) as error:
            analizar_tarea(tarea)

        espera.assert_called_once_with(1)

    assert (
            cliente_mock.models.generate_content.call_count == 2
    )

    assert error.value.__cause__ is error_original

    cliente_mock.close.assert_called_once()
def test_httpx2_timeout_persistente(tarea, cliente_mock):

    error_original = httpx2.ReadTimeout(
        "Timeout simulado de httpx2"
    )

    cliente_mock.models.generate_content.side_effect = (
        error_original
    )

    with patch(
            "services.gemini_service.time.sleep"
    ) as espera:

        with pytest.raises(IATimeoutError) as error:
            analizar_tarea(tarea)

        espera.assert_called_once_with(1)

    assert (
            cliente_mock.models.generate_content.call_count == 2
    )

    assert error.value.__cause__ is error_original

    cliente_mock.close.assert_called_once()
def test_httpx2_recuperacion_despues_de_timeout(
        tarea, datos_validos, cliente_mock
):

    respuesta = MagicMock()
    respuesta.text = json.dumps(datos_validos)

    cliente_mock.models.generate_content.side_effect = [
        httpx2.ReadTimeout("Timeout temporal"),
        respuesta,
    ]

    with patch(
            "services.gemini_service.time.sleep"
    ) as espera:

        resultado = analizar_tarea(tarea)

        espera.assert_called_once_with(1)

    assert isinstance(resultado, AnalisisTarea)

    assert resultado.complejidad == 4
    assert resultado.esfuerzo == 4
    assert resultado.tiempo_estimado_minutos == 240

    assert (
            cliente_mock.models.generate_content.call_count == 2
    )

    cliente_mock.close.assert_called_once()
def test_httpx2_recuperacion_despues_de_error_conexion(
        tarea, datos_validos, cliente_mock
):

    respuesta = MagicMock()
    respuesta.text = json.dumps(datos_validos)

    cliente_mock.models.generate_content.side_effect = [
        httpx2.ConnectError("Error temporal de conexion"),
        respuesta,
    ]

    with patch(
            "services.gemini_service.time.sleep"
    ) as espera:

        resultado = analizar_tarea(tarea)

        espera.assert_called_once_with(1)

    assert isinstance(resultado, AnalisisTarea)

    assert resultado.complejidad == 4
    assert resultado.esfuerzo == 4

    assert (
            cliente_mock.models.generate_content.call_count == 2
    )

    cliente_mock.close.assert_called_once()
def test_conservar_causa_original(tarea, cliente_mock):
    error_original = ConnectionError(
        "Error de conexion simulado"
    )

    cliente_mock.models.generate_content.side_effect = (
        error_original
    )

    with patch("services.gemini_service.time.sleep"):
        with pytest.raises(IANoDisponibleError) as error:
            analizar_tarea(tarea)

    assert error.value.__cause__ is error_original

    cliente_mock.close.assert_called_once()