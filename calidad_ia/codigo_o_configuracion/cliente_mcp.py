"""
Cliente MCP para FlowAcademic.

- ClienteMCP: lanza servidor_mcp.py por stdio, invoca herramientas y
  registra CADA invocacion en evidencias/invocaciones_mcp.jsonl.
- Ejecutado directamente, corre la demostracion de la actividad C:
  una invocacion exitosa y varias condiciones de error reproducibles.

Uso (desde calidad_ia/codigo_o_configuracion):
    python cliente_mcp.py
"""

import asyncio
import json
import os
import sys

from datetime import datetime, timezone
from pathlib import Path

from mcp import StdioServerParameters
from mcp.client import Client


CARPETA_CODIGO = Path(__file__).resolve().parent
EVIDENCIAS_DIR = CARPETA_CODIGO.parent / "evidencias"
ARCHIVO_INVOCACIONES = EVIDENCIAS_DIR / "invocaciones_mcp.jsonl"
SERVIDOR = CARPETA_CODIGO / "servidor_mcp.py"


def _registrar(registro):
    EVIDENCIAS_DIR.mkdir(parents=True, exist_ok=True)

    with ARCHIVO_INVOCACIONES.open("a", encoding="utf-8") as salida:
        salida.write(json.dumps(registro, ensure_ascii=False) + "\n")


def _extraer(resultado):
    """Obtiene un dict del resultado, sea estructurado o texto."""

    if resultado.structured_content:
        return resultado.structured_content

    texto = "".join(
        bloque.text
        for bloque in resultado.content
        if getattr(bloque, "type", None) == "text"
    )

    try:
        return json.loads(texto)
    except json.JSONDecodeError:
        return {"texto": texto}


class ClienteMCP:
    """Cliente MCP real (protocolo stdio) con registro de invocaciones."""

    def __init__(self, entorno_extra=None, etiqueta="normal"):
        # Se hereda el entorno actual y se agregan las variables extra.
        # Nunca se imprime ni se registra el entorno (puede traer claves).
        entorno = dict(os.environ)
        entorno.update(entorno_extra or {})

        self._parametros = StdioServerParameters(
            command=sys.executable,
            args=[str(SERVIDOR)],
            env=entorno,
        )
        self._etiqueta = etiqueta
        self._cliente = None

    async def __aenter__(self):
        self._cliente = Client(self._parametros)
        await self._cliente.__aenter__()
        return self

    async def __aexit__(self, *exc):
        return await self._cliente.__aexit__(*exc)

    async def listar_herramientas(self):
        respuesta = await self._cliente.list_tools()
        return [
            {"nombre": t.name, "descripcion": (t.description or "").split("\n")[0]}
            for t in respuesta.tools
        ]

    async def llamar(self, herramienta, argumentos=None):
        argumentos = argumentos or {}
        inicio = datetime.now(timezone.utc)

        registro = {
            "fecha": inicio.isoformat(),
            "escenario": self._etiqueta,
            "herramienta": herramienta,
            "argumentos": argumentos,
            "error_protocolo": None,
            "resultado": None,
        }

        try:
            resultado = await self._cliente.call_tool(herramienta, argumentos)
        except Exception as error:
            # Servidor caido, herramienta inexistente, timeout, etc.
            registro["error_protocolo"] = f"{type(error).__name__}: {error}"
            registro["resultado"] = {"estado": "error_conexion"}
            _registrar(registro)
            return registro["resultado"]

        datos = _extraer(resultado)

        if resultado.is_error:
            # El SDK convierte excepciones/validaciones en is_error=True.
            registro["error_protocolo"] = "is_error=True"
            datos = {"estado": "error_herramienta", "detalle": datos}

        registro["resultado"] = datos
        registro["duracion_ms"] = round(
            (datetime.now(timezone.utc) - inicio).total_seconds() * 1000
        )
        _registrar(registro)

        return datos


async def demostracion():
    resumen = []

    async with ClienteMCP(etiqueta="demo_ok") as cliente:

        print("HERRAMIENTAS DISPONIBLES")
        for herramienta in await cliente.listar_herramientas():
            print(f"- {herramienta['nombre']}: {herramienta['descripcion']}")

        casos = [
            ("Exito", "consultar_resultado_prueba", {"id_prueba": "CA-06"}),
            ("Sin resultado", "consultar_resultado_prueba", {"id_prueba": "CA-99"}),
            ("Argumento invalido", "consultar_resultado_prueba", {"id_prueba": "../x"}),
            ("Tipo de argumento incorrecto", "consultar_resultado_prueba", {"id_prueba": 123}),
            ("Herramienta inexistente", "borrar_resultados", {}),
        ]

        for nombre, herramienta, argumentos in casos:
            datos = await cliente.llamar(herramienta, argumentos)
            resumen.append((nombre, datos.get("estado")))

    # Fallo de disponibilidad: el servidor apunta a un archivo inexistente.
    async with ClienteMCP(
            entorno_extra={"FLOWACADEMIC_FLUTTER_JSONL": str(EVIDENCIAS_DIR / "no_existe.jsonl")},
            etiqueta="demo_archivo_inexistente",
    ) as cliente:
        datos = await cliente.llamar("consultar_resultado_prueba", {"id_prueba": "CA-06"})
        resumen.append(("Archivo de resultados inexistente", datos.get("estado")))

    print("\nRESUMEN")
    for nombre, estado in resumen:
        print(f"- {nombre}: {estado}")

    print(f"\nRegistro: {ARCHIVO_INVOCACIONES}")


if __name__ == "__main__":
    asyncio.run(demostracion())