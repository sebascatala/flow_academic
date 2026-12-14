
import pytest

from unittest.mock import patch
from fastapi.testclient import TestClient

from main import app
from schemas.tarea_schema import AnalisisTarea
from security.firebase_auth import verificar_token

from services.ia_exceptions import (
    IAError,
    IATimeoutError,
    IANoDisponibleError,
    IACuotaAgotadaError,
    IARespuestaInvalidaError,
    IAConfiguracionError,
)

client = TestClient(app)

@pytest.fixture(autouse=True)
def aislar_rate_limiter():
    with patch("main.rate_limiter.verificar"):
        yield

@pytest.fixture
def cliente_autenticado():
    app.dependency_overrides[verificar_token] = (
        lambda: "usuario-prueba-123"
    )

    try:
        yield client
    finally:
        app.dependency_overrides.pop(verificar_token, None)


@pytest.fixture
def tarea_valida():
    return {
        "titulo": "Desarrollo de una API REST",
        "descripcion": "Implementar autenticacion JWT",
        "materia": "Ingenieria de Software",
    }


@pytest.fixture
def analisis_valido():
    return AnalisisTarea(
        complejidad=4,
        esfuerzo=4,
        tiempo_estimado_minutos=240,
        temas=[
            "API REST",
            "Autenticacion JWT",
        ],
        requiere_investigacion=True,
        requiere_practica=True,
        justificacion="Requiere conocimientos de backend.",
    )


def test_endpoint_inicio():
    respuesta = client.get("/")

    assert respuesta.status_code == 200
    assert respuesta.json() == {
        "mensaje": "FlowAcademic API funcionando"
    }


def test_analizar_tarea_correctamente(
        cliente_autenticado,
        tarea_valida,
        analisis_valido,
):
    with patch("main.analizar_tarea") as mock:
        mock.return_value = analisis_valido

        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 200
        assert respuesta.json() == analisis_valido.model_dump()

        mock.assert_called_once()


@pytest.mark.parametrize("titulo", ["", "   ", "a" * 201])
def test_titulo_invalido(
        titulo,
        tarea_valida,
        cliente_autenticado,
):
    tarea_valida["titulo"] = titulo

    with patch("main.analizar_tarea") as mock:
        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 422
        mock.assert_not_called()


def test_solicitud_sin_titulo(
        tarea_valida,
        cliente_autenticado,
):
    del tarea_valida["titulo"]

    with patch("main.analizar_tarea") as mock:
        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 422
        mock.assert_not_called()


def test_descripcion_demasiado_larga(
        tarea_valida,
        cliente_autenticado,
):
    tarea_valida["descripcion"] = "a" * 5001

    with patch("main.analizar_tarea") as mock:
        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 422
        mock.assert_not_called()


def test_error_servicio_gemini(
        tarea_valida,
        cliente_autenticado,
):
    with patch("main.analizar_tarea") as mock:
        mock.side_effect = RuntimeError(
            "Error simulado de Gemini"
        )

        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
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
            "Access-Control-Request-Headers":
                "content-type, authorization",
        },
    )

    assert respuesta.status_code == 200

    assert respuesta.headers[
               "access-control-allow-origin"
           ] == "http://localhost:58081"

    assert "authorization" in respuesta.headers[
        "access-control-allow-headers"
    ].lower()


def test_cors_origen_no_permitido():
    respuesta = client.options(
        "/analizar-tarea",
        headers={
            "Origin": "https://sitio-no-autorizado.example",
            "Access-Control-Request-Method": "POST",
        },
    )

    assert respuesta.status_code == 400

    assert (
            "access-control-allow-origin"
            not in respuesta.headers
    )


# PRUEBAS DE SEGURIDAD DEL ENDPOINT


def test_solicitud_sin_token(tarea_valida):
    with patch("main.analizar_tarea") as mock:
        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 401

        assert respuesta.json() == {
            "detail": "Token de autenticacion requerido"
        }

        assert respuesta.headers["www-authenticate"] == "Bearer"

        mock.assert_not_called()


def test_esquema_autenticacion_incorrecto(tarea_valida):
    with patch("main.analizar_tarea") as mock:
        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
            headers={
                "Authorization": "Basic credencial-prueba"
            },
        )

        assert respuesta.status_code == 401
        mock.assert_not_called()


def test_solicitud_con_token_invalido(tarea_valida):
    from firebase_admin import auth

    with patch(
            "security.firebase_auth.inicializar_firebase"
    ), patch(
        "security.firebase_auth.auth.verify_id_token"
    ) as verificar, patch(
        "main.analizar_tarea"
    ) as analizar:

        verificar.side_effect = auth.InvalidIdTokenError(
            "Token invalido"
        )

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
            headers={
                "Authorization": "Bearer token-invalido"
            },
        )

        assert respuesta.status_code == 401

        assert respuesta.json() == {
            "detail": "Token invalido o expirado"
        }

        analizar.assert_not_called()


def test_solicitud_con_token_valido(
        tarea_valida,
        analisis_valido,
):
    with patch(
            "security.firebase_auth.inicializar_firebase"
    ), patch(
        "security.firebase_auth.auth.verify_id_token"
    ) as verificar, patch(
        "main.analizar_tarea"
    ) as analizar:

        verificar.return_value = {
            "uid": "usuario-prueba-123"
        }

        analizar.return_value = analisis_valido

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
            headers={
                "Authorization": "Bearer token-prueba"
            },
        )

        assert respuesta.status_code == 200
        assert respuesta.json() == analisis_valido.model_dump()

        verificar.assert_called_once()
        analizar.assert_called_once()


def test_servicio_autenticacion_no_disponible(tarea_valida):
    with patch(
            "security.firebase_auth.inicializar_firebase"
    ) as inicializar, patch(
        "main.analizar_tarea"
    ) as analizar:

        inicializar.side_effect = RuntimeError(
            "Firebase no disponible"
        )

        respuesta = client.post(
            "/analizar-tarea",
            json=tarea_valida,
            headers={
                "Authorization": "Bearer token-prueba"
            },
        )

        assert respuesta.status_code == 503

        assert respuesta.json() == {
            "detail": "Servicio de autenticacion no disponible"
        }

        analizar.assert_not_called()
# PRUEBAS DE INTEGRACION DE EXCEPCIONES DE IA


@pytest.mark.parametrize(
    "tipo_error, codigo_http, codigo_ia, mensaje",
    [
        (
                IATimeoutError,
                504,
                "IA_TIMEOUT",
                "El servicio de IA tardó demasiado en responder.",
        ),
        (
                IANoDisponibleError,
                503,
                "IA_NO_DISPONIBLE",
                "El servicio de IA no está disponible temporalmente.",
        ),
        (
                IACuotaAgotadaError,
                503,
                "IA_CUOTA_AGOTADA",
                "El servicio de IA alcanzó su límite de uso.",
        ),
        (
                IARespuestaInvalidaError,
                502,
                "IA_RESPUESTA_INVALIDA",
                "El servicio de IA devolvió una respuesta inválida.",
        ),
        (
                IAConfiguracionError,
                500,
                "IA_CONFIGURACION",
                "El servicio de IA no está configurado correctamente.",
        ),
        (
                IAError,
                502,
                "IA_ERROR",
                "Ocurrió un error en el servicio de inteligencia artificial.",
        ),
    ],
)
def test_excepciones_servicio_ia(
        tipo_error,
        codigo_http,
        codigo_ia,
        mensaje,
        tarea_valida,
        cliente_autenticado,
):

    with patch("main.analizar_tarea") as mock:

        mock.side_effect = tipo_error()

        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == codigo_http

        assert respuesta.json() == {
            "detail": {
                "codigo": codigo_ia,
                "mensaje": mensaje,
            }
        }

        mock.assert_called_once()


def test_error_ia_no_expone_informacion_interna(
        tarea_valida,
        cliente_autenticado,
):

    informacion_privada = (
        "Error interno con credenciales simuladas"
    )

    with patch("main.analizar_tarea") as mock:

        mock.side_effect = IAConfiguracionError(
            informacion_privada
        )

        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 500

        assert respuesta.json() == {
            "detail": {
                "codigo": "IA_CONFIGURACION",
                "mensaje": (
                    "El servicio de IA no está "
                    "configurado correctamente."
                ),
            }
        }

        assert informacion_privada not in respuesta.text

        mock.assert_called_once()


def test_error_inesperado_no_expone_informacion_interna(
        tarea_valida,
        cliente_autenticado,
):

    informacion_privada = (
        "Ruta interna y credenciales simuladas"
    )

    with patch("main.analizar_tarea") as mock:

        mock.side_effect = RuntimeError(
            informacion_privada
        )

        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 502

        assert respuesta.json() == {
            "detail": "No se pudo analizar la tarea"
        }

        assert informacion_privada not in respuesta.text

        mock.assert_called_once()