# Validación de la recuperación documental

## Objetivo

Comprobar que el recuperador léxico obtiene fragmentos relevantes sobre la funcionalidad de priorización académica de FlowAcademic y reconoce la ausencia de respaldo documental en una consulta ajena al alcance establecido.

## Configuración

- Fuentes documentales: 3.
- Fragmentos temáticos: 8.
- Método: recuperación léxica con expansión de términos relacionados.
- Umbral mínimo de relevancia: 0.25.
- Coincidencias mínimas: 2.
- Límite de recuperación: 5 fragmentos por consulta.
- Evidencia: `evidencias/consultas_rag.jsonl`.

## Resultados

| ID | Consulta | Resultado esperado | Resultado observado | Estado |
|---|---|---|---|---|
| Q-01 | ¿Qué factores utiliza FlowAcademic para calcular el puntaje de prioridad y sus ponderaciones? | Recuperar la fórmula y las definiciones de los cuatro factores. | Se recuperó DOC-02-F02 con puntaje 1.0, junto con otros cuatro fragmentos. | Cumple |
| Q-02 | ¿Qué condiciones, orden y puntajes debe comprobar la prueba automatizada CA-06? | Recuperar el criterio de aceptación, las condiciones de prueba y las comprobaciones esperadas. | Se recuperaron DOC-03-F02, DOC-03-F03, DOC-02-F04, DOC-03-F01 y DOC-02-F01. | Cumple |
| Q-03 | ¿Qué algoritmo utiliza FlowAcademic para calcular la asistencia? | Reconocer la ausencia de respaldo documental suficiente. | El recuperador informó que no encontró evidencia documental con relevancia suficiente. | Cumple |

## Observaciones

La fragmentación temática permitió conservar información relacionada dentro de una misma unidad documental, evitando separar la fórmula de priorización de las definiciones de sus factores.

En Q-01, el dossier y el informe del primer incremento obtuvieron el mismo puntaje de relevancia, aunque corresponden a etapas diferentes del proyecto. El informe del primer incremento describe cuatro factores implementados, mientras que el dossier incluye adicionalmente la carga acumulada como parte del diseño preliminar.

La puntuación de recuperación representa una medida heurística de coincidencia léxica y no una garantía de veracidad o suficiencia documental.

La consulta Q-03 permitió verificar preliminarmente el comportamiento ante ausencia de respaldo. No sustituye la ejecución del escenario T-02 con el agente integrado.

## Limitaciones

- La recuperación depende de coincidencias léxicas y expansiones definidas manualmente.
- Los umbrales utilizados son provisionales.
- Una relevancia elevada no garantiza que el fragmento responda completamente la consulta.
- La generación de respuestas sustentadas mediante un modelo de lenguaje está pendiente de integración.

## Verificación humana

Revisada y aprobada.