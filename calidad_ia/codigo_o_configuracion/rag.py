
import re
import json
import unicodedata

from pathlib import Path
from datetime import datetime, timezone


# ============================================================
# CONFIGURACION
# ============================================================

BASE_DIR = Path(__file__).resolve().parent.parent

FUENTES_DIR = BASE_DIR / "fuentes_rag"
EVIDENCIAS_DIR = BASE_DIR / "evidencias"

UMBRAL_RELEVANCIA = 0.25
MIN_COINCIDENCIAS = 2

PALABRAS_VACIAS = {
    "a", "al", "de", "del", "el", "la", "las", "los",
    "un", "una", "unos", "unas", "en", "y", "o",
    "que", "se", "es", "para", "por", "con", "su",
    "sus", "como", "cual", "cuales", "cada", "sobre",
    "deben", "debe", "tiene", "son", "utiliza", "utilizar",
    "cuando", "dadas", "dado", "entre", "desde", "hasta",
    "mediante", "tambien", "cualquiera", "actualmente",
    "flowacademic"
}

# Terminos generales que no deben utilizarse como unica
# evidencia de que una consulta esta respaldada.
TERMINOS_GENERALES = {
    "algoritmo", "calcular", "calcula", "calculo",
    "sistema", "proyecto", "funcionamiento",
    "funciona", "utilizar", "informacion",
    "documentacion", "realiza"
}

# Expansiones lexicas para relacionar conceptos.
# No sustituyen una interpretacion semantica del modelo.

SINONIMOS = {
    "prioridad": {
        "prioridad", "priorizacion", "prioridades", "priorizar"
    },
    "priorizacion": {
        "prioridad", "priorizacion", "prioridades", "priorizar"
    },
    "ponderaciones": {
        "ponderacion", "ponderaciones", "peso", "pesos",
        "porcentaje", "porcentajes", "urgencia",
        "importancia", "dificultad", "rendimiento"
    },
    "ponderacion": {
        "ponderacion", "ponderaciones", "peso", "pesos",
        "porcentaje", "porcentajes", "urgencia",
        "importancia", "dificultad", "rendimiento"
    },
    "calcular": {
        "calcular", "calcula", "calculo", "formula", "puntaje"
    },
    "factores": {
        "factor", "factores", "urgencia", "importancia",
        "dificultad", "rendimiento"
    },
    "factor": {
        "factor", "factores", "urgencia", "importancia",
        "dificultad", "rendimiento"
    },
    "condiciones": {
        "condicion", "condiciones", "entrada", "datos", "dadas"
    },
    "condicion": {
        "condicion", "condiciones", "entrada", "datos", "dadas"
    },
    "orden": {
        "orden", "ordenamiento", "posicion",
        "posiciones", "aparece", "antes"
    },
    "puntajes": {
        "puntaje", "puntajes"
    },
    "comprobar": {
        "comprobar", "comprueba", "verifica",
        "verificar", "expect"
    },
    "prueba": {
        "prueba", "test", "automatizada", "verificacion"
    },
    "automatizada": {
        "automatizada", "automatizado", "test", "prueba"
    },
    "ca-06": {
        "ca-06", "ca06"
    }
}


# ============================================================
# NORMALIZACION
# ============================================================

def normalizar(texto):
    """Normaliza texto y devuelve un conjunto de terminos."""

    texto = unicodedata.normalize("NFD", texto.lower())

    texto = "".join(
        caracter
        for caracter in texto
        if unicodedata.category(caracter) != "Mn"
    )

    palabras = re.findall(
        r"[a-z]+(?:-\d+)?|\d+(?:[.,]\d+)?",
        texto
    )

    return {
        palabra
        for palabra in palabras
        if palabra not in PALABRAS_VACIAS
    }


# ============================================================
# LECTURA DE METADATOS
# ============================================================

def leer_metadatos(contenido):
    """Extrae los metadatos ubicados antes del primer fragmento."""

    metadatos = {}

    encabezado = re.split(
        r"(?m)^##\s+",
        contenido,
        maxsplit=1
    )[0]

    for linea in encabezado.splitlines():

        if ":" not in linea:
            continue

        clave, valor = linea.split(":", 1)

        metadatos[clave.strip().lower()] = valor.strip()

    return metadatos


# ============================================================
# CARGA Y FRAGMENTACION DOCUMENTAL
# ============================================================

def cargar_fragmentos():
    """Carga fragmentos tematicos con identificadores estables."""

    fragmentos = []
    identificadores = set()

    if not FUENTES_DIR.exists():
        raise FileNotFoundError(
            f"No existe la carpeta de fuentes: {FUENTES_DIR}"
        )

    archivos = sorted(FUENTES_DIR.glob("*.txt"))

    if not archivos:
        raise ValueError("No existen fuentes documentales.")

    for archivo in archivos:

        contenido = archivo.read_text(
            encoding="utf-8-sig"
        )

        metadatos = leer_metadatos(contenido)

        # Cada encabezado ## representa el inicio
        # de una unidad tematica.

        secciones = re.split(
            r"(?m)^##\s+",
            contenido
        )[1:]

        if not secciones:
            raise ValueError(
                f"No se encontraron fragmentos en {archivo.name}"
            )

        for seccion in secciones:

            lineas = seccion.strip().splitlines()

            if not lineas:
                continue

            encabezado = lineas[0].strip()

            coincidencia = re.match(
                r"(DOC-\d+-F\d+)\s*\|\s*(.+)",
                encabezado
            )

            if not coincidencia:
                raise ValueError(
                    f"Encabezado incorrecto en {archivo.name}: "
                    f"{encabezado}"
                )

            fragmento_id = coincidencia.group(1)
            titulo = coincidencia.group(2).strip()

            if fragmento_id in identificadores:
                raise ValueError(
                    f"Identificador duplicado: {fragmento_id}"
                )

            identificadores.add(fragmento_id)

            texto = "\n".join(lineas[1:]).strip()

            if not texto:
                continue

            fragmentos.append({
                "fuente": metadatos.get("id", archivo.stem),
                "archivo": archivo.name,
                "origen": metadatos.get(
                    "fuente",
                    "No especificado"
                ),
                "version": metadatos.get(
                    "version",
                    metadatos.get(
                        "commit de referencia",
                        "No especificada"
                    )
                ),
                "seccion": metadatos.get(
                    "seccion",
                    metadatos.get("secciones", "No especificada")
                ),
                "pagina": metadatos.get(
                    "pagina",
                    metadatos.get("paginas", "No especificada")
                ),
                "tipo": metadatos.get("tipo", "No especificado"),
                "fragmento_id": fragmento_id,
                "titulo": titulo,
                "texto": texto
            })

    return fragmentos


# ============================================================
# EVALUACION DE RELEVANCIA
# ============================================================

def evaluar_fragmento(consulta, fragmento):
    """Calcula la coincidencia lexica entre consulta y fragmento."""

    terminos = normalizar(consulta)

    contenido = normalizar(
        fragmento["titulo"] + " " + fragmento["texto"]
    )

    if not terminos:
        return None

    coincidencias = []
    coincidencias_titulo = []

    for termino in sorted(terminos):

        variantes = SINONIMOS.get(
            termino,
            {termino}
        )

        encontrados = variantes.intersection(contenido)

        if encontrados:
            coincidencias.append(termino)

        encontrados_titulo = variantes.intersection(
            normalizar(fragmento["titulo"])
        )

        if encontrados_titulo:
            coincidencias_titulo.append(termino)

    total = len(terminos)
    cobertura = len(coincidencias) / total

    # Se otorga un pequeno reconocimiento adicional
    # a las coincidencias presentes en el titulo.

    bonificacion_titulo = (
        0.05 * len(coincidencias_titulo) / total
    )

    puntaje = min(
        1.0,
        cobertura + bonificacion_titulo
    )

    terminos_clave = terminos - TERMINOS_GENERALES

    coincidencias_clave = (
        terminos_clave.intersection(coincidencias)
    )

    return {
        "puntaje": round(puntaje, 4),
        "cobertura": round(cobertura, 4),
        "coincidencias": coincidencias,
        "coincidencias_titulo": coincidencias_titulo,
        "terminos_sin_coincidencia": sorted(
            terminos - set(coincidencias)
        ),
        "coincidencias_clave": sorted(coincidencias_clave)
    }


# ============================================================
# RECUPERACION DOCUMENTAL
# ============================================================

def recuperar(consulta, limite=5):
    """
    Recupera los fragmentos documentales mas relevantes.

    Mantiene el contrato de uso:
        recuperar(consulta, limite=5)
    """

    if not isinstance(consulta, str) or not consulta.strip():
        return []

    if not isinstance(limite, int) or limite < 1:
        raise ValueError("El limite debe ser un entero positivo.")

    terminos = normalizar(consulta)

    if not terminos:
        return []

    resultados = []

    for fragmento in cargar_fragmentos():

        evaluacion = evaluar_fragmento(
            consulta,
            fragmento
        )

        if evaluacion is None:
            continue

        # Evitar fragmentos con pocas coincidencias.

        if evaluacion["puntaje"] < UMBRAL_RELEVANCIA:
            continue

        if len(evaluacion["coincidencias"]) < MIN_COINCIDENCIAS:
            continue

        # Una consulta sobre un tema especifico debe
        # encontrar respaldo para al menos un termino clave.

        terminos_clave = terminos - TERMINOS_GENERALES

        if (
            terminos_clave
            and not evaluacion["coincidencias_clave"]
        ):
            continue

        resultados.append({
            **fragmento,
            **evaluacion
        })

    resultados.sort(
        key=lambda resultado: (
            resultado["puntaje"],
            len(resultado["coincidencias"]),
            resultado["fragmento_id"]
        ),
        reverse=True
    )

    return resultados[:limite]


# ============================================================
# REGISTRO DE EVIDENCIAS
# ============================================================

def registrar_consulta(consulta, resultados):
    """Guarda la consulta y sus resultados en formato JSONL."""

    EVIDENCIAS_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    registro = {
        "fecha": datetime.now(timezone.utc).isoformat(),
        "consulta": consulta,
        "estado": (
            "evidencia_encontrada"
            if resultados
            else "sin_evidencia_suficiente"
        ),
        "umbral_relevancia": UMBRAL_RELEVANCIA,
        "fragmentos_recuperados": resultados
    }

    archivo = EVIDENCIAS_DIR / "consultas_rag.jsonl"

    with archivo.open(
        "a",
        encoding="utf-8"
    ) as salida:

        salida.write(
            json.dumps(
                registro,
                ensure_ascii=False
            ) + "\n"
        )


# ============================================================
# EJECUCION PRINCIPAL
# ============================================================

if __name__ == "__main__":

    consulta = input("Ingrese una consulta: ").strip()

    try:

        resultados = recuperar(consulta)

        registrar_consulta(
            consulta,
            resultados
        )

        if not resultados:

            print(
                "\nNo se encontro evidencia documental "
                "con relevancia suficiente."
            )

        else:

            print("\nFRAGMENTOS RECUPERADOS\n")

            for resultado in resultados:

                print(f"Fuente: {resultado['fuente']}")
                print(f"Archivo: {resultado['archivo']}")
                print(f"Version: {resultado['version']}")
                print(f"ID: {resultado['fragmento_id']}")
                print(f"Titulo: {resultado['titulo']}")
                print(f"Puntaje: {resultado['puntaje']}")
                print(f"Cobertura: {resultado['cobertura']}")
                print(
                    "Coincidencias: "
                    f"{', '.join(resultado['coincidencias'])}"
                )
                print(f"Texto:\n{resultado['texto']}")
                print("-" * 60)

    except (ValueError, FileNotFoundError) as error:

        print(f"\nError en el recuperador: {error}")
