# REGISTRO INDIVIDUAL DE USO DE INTELIGENCIA ARTIFICIAL

**Proyecto:** FlowAcademic  
**Integrante:** Ana Elena La Ruta Rosas  
**Código:** 85241  
**Componente asignado:** RAG  
**Asistentes y modelos utilizados:** ChatGPT y Google Gemini.

## 1. Registro de asistencia durante el desarrollo

| ID | Asistente | Propósito | Instrucción utilizada o resumida | Propuesta aprovechada | Método de validación |
|---|---|---|---|---|---|
| IA-01 | ChatGPT | Delimitar el alcance del trabajo. | Ayudar a desarrollar los entregables basándose en el contexto del proyecto y el enunciado del PDF. | Seleccionar CA-06 como criterio de aceptación y establecer la estructura del trabajo. | Contraste con el dossier, el informe del primer incremento y las pruebas existentes. |
| IA-02 | ChatGPT | Preparar las fuentes documentales. | Organizar las fuentes existentes para implementar la recuperación documental. | Selección de tres fuentes e identificación de fragmentos relevantes. | Revisión de los documentos y comparación de sus contenidos. |
| IA-03 | ChatGPT | Implementar y mejorar el recuperador RAG. | Mejorar la fragmentación y recuperación léxica manteniendo el contrato de `recuperar()`. | Normalización, expansión léxica, identificadores únicos y umbral de relevancia. | Ejecución de Q-01, Q-02 y Q-03 desde la terminal. |
| IA-04 | ChatGPT | Identificar errores de procesamiento documental. | Revisar los errores de fragmentos inexistentes e identificadores duplicados. | Comandos de diagnóstico en PowerShell y corrección de las fuentes. | Verificación de encabezados, eliminación de duplicados y nuevas ejecuciones. |
| IA-05 | ChatGPT | Integrar Gemini con el componente RAG. | Implementar la generación de respuestas sustentadas utilizando Gemini. | Cliente reutilizable, construcción del contexto y validación de referencias. | Prueba de conexión y ejecución de consultas documentales. |
| IA-06 | ChatGPT | Proteger las credenciales. | ¿Por qué no guardo la API Key en un archivo `.env` y la saco de una variable del entorno? | Uso de `python-dotenv`, variables de entorno, `.gitignore` y `.env.example`. | Ejecución del cliente configurado mediante `.env` y comprobación de exclusión de credenciales antes de publicar los cambios. |
| IA-07 | ChatGPT | Manejar problemas de disponibilidad. | Otra vez me sale error del servidor. | Reintentos limitados, configuración de modelos alternativos y manejo de errores. | Nueva ejecución exitosa del cliente Gemini. La activación efectiva del fallback queda pendiente de comprobación específica. |
| IA-08 | ChatGPT | Apoyar la documentación y organización del equipo. | Preparar los Issues individuales, Pull Requests y documentos de validación. | Estructura de responsabilidades, documentación técnica y criterios de finalización. | Revisión de las propuestas frente al enunciado y las contribuciones realizadas. |

## 2. Uso de Gemini dentro de la implementación

| ID | Modelo | Consulta | Resultado observado | Validación |
|---|---|---|---|---|
| Q-01 | Gemini 3.5 Flash | ¿Qué factores utiliza FlowAcademic para calcular el puntaje de prioridad y sus ponderaciones? | Respuesta con la fórmula y los cuatro factores de priorización. | Referencias DOC-01-F01, DOC-02-F02 y DOC-02-F04 presentes en los fragmentos recuperados. |
| Q-02 | Gemini 3.5 Flash | ¿Qué condiciones, orden y puntajes debe comprobar la prueba automatizada CA-06? | Respuesta con las condiciones iniciales, orden esperado, posiciones y puntajes. | Cinco referencias documentales válidas, correspondientes a los fragmentos recuperados. |
| Q-03 | No se invocó el modelo | ¿Qué algoritmo utiliza FlowAcademic para calcular la asistencia? | El sistema informó que no existía evidencia documental suficiente. | Registro con cero fragmentos recuperados y `llamada_gemini: false`. |

## 3. Evidencias

Los resultados de la recuperación y generación documental se encuentran registrados en:

- `calidad_ia/evidencias/consultas_rag.jsonl`
- `calidad_ia/evidencias/respuestas_rag.jsonl`
- `calidad_ia/evidencias/flutter_test.jsonl`

Las respuestas exitosas de Q-01 y Q-02 fueron generadas el 30 de noviembre de 2026. Se conservaron también los registros de las ejecuciones fallidas.

## 4. Reflexión sobre el uso de IA

El uso de asistentes de inteligencia artificial permitió agilizar el desarrollo del componente RAG, identificar errores y evaluar alternativas de implementación. Sin embargo, las propuestas generadas requirieron ajustes y comprobaciones en el entorno local antes de incorporarse al proyecto.

Durante el desarrollo se identificaron problemas relacionados con la fragmentación documental, los identificadores duplicados y la disponibilidad de los modelos de lenguaje. Estos inconvenientes demostraron la necesidad de contrastar las propuestas de IA con el comportamiento real del sistema.

La inteligencia artificial se utilizó como herramienta de apoyo, mientras que las decisiones de implementación y la aceptación de los resultados permanecieron bajo responsabilidad del equipo.