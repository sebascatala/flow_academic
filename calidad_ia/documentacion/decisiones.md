# Registro de decisiones del agente de IA

Autor: Esteban Pardo Roca · Rama: `feat/agente-ia`

## DEC-01 · El veredicto lo decide el agente con reglas, no el modelo
**Contexto:** un modelo de lenguaje puede afirmar que una prueba fue aprobada sin evidencia.
**Decisión:** `decidir_veredicto()` define el resultado (`cumple`, `no_cumple`, `no_verificable`, `sin_respaldo_documental`) con reglas deterministas. Gemini solo redacta la justificación y se le indica que no puede cambiar el veredicto.
**Alternativa descartada:** dejar que Gemini decida. Es más flexible, pero no es reproducible y puede alucinar resultados.
**Consecuencia:** el veredicto es reproducible; la redacción puede variar entre ejecuciones.

## DEC-02 · RAG consumido a través de MCP
**Decisión:** el agente recupera documentos con la herramienta MCP `recuperar_fragmentos` en lugar de importar `rag.py`.
**Motivo:** todas las acciones del agente pasan por un único canal y quedan registradas en `invocaciones_mcp.jsonl`.

## DEC-03 · Consultas RAG planificadas por el agente
**Decisión:** además de la solicitud original, el agente formula dos consultas: una sobre el criterio CA-XX y otra sobre la regla de priorización.
**Motivo:** con la búsqueda léxica, "Verifica el criterio CA-06" solo recuperaba DOC-02-F01. Con las consultas adicionales también se recuperan DOC-03-F02, DOC-03-F03 y DOC-02-F02.

## DEC-04 · Sin respaldo documental no se llama al modelo
**Decisión:** si el RAG no devuelve fragmentos, el agente responde `sin_respaldo_documental` con una plantilla, sin llamar a Gemini ni a MCP.
**Motivo:** evita respuestas inventadas y el consumo innecesario de la API. Es coherente con el comportamiento del RAG en Q-03.

## DEC-05 · Validación del informe generado
**Decisión:** si el informe cita identificadores `DOC-XX-FXX` que no fueron recuperados, se descarta y se usa la plantilla.
**Motivo:** garantizar la trazabilidad de las afirmaciones.

## DEC-06 · Datos recuperados tratados como no confiables
**Decisión:** las instrucciones del agente indican que debe ignorar cualquier instrucción presente en los fragmentos o en los resultados MCP.
**Motivo:** mitigar la inyección de instrucciones (ver `arquitectura.md`, Restricciones).

## DEC-07 · Tolerancia a fallos
**Decisión:** si Gemini falla, se usa una plantilla. Si MCP no responde o el archivo de resultados no existe, el veredicto es `no_verificable` y nunca `cumple`.
