# Pruebas del agente integrado

- Componente: `codigo_o_configuracion/agente.py`
- Modelo: gemini-3.5-flash
- Commit base del MVP: 7069449
- Registro: `evidencias/ejecuciones_agente.jsonl` y `evidencias/invocaciones_mcp.jsonl`

| ID | Escenario | Comando | Resultado esperado | Resultado observado | Estado |
|---|---|---|---|---|---|
| T-01 | Verificación completa de CA-06 | `py agente.py "Verifica el criterio CA-06" --escenario T-01` | Veredicto `cumple`, con citas documentales válidas y evidencia MCP de la ejecución. | Veredicto `cumple`. RAG: DOC-02-F01, DOC-02-F02, DOC-02-F04, DOC-03-F02 y DOC-03-F03. MCP: resultado `success`, suite exitosa. Informe con limitaciones. | Cumple |
| T-04 | [completar según el enunciado] | | | | |

## Evidencias
- T-01: `evidencias/capturas/T-01.png`

## Limitaciones
- MCP lee resultados guardados de Flutter; el agente no ejecuta las pruebas.
- La redacción de Gemini puede variar entre ejecuciones, pero el veredicto no cambia.
