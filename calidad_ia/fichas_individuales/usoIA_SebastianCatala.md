# REGISTRO INDIVIDUAL DE USO DE INTELIGENCIA ARTIFICIAL

**Proyecto:** FlowAcademic  
**Integrante:** Sebastián [APELLIDOS]  
**Código:** [CÓDIGO]  
**Componente asignado:** Servidor y cliente MCP, y prueba T-03.  
**Asistentes y modelos utilizados:** Claude (Anthropic). `[Añade otros asistentes si los usaste.]`

## 1. Registro de asistencia durante el desarrollo

| ID | Asistente | Propósito | Instrucción utilizada o resumida | Propuesta aprovechada | Método de validación |
|---|---|---|---|---|---|
| IA-01 | Claude | Delimitar qué se necesitaba para el componente MCP. | Tengo que armar un servidor y un cliente MCP; indicar qué información enviar. Se aportaron el RAG existente, el cliente de Gemini, el `requirements.txt` y los resultados de Flutter. | Diseño de un servidor de solo lectura que expone los resultados de Flutter, y un cliente que registra cada invocación. | Contraste con el enunciado (apartado C y prueba T-03). |
| IA-02 | Claude | Implementar el servidor y el cliente MCP. | Con el enunciado y `mcp==2.3.0`, generar el servidor y el cliente. | `servidor_mcp.py` y `cliente_mcp.py`: cuatro herramientas, estados `ok`, `sin_resultado`, `argumento_invalido` y `error_archivo`, validación del identificador, variable de entorno para provocar fallos y registro en `invocaciones_mcp.jsonl`. | Ejecución de `cliente_mcp.py` en mi equipo: seis casos con el estado esperado y archivo de registro creado. |
| IA-03 | Claude | Entender cómo funcionan el servidor, el cliente y su relación con Gemini. | Explicar qué hace el servidor, qué hace el cliente y cómo se conecta el MCP con el código. | Explicación del flujo agente → cliente MCP → servidor, y de que Gemini solo redacta el informe. | `[Indica cómo lo contrastaste: lectura de servidor_mcp.py, cliente_mcp.py y agente.py.]` |
| IA-04 | Claude | Resolver el error de ejecución de Python. | Pegué el error `python.exe failed to run` y la salida de `where.exe python` y `py -0p`. | Usar `py -3.14`, crear un entorno virtual y ejecutar con la ruta del intérprete del entorno, evitando el alias roto y la versión alfa. | Instalación de dependencias y ejecución correcta de `cliente_mcp.py` y `agente.py`. |
| IA-05 | Claude | Preparar y registrar la prueba T-03. | Cómo ejecutar T-03 con el agente y qué comprobar. | Comando `agente.py --escenario T-03 --resultados no_existe.jsonl` y definición del resultado esperado antes de ejecutar. | Ejecución real; salida contrastada con el registro en `ejecuciones_agente.jsonl` (línea `[N]`). |
| IA-06 | Claude | Apoyar la documentación y la exposición. | Redactar la sección del informe, la descripción del Pull Request y un guion para mis diapositivas. | Texto de la sección C del informe, descripción del PR y guion de las diapositivas 5, 7 y 8. | `[Indica cómo lo revisaste: contraste con tus registros y corrección de las cifras y fechas.]` |

## 2. Uso de Gemini dentro de la implementación

| ID | Modelo | Consulta | Resultado observado | Validación |
|---|---|---|---|---|
| T-03 | Gemini (llamada fallida) | "Verifica el criterio CA-06" con archivo de resultados inexistente | La llamada a Gemini falló con `RuntimeError`; el agente usó el informe de plantilla y no afirmó éxito. Causa `[confirmada: ___ / no confirmada]`. | Veredicto `no_verificable`, `modelo: None` y `error_gemini` en `ejecuciones_agente.jsonl`. |

`[Si repites T-03 con Gemini activo, añade una fila T-03b con el resultado real.]`

## 3. Evidencias

- `calidad_ia/evidencias/invocaciones_mcp.jsonl`
- `calidad_ia/evidencias/ejecuciones_agente.jsonl`
- `calidad_ia/evidencias/flutter_test.jsonl`

Las ejecuciones de T-03 se realizaron el `[FECHA Y HORA]`. Se conservan los registros de las ejecuciones en las que Gemini falló.

## 4. Reflexión sobre el uso de IA

El asistente permitió avanzar con el servidor y el cliente MCP y entender cómo se integran con el resto del sistema. Sin embargo, el código generado no podía darse por bueno sin ejecutarlo: dependía de una versión del SDK con una API distinta a la que se conoce de versiones anteriores, y en mi equipo aparecieron problemas de entorno (un alias de Python roto y una versión alfa instalada por defecto) que solo se resolvieron al ejecutar y depurar.

La prueba T-03 mostró además un defecto en el sistema: el control del informe valida las citas, pero no impide que el texto del modelo contradiga el veredicto. Esto refuerza que la salida de un asistente debe contrastarse con registros reales y no aceptarse por su apariencia. La explicación de cada pieza y la aceptación de los resultados siguen bajo mi responsabilidad.