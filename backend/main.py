import logging

from fastapi.middleware.cors import CORSMiddleware
from fastapi import FastAPI, HTTPException, Depends

from schemas.tarea_schema import TareaRequest, AnalisisTarea
from services.gemini_service import analizar_tarea
from security.firebase_auth import verificar_token
from security.rate_limiter import rate_limiter
from schemas.recurso_schema import RecursosResponse
from security.rate_limiter import RateLimiter
from services.recursos_service import recomendar, RecursosNoDisponiblesError
from security.concurrency_limiter import (
    concurrency_limiter,
    ConcurrencyLimitError,
)

from services.ia_exceptions import (
    IAError,
    IATimeoutError,
    IANoDisponibleError,
    IACuotaAgotadaError,
    IARespuestaInvalidaError,
    IAConfiguracionError,
)


app = FastAPI(
    title="FlowAcademic API",
    description="Servicios de inteligencia artificial",
    version="1.0.0",
)

logger = logging.getLogger(__name__)


app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
    expose_headers=["Retry-After"],
)


CODIGOS_HTTP_IA = {
    IATimeoutError: 504,
    IANoDisponibleError: 503,
    IACuotaAgotadaError: 503,
    IARespuestaInvalidaError: 502,
    IAConfiguracionError: 500,
}


@app.get("/")
def inicio():
    return {
        "mensaje": "FlowAcademic API funcionando"
    }


@app.post(
    "/analizar-tarea",
    response_model=AnalisisTarea,
)
def analizar(
        tarea: TareaRequest,
        usuario_id: str = Depends(verificar_token),
):

    rate_limiter.verificar(usuario_id)

    try:

        with concurrency_limiter.adquirir():

            return analizar_tarea(tarea)

    except ConcurrencyLimitError as error:

        logger.warning(
            "Limite de concurrencia alcanzado"
        )

        raise HTTPException(
            status_code=503,
            detail={
                "codigo": "IA_SERVIDOR_OCUPADO",
                "mensaje": (
                    "El servicio de IA está ocupado. "
                    "Intenta nuevamente en unos segundos."
                ),
            },
            headers={
                "Retry-After": "5",
            },
        ) from error

    except IAError as error:

        codigo_http = CODIGOS_HTTP_IA.get(
            type(error),
            502,
        )

        logger.warning(
            "Error del servicio de IA. Codigo: %s",
            error.codigo,
        )

        raise HTTPException(
            status_code=codigo_http,
            detail={
                "codigo": error.codigo,
                "mensaje": error.mensaje,
            },
        ) from error

    except Exception as error:

        logger.error(
            "Error inesperado durante el analisis. Tipo: %s",
            type(error).__name__,
        )

        raise HTTPException(
            status_code=502,
            detail="No se pudo analizar la tarea",
        ) from error

limite_recursos = RateLimiter(max_solicitudes=5, ventana_segundos=60)


@app.post("/recomendar-recursos", response_model=RecursosResponse)
def recomendar_recursos(
        tarea: TareaRequest,
        usuario_id: str = Depends(verificar_token),
):
    limite_recursos.verificar(usuario_id)
    try:
        with concurrency_limiter.adquirir():
            return recomendar(tarea)
    except ConcurrencyLimitError as error:
        raise HTTPException(
            503, "Servidor ocupado. Intenta en unos segundos.",
            headers={"Retry-After": "5"},
        ) from error
    except RecursosNoDisponiblesError as error:
        raise HTTPException(503, "No se pudieron obtener recursos.") from error