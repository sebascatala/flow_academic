import os

from pathlib import Path
from dotenv import load_dotenv
from google import genai
from google.genai import types

BASE_DIR = Path(__file__).resolve().parent

load_dotenv(BASE_DIR / ".env")


def generar_respuesta(prompt, instrucciones=None):

    api_key = os.getenv("GEMINI_API_KEY")

    if not api_key:
        raise RuntimeError(
            "GEMINI_API_KEY no esta configurada."
        )

    modelo = os.getenv(
        "GEMINI_MODEL",
        "gemini-3.5-flash"
    )

    cliente = genai.Client(api_key=api_key)

    try:
        respuesta = cliente.models.generate_content(
            model=modelo,
            contents=prompt,
            config=types.GenerateContentConfig(
                system_instruction=instrucciones,
                temperature=0.1,
                max_output_tokens=4096
            )
        )

        if not respuesta.text:
            raise RuntimeError(
                "Gemini no devolvio texto."
            )

        return respuesta.text.strip()

    finally:
        cliente.close()