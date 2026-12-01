# Ficha de alcance – FlowAcademic

**Proyecto:** Calidad y automatización del MVP mediante RAG, MCP y agentes de IA.

**Funcionalidad seleccionada:** Ordenamiento automático de tareas académicas según su prioridad.

## Contexto

FlowAcademic es una aplicación móvil desarrollada con Flutter y Firebase que permite registrar materias y tareas académicas y organizarlas mediante un algoritmo determinista de priorización.

La prueba de concepto busca verificar el comportamiento de este algoritmo mediante un asistente que recupere documentación existente y consulte resultados de pruebas automatizadas a través del protocolo MCP.

## Requisito funcional

El sistema debe ordenar las tareas académicas pendientes de mayor a menor prioridad, considerando la urgencia, importancia, dificultad y rendimiento del estudiante en la materia.

## Regla de negocio

El puntaje de prioridad se obtiene mediante una suma ponderada de cuatro factores normalizados:

P = 0,40U + 0,25I + 0,20D + 0,15R

Donde U representa la urgencia, I la importancia, D la dificultad y R el rendimiento bajo en la materia.

En caso de empate, se prioriza la tarea con fecha de entrega más cercana y, posteriormente, se utiliza el título como criterio de desempate.

## Criterio de aceptación CA-06

Dadas una tarea A de Historia, con vencimiento en dos días, dificultad 1, importancia 1 y promedio de 90, y una tarea B de Cálculo II, con vencimiento en cinco días, dificultad 5, importancia 5 y promedio de 40, cuando se muestra la lista de prioridades, entonces la tarea B debe aparecer antes que la tarea A.

## Línea base

- Repositorio: https://github.com/sebascatala/flow_academic
- Commit de referencia: `7069449`.
- Funcionalidad existente: calculador de prioridades implementado en Dart.
- Evidencia inicial: siete pruebas unitarias ejecutadas satisfactoriamente.

## Alcance y restricciones

La verificación se limita al criterio CA-06. Se utilizarán documentos existentes y registros de pruebas locales, sin modificar la lógica de negocio, acceder a datos personales, escribir en Firebase ni realizar despliegues.

El cumplimiento del criterio no implica que las ponderaciones hayan sido validadas con estudiantes ni que el MVP completo esté libre de defectos.