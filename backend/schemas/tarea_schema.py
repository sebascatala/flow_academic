from pydantic import BaseModel, Field, ConfigDict


class TareaRequest(BaseModel):

    model_config = ConfigDict(
        str_strip_whitespace=True
    )

    titulo: str = Field(min_length=1, max_length=200)
    descripcion: str = Field(default="", max_length=5000)
    materia: str = Field(default="", max_length=200)


class AnalisisTarea(BaseModel):

    model_config = ConfigDict(
        strict=True,
        str_strip_whitespace=True
    )

    complejidad: int = Field(ge=1, le=5)

    esfuerzo: int = Field(ge=1, le=5)

    tiempo_estimado_minutos: int = Field(ge=1)

    temas: list[str]

    requiere_investigacion: bool

    requiere_practica: bool

    justificacion: str = Field(
        min_length=1,
        max_length=2000
    )