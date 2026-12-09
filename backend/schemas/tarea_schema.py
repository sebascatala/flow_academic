from pydantic import BaseModel, Field


class TareaRequest(BaseModel):
    titulo: str = Field(min_length=1, max_length=200)
    descripcion: str = Field(default="", max_length=5000)
    materia: str = Field(default="", max_length=200)


class AnalisisTarea(BaseModel):
    complejidad: int = Field(ge=1, le=5)
    esfuerzo: int = Field(ge=1, le=5)
    tiempo_estimado_minutos: int = Field(ge=1)
    temas: list[str]
    requiere_investigacion: bool
    requiere_practica: bool
    justificacion: str