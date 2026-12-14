import pytest

from concurrent.futures import ThreadPoolExecutor
from threading import Event, Lock
from unittest.mock import patch

from fastapi.testclient import TestClient

from main import app
from schemas.tarea_schema import AnalisisTarea
from security.firebase_auth import verificar_token
from security.concurrency_limiter import ConcurrencyLimiter


@pytest.fixture
def cliente_autenticado():

    app.dependency_overrides[verificar_token] = (
        lambda: "usuario-concurrencia-prueba"
    )

    try:
        with TestClient(app) as cliente:
            yield cliente

    finally:
        app.dependency_overrides.pop(
            verificar_token,
            None,
        )


@pytest.fixture(autouse=True)
def aislar_limitadores():

    limitador = ConcurrencyLimiter(
        max_simultaneas=3,
    )

    with patch(
            "main.concurrency_limiter",
            limitador,
    ), patch(
        "main.rate_limiter.verificar"
    ):

        yield limitador


@pytest.fixture
def tarea_valida():

    return {
        "titulo": "Desarrollo de API REST",
        "descripcion": "Implementar autenticacion JWT",
        "materia": "Ingenieria de Software",
    }


@pytest.fixture
def analisis_valido():

    return AnalisisTarea(
        complejidad=4,
        esfuerzo=4,
        tiempo_estimado_minutos=240,
        temas=["API REST", "JWT"],
        requiere_investigacion=True,
        requiere_practica=True,
        justificacion="Requiere conocimientos de backend.",
    )


def test_solicitud_con_capacidad_disponible(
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

        assert (
                respuesta.json()
                == analisis_valido.model_dump()
        )

        mock.assert_called_once()


def test_limite_concurrencia_endpoint(
        cliente_autenticado,
        tarea_valida,
        analisis_valido,
):

    liberar = Event()
    tres_iniciadas = Event()
    lock = Lock()

    iniciadas = 0

    def analizar_bloqueado(tarea):

        nonlocal iniciadas

        with lock:

            iniciadas += 1

            if iniciadas == 3:
                tres_iniciadas.set()

        if not liberar.wait(timeout=10):
            raise TimeoutError(
                "Tiempo de prueba agotado"
            )

        return analisis_valido

    with patch(
            "main.analizar_tarea",
            side_effect=analizar_bloqueado,
    ) as mock:

        with ThreadPoolExecutor(
                max_workers=3
        ) as executor:

            futuros = [
                executor.submit(
                    cliente_autenticado.post,
                    "/analizar-tarea",
                    json=tarea_valida,
                )
                for _ in range(3)
            ]

            try:

                assert tres_iniciadas.wait(
                    timeout=5
                )

                respuesta = cliente_autenticado.post(
                    "/analizar-tarea",
                    json=tarea_valida,
                )

                assert respuesta.status_code == 503

                assert respuesta.json()["detail"][
                           "codigo"
                       ] == "IA_SERVIDOR_OCUPADO"

                assert (
                        respuesta.headers["Retry-After"]
                        == "5"
                )

                assert mock.call_count == 3

            finally:

                liberar.set()

            for futuro in futuros:

                respuesta = futuro.result(
                    timeout=5
                )

                assert respuesta.status_code == 200

        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 200
        assert mock.call_count == 4


def test_liberacion_despues_de_exito(
        cliente_autenticado,
        tarea_valida,
        analisis_valido,
):

    with patch("main.analizar_tarea") as mock:

        mock.return_value = analisis_valido

        for _ in range(5):

            respuesta = cliente_autenticado.post(
                "/analizar-tarea",
                json=tarea_valida,
            )

            assert respuesta.status_code == 200

        assert mock.call_count == 5


def test_liberacion_despues_de_error(
        cliente_autenticado,
        tarea_valida,
        analisis_valido,
):

    with patch("main.analizar_tarea") as mock:

        mock.side_effect = [
            RuntimeError("Error simulado"),
            RuntimeError("Error simulado"),
            RuntimeError("Error simulado"),
            analisis_valido,
        ]

        for _ in range(3):

            respuesta = cliente_autenticado.post(
                "/analizar-tarea",
                json=tarea_valida,
            )

            assert respuesta.status_code == 502

        respuesta = cliente_autenticado.post(
            "/analizar-tarea",
            json=tarea_valida,
        )

        assert respuesta.status_code == 200

        assert mock.call_count == 4


def test_solicitud_sin_autenticacion(
        tarea_valida,
):

    with TestClient(app) as cliente:

        with patch("main.analizar_tarea") as mock:

            respuesta = cliente.post(
                "/analizar-tarea",
                json=tarea_valida,
            )

            assert respuesta.status_code == 401

            mock.assert_not_called()