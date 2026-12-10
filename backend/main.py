import logging
import traceback

from fastapi.middleware.cors import CORSMiddleware
from fastapi import FastAPI, HTTPException, Depends

from schemas.tarea_schema import TareaRequest, AnalisisTarea
from services.gemini_service import analizar_tarea
from security.firebase_auth import verificar_token
from security.rate_limiter import rate_limiter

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


@app.get("/")
def inicio():
    return {
        "mensaje": "FlowAcademic API funcionando"
    }



@app.post(
    "/analizar-tarea",
    response_model=AnalisisTarea
)
def analizar(
        tarea: TareaRequest,
        usuario_id: str = Depends(verificar_token),
):

    # Verificar el limite de solicitudes del usuario
    rate_limiter.verificar(usuario_id)

    try:
        return analizar_tarea(tarea)

    except Exception:
        logger.error("Fallo el analisis de la tarea")
        traceback.print_exc()

        raise HTTPException(
            status_code=502,
            detail="No se pudo analizar la tarea"
        )
