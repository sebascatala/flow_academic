# Validación de respuestas del componente RAG

## 1. Objetivo

Verificar que el componente RAG recupera información relevante de las fuentes documentales de FlowAcademic y genera respuestas sustentadas mediante Gemini, manteniendo la trazabilidad de las afirmaciones técnicas y reconociendo las limitaciones de la documentación disponible.

## 2. Configuración de la ejecución

- Fecha: 30/11/2026.
- Modelo utilizado en las ejecuciones exitosas: Gemini 3.5 Flash.
- SDK: google-genai 3.6.1.
- Lenguaje: Python 3.14.10.
- Fuentes documentales: 3.
- Fragmentos temáticos: 8.
- Umbral de relevancia: 0.25.
- Coincidencias mínimas: 2.
- Máximo de fragmentos recuperados: 5.
- Commit de referencia del MVP: 7069449.
- Registro: `calidad_ia/evidencias/respuestas_rag.jsonl`.

## 3. Tabla de recuperación documental

| ID | Consulta | Fuentes recuperadas | Respuesta resumida | Comprobación |
|---|---|---|---|---|
| Q-01 | ¿Qué factores utiliza FlowAcademic para calcular el puntaje de prioridad y sus ponderaciones? | DOC-02-F02, DOC-01-F01, DOC-03-F02, DOC-02-F01, DOC-02-F04 | El algoritmo utiliza urgencia (40 %), importancia (25 %), dificultad (20 %) y rendimiento bajo (15 %). Los pesos son provisionales. | La fórmula, las ponderaciones y las limitaciones coinciden con los fragmentos citados. |
| Q-02 | ¿Qué condiciones, orden y puntajes debe comprobar la prueba automatizada CA-06? | DOC-03-F02, DOC-03-F03, DOC-02-F04, DOC-03-F01, DOC-02-F01 | La tarea B debe aparecer antes que A, con puntajes esperados de 0.797 y 0.448, respectivamente, y una tolerancia de 0.001. | Los datos iniciales, el orden, las posiciones y los puntajes coinciden con la especificación de la prueba. |
| Q-03 | ¿Qué algoritmo utiliza FlowAcademic para calcular la asistencia? | Ninguna | No se encontró evidencia documental suficiente para responder. | El sistema reconoce la ausencia de información y no realiza una llamada al modelo de lenguaje. |

## 4. Verificación de referencias

| Consulta | Referencias utilizadas | Referencias inválidas | Resultado |
|---|---|---|---|
| Q-01 | DOC-01-F01, DOC-02-F02, DOC-02-F04 | Ninguna | Cumple |
| Q-02 | DOC-02-F01, DOC-02-F04, DOC-03-F01, DOC-03-F02, DOC-03-F03 | Ninguna | Cumple |
| Q-03 | No aplica | No aplica | Cumple |

La validación automática comprueba que los identificadores citados correspondan a fragmentos recuperados. El contraste del contenido realizado con asistencia de IA no identificó contradicciones en las afirmaciones evaluadas. La revisión humana definitiva queda a cargo del equipo.

## 5. Diferencias entre fuentes

El dossier v2.0 describe un algoritmo que considera la fecha de entrega, dificultad, importancia, rendimiento y carga acumulada.

Sin embargo, el primer incremento funcional establece una fórmula de cuatro factores, sin incorporar explícitamente la carga acumulada.

La respuesta de Q-01 conserva esta diferencia y no incorpora un peso adicional que no esté documentado en la implementación.

## 6. Incidencias durante el desarrollo

Durante las primeras ejecuciones se registraron errores HTTP 429 y un error de servidor. También se identificaron problemas de disponibilidad al realizar las pruebas iniciales de conexión con los modelos de Gemini.

Como medida de manejo de fallos, se incorporaron reintentos limitados, modelos alternativos y configuración mediante variables de entorno.

Las dos consultas obligatorias pudieron ejecutarse posteriormente con Gemini 3.5 Flash. No se observó el uso efectivo de un modelo alternativo en las ejecuciones exitosas, por lo que el funcionamiento del fallback permanece pendiente de validación específica.

## 7. Limitaciones

- La recuperación léxica depende de los términos presentes en las fuentes y de las expansiones configuradas manualmente.
- Los puntajes de relevancia no representan probabilidades de veracidad.
- La validación automática de referencias no garantiza que cada afirmación esté correctamente fundamentada.
- La generación de respuestas depende de la disponibilidad del proveedor externo.
- La consulta Q-03 verifica la ausencia de respaldo documental en el componente RAG, pero no sustituye el escenario T-02 del agente integrado.
- La documentación de una prueba no constituye evidencia de su ejecución.

## 8. Conclusión

El componente RAG recuperó los fragmentos necesarios para responder las dos consultas obligatorias y generó respuestas con referencias a las fuentes del proyecto. También reconoció la ausencia de respaldo documental en una consulta fuera del alcance establecido.

Los resultados permiten acreditar el funcionamiento de la recuperación y generación documental para las consultas evaluadas, sin extender esta conclusión a funcionalidades o escenarios que todavía no fueron verificados.