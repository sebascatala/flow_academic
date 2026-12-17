import pytest

from pydantic import ValidationError
from schemas.tarea_schema import TareaRequest, AnalisisTarea


def datos_analisis_validos():
    return {
        "complejidad": 4,
        "esfuerzo": 4,
        "tiempo_estimado_minutos": 240,
        "temas": [
            "API REST",
            "Autenticación JWT"
        ],
        "requiere_investigacion": True,
        "requiere_practica": True,
        "justificacion": "Requiere conocimientos de programación."
    }


def test_tarea_valida():
    tarea = TareaRequest(
        titulo="Desarrollo de una API REST",
        descripcion="Implementar autenticación JWT",
        materia="Ingeniería de Software"
    )

    assert tarea.titulo == "Desarrollo de una API REST"


def test_titulo_vacio():
    with pytest.raises(ValidationError):
        TareaRequest(titulo="")


def test_titulo_solo_espacios():
    with pytest.raises(ValidationError):
        TareaRequest(titulo="   ")


def test_titulo_demasiado_largo():
    with pytest.raises(ValidationError):
        TareaRequest(titulo="a" * 201)


def test_descripcion_demasiado_larga():
    with pytest.raises(ValidationError):
        TareaRequest(
            titulo="Proyecto",
            descripcion="a" * 5001
        )


def test_analisis_valido():
    analisis = AnalisisTarea(
        **datos_analisis_validos()
    )

    assert analisis.complejidad == 4
    assert analisis.esfuerzo == 4
    assert analisis.tiempo_estimado_minutos == 240


@pytest.mark.parametrize("valor", [0, 6, -1])
def test_complejidad_invalida(valor):
    datos = datos_analisis_validos()
    datos["complejidad"] = valor

    with pytest.raises(ValidationError):
        AnalisisTarea(**datos)


@pytest.mark.parametrize("valor", [0, 6, -1])
def test_esfuerzo_invalido(valor):
    datos = datos_analisis_validos()
    datos["esfuerzo"] = valor

    with pytest.raises(ValidationError):
        AnalisisTarea(**datos)


@pytest.mark.parametrize("valor", [0, -60])
def test_tiempo_invalido(valor):
    datos = datos_analisis_validos()
    datos["tiempo_estimado_minutos"] = valor

    with pytest.raises(ValidationError):
        AnalisisTarea(**datos)


def test_justificacion_vacia():
    datos = datos_analisis_validos()
    datos["justificacion"] = ""

    with pytest.raises(ValidationError):
        AnalisisTarea(**datos)


def test_tipo_de_dato_incorrecto():
    datos = datos_analisis_validos()
    datos["complejidad"] = "4"

    with pytest.raises(ValidationError):
        AnalisisTarea(**datos)


def test_booleano_incorrecto():
    datos = datos_analisis_validos()
    datos["requiere_practica"] = "true"

    with pytest.raises(ValidationError):
        AnalisisTarea(**datos)