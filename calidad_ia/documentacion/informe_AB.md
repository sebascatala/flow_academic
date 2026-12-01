# A. Contexto, requisito y alcance

FlowAcademic es una aplicación móvil desarrollada con Flutter y Firebase que permite organizar actividades académicas mediante un algoritmo de priorización. Para el trabajo integrador se seleccionó el criterio de aceptación CA-06, relacionado con el ordenamiento automático de tareas pendientes.

El algoritmo calcula la prioridad mediante una suma ponderada de cuatro factores: urgencia (40 %), importancia (25 %), dificultad (20 %) y rendimiento académico bajo (15 %).

El criterio CA-06 establece que una tarea de mayor dificultad e importancia, correspondiente a una materia con bajo rendimiento académico, puede obtener una prioridad superior a otra con una fecha de entrega más cercana.

Se tomó como referencia el commit 7069449 del repositorio de FlowAcademic. En la ejecución inicial de las pruebas unitarias del calculador de prioridades se obtuvieron siete resultados satisfactorios.

La arquitectura propuesta separa el recuperador documental RAG, el agente de IA, el cliente y servidor MCP, y los registros de pruebas del MVP. Esta separación permite verificar la funcionalidad existente sin modificar la lógica de negocio ni acceder a sistemas de producción.

*Insertar figura de arquitectura.*

# B. Recuperación documental mediante RAG

Se implementó un componente RAG en Python que utiliza recuperación léxica y generación de respuestas mediante Gemini 3.5 Flash. La base documental está conformada por tres fuentes del proyecto: el dossier final v2.0, el informe del primer incremento funcional y la especificación de la prueba automatizada CA-06.

Las fuentes se organizaron en ocho fragmentos temáticos con identificadores únicos y metadatos de procedencia. El recuperador normaliza los términos de búsqueda, aplica expansiones léxicas y calcula un puntaje de relevancia. Se estableció un umbral mínimo de 0.25, dos coincidencias como mínimo y un límite de cinco fragmentos recuperados.

Los fragmentos seleccionados se proporcionan al modelo de lenguaje junto con la consulta. La respuesta generada debe utilizar referencias documentales existentes y reconocer las limitaciones de la información disponible.

El 30 de noviembre de 2026 se ejecutaron las dos consultas obligatorias. La primera recuperó la fórmula de priorización y sus ponderaciones. La segunda permitió identificar las condiciones, el orden y los puntajes esperados de CA-06. Ambas respuestas utilizaron referencias presentes en los fragmentos recuperados.

Adicionalmente, se ejecutó una consulta sobre el cálculo de asistencia, funcionalidad que no se encuentra respaldada por la base documental. El sistema reconoció la falta de información y evitó realizar una llamada al modelo.

Durante el desarrollo se presentaron errores de disponibilidad y límites de acceso a servicios externos. Para manejar estas situaciones se incorporó una configuración de modelos alternativos y reintentos limitados.

Los registros completos se encuentran en `consultas_rag.jsonl` y `respuestas_rag.jsonl`. El alcance de la validación se limita a las consultas ejecutadas y no implica que el criterio CA-06 haya sido aprobado en una ejecución de Flutter sin consultar la evidencia correspondiente mediante MCP.