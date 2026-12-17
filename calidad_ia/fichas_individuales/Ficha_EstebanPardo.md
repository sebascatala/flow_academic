# FICHA DE CONTRIBUCIÓN INDIVIDUAL

**Proyecto:** FlowAcademic  
**Trabajo:** Calidad y automatización del MVP con RAG, MCP y agentes de IA  
**Integrante:** Esteban Pardo Roca  
**Código:** 87162  
**Responsabilidad:** Implementación del agente de IA, integración de RAG y MCP, registro de decisiones y pruebas T-01 y T-04.

## 1. Aporte individual

Implementé el agente de verificación (`agente.py`), el componente que une las piezas desarrolladas por el equipo según el flujo definido en `arquitectura.md`: solicitud del evaluador → recuperación documental (RAG) → evidencia técnica (MCP) → veredicto → informe.

El agente interpreta la solicitud e identifica el criterio de aceptación (por ejemplo, CA-06). Recupera la documentación mediante la herramienta MCP `recuperar_fragmentos`, que envuelve el recuperador RAG, y planifica dos consultas adicionales: una sobre el criterio y otra sobre la regla de priorización. Luego consulta por MCP el resultado real de la prueba de Flutter (`consultar_resultado_prueba`) y el entorno de ejecución (`obtener_entorno`). Con esa información decide el veredicto (`cumple`, `no_cumple`, `no_verificable` o `sin_respaldo_documental`) y solicita a Gemini la redacción del informe con citas a los fragmentos. Cada ejecución queda registrada en `ejecuciones_agente.jsonl`.

Además, documenté siete decisiones técnicas en `decisiones.md`, registré los resultados en `pruebas_agente.md` y ejecuté la prueba T-01. `[Completar cuando se ejecute T-04.]`

## 2. Evidencias de la contribución

- Rama de trabajo: `feat/agente-ia`.
- Pull Request: #9 (fusionado en `main`).
- Commits: `7cc94b3` (agente, decisiones y T-01), `5f15c4e` (captura de T-01) y `74339af` (registro de uso de IA).
- Commit de referencia del MVP: `7069449`.
- Archivos: `codigo_o_configuracion/agente.py`, `documentacion/decisiones.md` y `documentacion/pruebas_agente.md`.
- Registros: `evidencias/ejecuciones_agente.jsonl` (T-01, línea 1) e `evidencias/invocaciones_mcp.jsonl` (invocaciones con escenario `agente_T-01`).
- Captura: `evidencias/capturas/T-01.jpeg`.

## 3. Decisión técnica

El veredicto lo decide el agente mediante reglas deterministas en `decidir_veredicto()`, y no el modelo de lenguaje. Gemini solo redacta la justificación y se le indica que no puede modificar el veredicto. Elegí este diseño porque un modelo puede afirmar que una prueba fue aprobada sin evidencia real; con reglas fijas, el resultado es reproducible y solo puede ser `cumple` si MCP devuelve el resultado `success` de la prueba. Además, si el RAG no recupera fragmentos, el agente responde sin llamar a Gemini, y si Gemini falla se genera un informe de plantilla.

## 4. Verificación realizada

Antes de ejecutar T-01 definí el resultado esperado: veredicto `cumple`, citas documentales válidas y evidencia MCP de la ejecución. Ejecuté `py agente.py "Verifica el criterio CA-06" --escenario T-01` en mi equipo con Windows y Gemini 3.5 Flash. El agente recuperó DOC-02-F01, DOC-02-F02, DOC-02-F04, DOC-03-F02 y DOC-03-F03; MCP devolvió el resultado `success` y la suite exitosa; y el veredicto fue `cumple`. Comprobé que las citas del informe correspondían a fragmentos recuperados y que los puntajes mencionados (0.797 y 0.448) coincidían con la especificación de la prueba.

`[Agregar la verificación de T-04.]`

## 5. Limitaciones encontradas

El agente no ejecuta las pruebas de Flutter: lee resultados guardados mediante MCP, por lo que la evidencia es tan reciente como el último `flutter test` registrado. La validación del informe comprueba que las citas existan, pero no impide que el texto del modelo contradiga el veredicto; el veredicto mostrado lo fija el código, pero sería una mejora necesaria. La redacción de Gemini puede variar entre ejecuciones. Además, la recuperación léxica con la solicitud original ("Verifica el criterio CA-06") solo encontraba un fragmento, por lo que tuve que agregar consultas planificadas por el agente.

## 6. Uso y validación de IA

Utilicé Claude como apoyo para configurar el entorno en Windows (Git, Python, entorno virtual y clave de Gemini), analizar el repositorio, generar el código del agente y redactar los borradores de la documentación. El código no se aceptó sin comprobarlo: lo ejecuté en mi equipo, resolví los problemas de entorno que aparecieron (Python no instalado y el alias de la Microsoft Store, que obligó a usar `py`) y contrasté la salida con los registros de MCP y con las fuentes documentales. Gemini se utilizó como modelo de redacción dentro del agente. Las decisiones de diseño y la aceptación de los resultados siguen bajo mi responsabilidad.
