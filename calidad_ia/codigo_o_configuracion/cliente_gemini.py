
import os
import time

from pathlib import Path
from dotenv import load_dotenv
from google import genai
from google.genai import types, errors


BASE_DIR = Path(__file__).resolve().parent.parent

load_dotenv(BASE_DIR / ".env")

MODELO_DEFAULT = "gemini-3.5-flash"
MAX_INTENTOS = 2

ultimo_modelo = None


def obtener_modelo():
    return os.getenv("GEMINI_MODEL", MODELO_DEFAULT)


def obtener_modelos():
    principal = obtener_modelo()

    alternativos = os.getenv(
        "GEMINI_FALLBACK_MODELS", ""
    ).split(",")

    modelos = [principal] + [
        modelo.strip()
        for modelo in alternativos
        if modelo.strip()
    ]

    return list(dict.fromkeys(modelos))


def obtener_modelo_utilizado():
    return ultimo_modelo


def generar_respuesta(prompt, instrucciones=None):

    global ultimo_modelo

    ultimo_modelo = None

    api_key = os.getenv("GEMINI_API_KEY")

    if not api_key:
        raise RuntimeError(
            "GEMINI_API_KEY no esta configurada."
        )

    cliente = genai.Client(api_key=api_key)

    configuracion = types.GenerateContentConfig(
        system_instruction=instrucciones,
        temperature=0.1,
        max_output_tokens=4096
    )

    ultimo_error = None

    try:

        for modelo in obtener_modelos():

            for intento in range(1, MAX_INTENTOS + 1):

                print(
                    f"Modelo: {modelo} | "
                    f"Intento: {intento}/{MAX_INTENTOS}"
                )

                try:

                    respuesta = cliente.models.generate_content(
                        model=modelo,
                        contents=prompt,
                        config=configuracion
                    )

                    if not respuesta.text:
                        raise RuntimeError(
                            "El modelo no devolvio texto."
                        )

                    ultimo_modelo = modelo

                    print(f"Generacion exitosa: {modelo}")

                    return respuesta.text.strip()

                except errors.APIError as error:

                    ultimo_error = error
                    codigo = getattr(error, "code", None)

                    print(
                        f"Error en {modelo}: HTTP {codigo}"
                    )

                    # Modelo no disponible o cuota agotada:
                    # probar el siguiente modelo.
                    if codigo in (404, 429):
                        break

                    # Errores temporales del servidor.
                    if codigo in (500, 502, 503, 504):

                        if intento < MAX_INTENTOS:
                            time.sleep(2 ** intento)

                        continue

                    # Otros errores no deben ocultarse.
                    raise

        raise RuntimeError(
            "Ninguno de los modelos configurados "
            "pudo generar una respuesta."
        ) from ultimo_error

    finally:
        cliente.close()


if __name__ == "__main__":

    try:

        respuesta = generar_respuesta(
            "Responde solamente: Conexion exitosa"
        )

        print("\nRESPUESTA:")
        print(respuesta)

        print(
            f"\nModelo utilizado: "
            f"{obtener_modelo_utilizado()}"
        )

    except Exception as error:

        print(f"Error final: {error}")
        raise SystemExit(1)
