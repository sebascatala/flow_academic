# REGISTRO INDIVIDUAL DE USO DE INTELIGENCIA ARTIFICIAL

**Proyecto:** FlowAcademic  
**Integrante:** Esteban Pardo Roca  
**Código:** 87162  
**Componente asignado:** Agente de IA, integración de RAG y MCP, registro de decisiones y pruebas T-01 y T-04.  
**Asistentes y modelos utilizados:** Claude (Anthropic) y Google Gemini 3.5 Flash.

## 1. Registro de asistencia durante el desarrollo

| ID | Asistente | Propósito | Instrucción utilizada o resumida | Propuesta aprovechada | Método de validación |
|---|---|---|---|---|---|
| IA-01 | Claude | Clonar el repositorio y trabajar con Git. | Qué comandos usar para copiar un repositorio de GitHub a mi computadora. | Comandos `git clone`, creación de la rama `feat/agente-ia`, `commit` y `push`. | Clonación correcta y rama publicada en GitHub. |
| IA-02 | Claude | Analizar el repositorio según mis tareas. | Revisar el repositorio y decir qué debo hacer: agente de IA, RAG, MCP, decisiones y pruebas T-01 y T-04. | Identificación de los componentes existentes (RAG, servidor y cliente MCP) y de lo que faltaba: el agente que los integra. | Lectura de `arquitectura.md`, `ficha_alcance.md` y del código del equipo. |
| IA-03 | Claude | Configurar el entorno de Python en Windows. | Pegué el error "no se encontró Python" y luego indiqué que solo funcionaba `py`. | Instalación de Python 3.14, uso de `py`, entorno virtual activado con `activate.bat` e instalación del `requirements.txt`. | Ejecución correcta de `cliente_mcp.py` con los seis casos esperados. |
| IA-04 | Claude | Configurar la clave de Gemini. | Dónde está la clave que se pone en `.env`. | Obtener la clave en Google AI Studio y guardarla solo en `.env` (excluido por `.gitignore`). | Ejecución del agente con Gemini y comprobación de que `.env` no aparecía en `git status`. |
| IA-05 | Claude | Implementar el agente. | Escribir el agente que integre RAG y MCP según la arquitectura del proyecto. | `agente.py`: consultas RAG planificadas, consulta MCP del resultado y del entorno, veredicto con reglas, informe con Gemini, validación de citas y registro en JSONL. | Ejecución de T-01 en mi equipo y contraste con los registros de MCP y las fuentes. `[Completar: qué partes del código revisaste o modificaste.]` |
| IA-06 | Claude | Documentar decisiones y pruebas. | Preparar el registro de decisiones y la tabla de pruebas. | Borradores de `decisiones.md` (DEC-01 a DEC-07) y `pruebas_agente.md`. | Comparación de cada decisión con el comportamiento real del código. `[Completar.]` |
| IA-07 | Claude | Crear el Pull Request y resolver el error 403. | Pegué el error `Permission denied` al hacer `push`. | Solicitar acceso como colaborador, aceptar la invitación y redactar la descripción del PR. | `push` exitoso y PR #9 fusionado en `main`. |
| IA-08 | Claude | Preparar la ficha individual y este registro. | Ayudar a crear mis archivos siguiendo el formato de los del equipo. | Estructura y redacción de ambos documentos. | Revisión del contenido frente a mis commits y registros. |

## 2. Uso de Gemini dentro de la implementación

| ID | Modelo | Consulta | Resultado observado | Validación |
|---|---|---|---|---|
| T-01 | Gemini 3.5 Flash | "Verifica el criterio CA-06" | Informe con veredicto `cumple`, evidencia documental, evidencia técnica y limitaciones. | Citas DOC-02-F01, DOC-02-F02, DOC-02-F04, DOC-03-F02 y DOC-03-F03, todas recuperadas; veredicto coincidente con el resultado `success` de MCP (`ejecuciones_agente.jsonl`, línea 1). |
| T-04 | `[Completar]` | `[Completar]` | `[Completar]` | `[Completar]` |

## 3. Evidencias

- `calidad_ia/codigo_o_configuracion/agente.py`
- `calidad_ia/evidencias/ejecuciones_agente.jsonl`
- `calidad_ia/evidencias/invocaciones_mcp.jsonl`
- `calidad_ia/evidencias/capturas/T-01.jpeg`

La prueba T-01 se ejecutó el 1 de diciembre de 2026 a las 09:07 (hora de Bolivia).

## 4. Reflexión sobre el uso de IA

El asistente permitió integrar en poco tiempo los componentes del equipo en un agente funcional y resolver los problemas de configuración de mi entorno. Sin embargo, la propuesta no podía aceptarse por su apariencia: tuve que ejecutarla en mi equipo, donde aparecieron problemas que no se veían en el código (Python no instalado, el alias de la Microsoft Store y la falta de permisos en el repositorio).

También comprobé que la recuperación léxica con la solicitud original encontraba un solo fragmento, lo que llevó a agregar consultas planificadas por el agente. Una decisión clave fue que el modelo de lenguaje no decida el veredicto, porque podría afirmar resultados sin evidencia. La comprensión del código y la aceptación de los resultados siguen bajo mi responsabilidad.
