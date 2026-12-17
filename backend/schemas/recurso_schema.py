from typing import Literal
from pydantic import BaseModel


class Recurso(BaseModel):
    tipo: Literal["video", "articulo"]
    titulo: str
    url: str
    fuente: str = ""
    miniatura: str | None = None


class RecursosResponse(BaseModel):
    consulta: str
    recursos: list[Recurso]