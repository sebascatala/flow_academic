# FICHA DE CONTRIBUCIÓN INDIVIDUAL

**Proyecto:** FlowAcademic  
**Trabajo:** Calidad y automatización del MVP con RAG, MCP y agentes de IA  
**Integrante:** Sebastián [APELLIDOS]  
**Código:** [CÓDIGO]  
**Responsabilidad:** Servidor y cliente MCP para consultar resultados reales de Flutter, documentación de las invocaciones y prueba T-03.

## 1. Aporte individual

Implementé el servidor MCP (`servidor_mcp.py`) y el cliente MCP (`cliente_mcp.py`) que permiten al agente comprobar el resultado real de una prueba de Flutter, y no solo leer su especificación. El servidor expone cuatro herramientas de solo lectura: `consultar_resultado_prueba`, `listar_resultados_flutter`, `obtener_entorno` y `recuperar_fragmentos`, esta última como envoltorio del recuperador RAG. El cliente lanza el servidor como subproceso mediante stdio, invoca las herramientas y registra cada llamada en `invocaciones_mcp.jsonl` con fecha, escenario, argumentos, resultado y duración.

Preparé el entorno de ejecución en mi equipo (entorno virtual con Python 3.14 y las dependencias del `requirements.txt`) y ejecuté la demostración del cliente, que produjo una invocación exitosa y cinco condiciones de error: sin resultado, argumento inválido, argumento de tipo incorrecto, herramienta inexistente y archivo de resultados ausente.

Ejecuté la prueba T-03 con el agente, apuntando el archivo de resultados a una ruta inexistente. La herramienta devolvió `error_archivo`, el agente emitió el veredicto `no_verificable` y no afirmó éxito. En esa ejecución la llamada a Gemini falló con un `RuntimeError` y el sistema generó el informe de plantilla. `[Si repites T-03 con Gemini activo, añade aquí el resultado real.]`

## 2. Evidencias de la contribución

- Rama de trabajo: `[RAMA]`.
- Commit de referencia del MVP: `7069449`.
- Archivos: `servidor_mcp.py` y `cliente_mcp.py`.
- Registros: `invocaciones_mcp.jsonl` (invocaciones de la demostración y de las ejecuciones del agente) y `ejecuciones_agente.jsonl` (T-03, línea `[N]`).
- Resultados de Flutter consultados: `flutter_test.jsonl`, `flutter_version.txt` y `commit_base.txt`.
- Pull Request: `[ENLACE O NÚMERO]`.

## 3. Decisión técnica

Utilicé el transporte stdio en lugar de HTTP, porque el servidor corre como un proceso local sin abrir puertos, lo que encaja con el requisito de un entorno controlado y es más sencillo de reproducir. Además, las herramientas devuelven el estado dentro del resultado (`ok`, `sin_resultado`, `argumento_invalido`, `error_archivo`) en lugar de lanzar excepciones, porque el SDK reemplaza el detalle de una excepción por un mensaje genérico y el agente necesita distinguir cada situación para decidir.

## 4. Verificación realizada

Ejecuté `cliente_mcp.py` en mi equipo y comprobé que los seis casos devolvían el estado esperado, que se creaba `invocaciones_mcp.jsonl` y que las llamadas quedaban registradas. `[Describe aquí cómo contrastaste el resultado de CA-06 con tu flutter_test.jsonl, solo si lo hiciste.]` Para T-03 definí el resultado esperado antes de ejecutar (no afirmar éxito, informar el fallo y registrar el estado) y lo contrasté con la salida real y con el registro generado.

## 5. Limitaciones encontradas

El servidor lee resultados guardados: no ejecuta las pruebas en vivo, por lo que la evidencia es tan reciente como el último `flutter test` registrado, y el archivo de resultados se generó en otro equipo. La validación del identificador comprueba el formato, no que el criterio exista. Además, durante T-03 observé que el control del informe del agente solo valida las citas documentales y no impide que el texto del modelo contradiga el veredicto; hoy el veredicto lo fija el código, pero es una mejora prioritaria. También encontré que la herramienta de recuperación aún `[no fue probada / fue probada]` con el recuperador real fuera del agente.

## 6. Uso y validación de IA

Utilicé Claude como apoyo para diseñar y generar el servidor y el cliente MCP, depurar el entorno de Python y preparar la prueba T-03. El código propuesto no se aceptó sin comprobarlo: lo ejecuté en mi equipo con Windows y Python 3.14, resolví los problemas de entorno que aparecieron (un alias de Python roto y una versión alfa instalada por defecto) y contrasté las salidas con los registros generados. Las decisiones de diseño y la aceptación de los resultados siguen bajo mi responsabilidad.