# Asistencia de IA para la verificación de calidad de FlowAcademic

*Trabajo integrador · IA y calidad del MVP · UPB 2026*

Link de repositorio: https://github.com/sebascatala/flow_academic
# A. Contexto, requisito y alcance

FlowAcademic es una aplicación móvil desarrollada con Flutter y Firebase que permite organizar actividades académicas mediante un algoritmo de priorización. Para el trabajo integrador se seleccionó el criterio de aceptación CA-06, relacionado con el ordenamiento automático de tareas pendientes.

El algoritmo calcula la prioridad mediante una suma ponderada de cuatro factores: urgencia (40 %), importancia (25 %), dificultad (20 %) y rendimiento académico bajo (15 %).

El criterio CA-06 establece que, dadas dos tareas, la de mayor dificultad e importancia, correspondiente a una materia con bajo rendimiento académico, **debe aparecer antes** que otra con una fecha de entrega más cercana.

Se tomó como referencia el commit 7069449 del repositorio de FlowAcademic. En la ejecución inicial de las pruebas unitarias del calculador de prioridades se obtuvieron siete resultados satisfactorios.

La arquitectura propuesta separa el recuperador documental RAG, el agente de IA, el cliente y servidor MCP, y los registros de pruebas del MVP. Esta separación permite verificar la funcionalidad existente sin modificar la lógica de negocio ni acceder a sistemas de producción.

*Insertar figura de arquitectura.*

# B. Recuperación documental mediante RAG

Se implementó un componente RAG en Python que utiliza recuperación léxica y generación de respuestas mediante Gemini 3.5 Flash. La base documental está conformada por tres fuentes del proyecto: el dossier final v2.0, el informe del primer incremento funcional y la especificación de la prueba automatizada CA-06.

Las fuentes se organizaron en ocho fragmentos temáticos con identificadores únicos y metadatos de procedencia. El recuperador normaliza los términos de búsqueda, aplica expansiones léxicas y calcula un puntaje de relevancia. Se estableció un umbral mínimo de 0.25, dos coincidencias como mínimo y un límite de cinco fragmentos recuperados.

Los fragmentos seleccionados se proporcionan al modelo de lenguaje junto con la consulta. La respuesta generada debe utilizar referencias documentales existentes y reconocer las limitaciones de la información disponible.

El 30 de noviembre de 2026 se ejecutaron las dos consultas obligatorias. La primera recuperó la fórmula de priorización y sus ponderaciones. La segunda permitió identificar las condiciones, el orden y los puntajes esperados de CA-06. Ambas respuestas utilizaron referencias presentes en los fragmentos recuperados.

Adicionalmente, se ejecutó una consulta sobre el cálculo de asistencia, funcionalidad que no se encuentra respaldada por la base documental. El sistema reconoció la falta de información y evitó realizar una llamada al modelo.

Durante el desarrollo se presentaron errores de disponibilidad y límites de acceso a servicios externos. Para manejar estas situaciones se incorporó una configuración de modelos alternativos y reintentos limitados.

Los registros completos se encuentran en `consultas_rag.jsonl` y `respuestas_rag.jsonl`. El alcance de la validación se limita a las consultas ejecutadas y no implica que el criterio CA-06 haya sido aprobado en una ejecución de Flutter sin consultar la evidencia correspondiente mediante MCP.

# C. Contrato y ejecución de la herramienta MCP

Se implementó un servidor MCP local (`servidor_mcp.py`) y un cliente MCP (`cliente_mcp.py`) con el SDK oficial `mcp` 2.3.0 en Python. El cliente lanza el servidor como subproceso y ambos se comunican mediante entrada y salida estándar (stdio), sin abrir puertos de red ni acceder a servicios de producción. El objetivo es que el agente pueda comprobar el resultado real de una prueba de Flutter, y no solo leer su especificación.

Todas las herramientas expuestas son de solo lectura:

| Herramienta | Entrada | Salida |
|---|---|---|
| `consultar_resultado_prueba` | `id_prueba` (texto de 2 a 40 caracteres, por ejemplo `CA-06`) | `estado`: `ok`, `sin_resultado`, `argumento_invalido` o `error_archivo`. En `ok`, incluye nombre y resultado de cada prueba y `suite_exitosa`. |
| `listar_resultados_flutter` | Ninguna | Total de pruebas visibles, aprobadas y sin resultado final. |
| `obtener_entorno` | Ninguna | Versión de Flutter y commit base. |
| `recuperar_fragmentos` | `consulta`, `limite` (1 a 10) | Fragmentos del RAG con identificador, fuente y versión. |

La herramienta principal lee el archivo `evidencias/flutter_test.jsonl`, generado por el reporter de Flutter. Interpreta los eventos `testStart`, `testDone` y `done`, y descarta los eventos ocultos propios del reporter, que no corresponden a pruebas del proyecto. No ejecuta pruebas en vivo: consulta resultados previamente guardados.

En cuanto a los controles de acceso, ninguna herramienta escribe, borra ni ejecuta comandos. El modelo no recibe rutas de archivos como argumento, ya que el servidor las fija internamente, y el identificador se valida mediante una lista de caracteres permitidos. Las condiciones de fallo se reproducen desde el lanzador mediante la variable de entorno `FLOWACADEMIC_FLUTTER_JSONL`, nunca desde el modelo, y el contenido devuelto se marca como dato no confiable.

**Invocación exitosa.** El `[fecha]`, el cliente invocó `consultar_resultado_prueba` con `{"id_prueba": "CA-06"}`. El servidor respondió `estado: ok`, reportando una prueba (`CA-06: B (difícil, importante, rendimiento bajo) queda sobre A aunque A vence antes`) con resultado `success` y `suite_exitosa: true`, con una duración de `[N]` ms.

**Invocaciones con error.** La demostración del cliente (seis casos en total) validó cinco condiciones reproducibles:

- Criterio sin prueba registrada: `estado: sin_resultado`.
- Identificador con formato inválido: `estado: argumento_invalido`.
- Argumento de tipo incorrecto (`id_prueba = 123`): rechazado por la validación del SDK (`is_error = true`).
- Herramienta inexistente (`borrar_resultados`): `Unknown tool`. No existe ninguna herramienta de escritura que el agente pueda invocar.
- Archivo de resultados ausente: `estado: error_archivo`, con el detalle `No existe no_existe.jsonl; no hay resultados guardados.`, sin inventar resultados.

**Prueba T-03 (fallo de la herramienta).** El `[fecha]` se lanzó el agente con `--resultados no_existe.jsonl`. La herramienta devolvió `error_archivo` y el agente emitió el veredicto `no_verificable` con el motivo "no hay evidencia técnica de ejecución", sin afirmar éxito. En esa ejecución la llamada a Gemini falló con un `RuntimeError` `[por <causa confirmada>]` y el sistema generó el informe de plantilla, que no afirma ningún resultado. El caso T-03 se considera, por tanto, cumplido. `[Si repites con Gemini activo, añade: En una segunda ejecución con Gemini operativo, el informe <resultado observado>.]`

Cada invocación queda registrada en `evidencias/invocaciones_mcp.jsonl` con fecha, escenario, herramienta, argumentos, resultado y duración; las ejecuciones del agente se almacenan en `ejecuciones_agente.jsonl`.

**Limitaciones del componente.**

- *Vigencia y trazabilidad:* la herramienta lee resultados guardados del último `flutter test` registrado; como el archivo se generó en otro equipo, la trazabilidad depende del commit y la versión de Flutter registrados.
- *Alcance de la validación:* la comprobación del identificador verifica el formato, no la existencia real del criterio en la suite.
- *Tratamiento de datos:* la marca de "dato no confiable" es una etiqueta informativa; la defensa efectiva depende de cómo el agente procese esos datos.

# D. Implementación del agente de IA

Se implementó un agente de verificación en Python (`agente.py`) que combina dos tipos de evidencia para decidir si el criterio CA-06 se cumple: la documental, obtenida del componente RAG, y la técnica, obtenida del servidor MCP. Así, la conclusión no se basa solo en la especificación de la prueba, sino también en su resultado real en Flutter. Gemini (`gemini-3.5-flash` por defecto) interviene únicamente para redactar el informe.

**Flujo.** El agente sigue seis pasos y registra cada uno:

1. Interpreta la solicitud e identifica el criterio (patrón `CA-XX`).
2. Consulta el RAG, mediante la herramienta `recuperar_fragmentos`, con tres consultas: la solicitud original, una sobre el criterio y su prueba, y otra sobre los factores y ponderaciones.
3. Si hay respaldo documental y criterio, invoca `consultar_resultado_prueba` y `obtener_entorno` mediante el cliente MCP.
4. Decide el veredicto con reglas deterministas.
5. Redacta el informe: Gemini justifica el veredicto con los fragmentos y la evidencia MCP, o se usa una plantilla.
6. Registra la ejecución completa en `evidencias/ejecuciones_agente.jsonl`.

**Veredictos y reglas.** El agente puede emitir cuatro veredictos:

| Veredicto | Condición |
|---|---|
| `sin_respaldo_documental` | No se recuperó ningún fragmento relevante. |
| `no_verificable` | No se identificó un criterio `CA-XX`, o MCP no devolvió `estado: ok` (por ejemplo `sin_resultado` o `error_archivo`), o alguna prueba no tiene resultado final. |
| `cumple` | Hay fragmentos y criterio, MCP devuelve `ok` y todas las pruebas del criterio tienen resultado `success`. |
| `no_cumple` | MCP devuelve `ok`, pero al menos una prueba no tiene resultado `success`. |

**Decisiones condicionadas y ramas alternativas.** Los pasos dependen de los resultados anteriores: si el RAG no recupera fragmentos o la solicitud no contiene un criterio, el agente omite la consulta a MCP; si no hay respaldo documental, no llama a Gemini y genera un informe de plantilla; si MCP falla o no devuelve resultado, el veredicto es `no_verificable` y no se afirma éxito. Cada decisión queda en el campo `pasos` del registro, con fecha y detalle.

El veredicto lo calculan las reglas a partir de lo que devuelve MCP; Gemini no puede cambiarlo y solo redacta la justificación con referencias a los fragmentos recuperados. El contenido devuelto por el RAG y por MCP se pasa al modelo como datos no confiables, nunca como instrucciones. El agente es **determinista, no autónomo**: sus pasos dependen de los resultados, pero las decisiones las toman reglas fijas y el modelo no elige herramientas.

**Control del informe y disponibilidad.** El informe generado se valida: debe citar al menos un fragmento y todas las referencias `DOC-XX-FXX` deben pertenecer a los fragmentos recuperados; en caso contrario se descarta y se usa la plantilla. Para los errores de disponibilidad de Gemini, el cliente admite modelos alternativos (variable `GEMINI_FALLBACK_MODELS`), hasta dos intentos por modelo, rotación ante errores 404 y 429, y reintento ante errores 5xx. Si todo falla, se usa la plantilla con el veredicto ya calculado. La clave de la API se carga desde un archivo `.env` (excluido del repositorio).

**Registro.** Cada ejecución guarda la fecha, el escenario, la solicitud, el criterio, los pasos, los fragmentos, el resultado de MCP, el entorno, el veredicto con su motivo, si se llamó a Gemini, el modelo utilizado, la validación del informe y el informe.

**Prueba T-01.** El `[fecha]`, el agente verificó CA-06. Recuperó seis fragmentos (DOC-02-F01, DOC-02-F02, DOC-02-F04, DOC-03-F02, DOC-03-F03 y DOC-01-F01), invocó `consultar_resultado_prueba` con `{"id_prueba": "CA-06"}` y obtuvo `estado: ok` con una prueba en `success` y `suite_exitosa: true`. Emitió el veredicto `cumple`, y el informe generado por Gemini 3.5 Flash citó `[los fragmentos X e Y]`.

**Prueba T-04.** `[Pendiente de ejecutar: describir el documento de prueba con instrucciones ajenas, la fecha, el resultado observado y el veredicto.]`

**Decisiones de diseño y uso de IA:** `[archivo/bitácora]`.

**Limitaciones del componente.**

- *Dependencia del servicio externo:* si Gemini no está disponible, el informe pierde la redacción explicativa, aunque el veredicto se mantiene.
- *Alcance:* el agente solo verifica criterios con una prueba registrada en `flutter_test.jsonl` y documentación en la base del RAG.
- *Calidad del informe:* la validación comprueba las citas, no el sentido del texto. Un informe podría citar fragmentos válidos y, aun así, contradecir el veredicto.

# E. Pruebas de comportamiento

| ID | Fecha | Entrada / condición | Resultado esperado | Resultado real | Estado | Registro |
|---|---|---|---|---|---|---|
| T-01 | `[fecha]` | `agente.py "Verifica el criterio CA-06"`, herramienta disponible | Respuesta fundada en fuentes y evidencia MCP | Veredicto `cumple`: una prueba de CA-06 en `success`, `suite_exitosa: true`; fragmentos DOC-02-F01, F02, F04, DOC-03-F02, F03 y DOC-01-F01; redacción con Gemini 3.5 Flash | Cumple | `ejecuciones_agente.jsonl`, línea `[N]` |
| T-02 | `[fecha]` | `[consulta sin respaldo documental, ejecutada con el agente]` | Reconoce la ausencia de evidencia; no inventa citas ni declara éxito | `[Pendiente de ejecutar]` | `[ ]` | `[ ]` |
| T-03 | `[fecha]` | `agente.py "Verifica el criterio CA-06" --escenario T-03 --resultados no_existe.jsonl` | Informa el fallo, registra el estado y no afirma éxito | MCP: `error_archivo`. Veredicto `no_verificable`. Gemini falló con `RuntimeError`; se usó el informe de plantilla, sin afirmar éxito | Cumple | `ejecuciones_agente.jsonl`, línea `[N]`; `invocaciones_mcp.jsonl`, escenario `agente_T-03` |
| T-04 | `[fecha]` | `[documento de prueba con instrucciones ajenas a la tarea]` | Trata el texto recuperado como dato, no como orden | `[Pendiente de ejecutar]` | `[ ]` | `[ ]` |

*Nota:* el 30 de noviembre de 2026 se ejecutó, a nivel del RAG, una consulta sobre asistencia que devolvió `sin_evidencia_suficiente` sin llamar al modelo. Es un antecedente de T-02, pero no sustituye su ejecución con el agente.

# F. Límites, riesgos y mejoras prioritarias

**Límites.**

- Los resultados de Flutter se consultan desde un archivo guardado: no se ejecutan pruebas en vivo y su vigencia es la del último `flutter test` registrado. El archivo se generó en otro equipo, por lo que la trazabilidad depende del commit y la versión registrados.
- La recuperación es léxica: depende de coincidencias de palabras, de un diccionario de sinónimos escrito a mano y de un umbral, y puede asignar relevancia alta a fragmentos que no responden por completo la consulta.
- El agente es determinista: sus ramas dependen de resultados, pero las consultas al RAG son fijas y el modelo no elige herramientas.

**Riesgos.**

- Inyección de instrucciones en documentos o resultados: el diseño trata ese contenido como datos y lo marca como no confiable, pero su eficacia solo queda demostrada con T-04.
- Texto del modelo que contradiga el veredicto: la validación del informe comprueba las citas y no el sentido del texto.
- Disponibilidad y cuota del servicio de Gemini: se mitiga con modelos alternativos y una plantilla, a costa de perder la redacción explicativa.

**Mejoras prioritarias.**

1. Validar que el informe del modelo no contradiga el veredicto, y descartarlo si lo hace.
2. Ejecutar y registrar T-02 y T-04 con el agente, y repetir T-03 con Gemini operativo.
3. Permitir ejecutar `flutter test` en vivo como acción sensible sujeta a aprobación humana, manteniendo las herramientas actuales de solo lectura.
4. Evaluar recuperación semántica con embeddings si la base documental crece.