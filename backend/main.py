import logging
import traceback
from fastapi.middleware.cors import CORSMiddleware
from fastapi import FastAPI, HTTPException

from schemas.tarea_schema import TareaRequest, AnalisisTarea
from services.gemini_service import analizar_tarea


app = FastAPI(
    title="FlowAcademic API",
    description="Servicios de inteligencia artificial",
    version="1 .0.0",
)

logger = logging.getLogger(__name__)

app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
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
def analizar(tarea: TareaRequest):

    try:
        return analizar_tarea(tarea)

    except Exception:
        logger.error("Fallo el analisis de la tarea")
        traceback.print_exc()

        raise HTTPException(
            status_code=502,
            detail="No se pudo analizar la tarea"
        )