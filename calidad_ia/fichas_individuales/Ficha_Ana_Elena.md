# FICHA DE CONTRIBUCIÓN INDIVIDUAL

**Proyecto:** FlowAcademic  
**Trabajo:** Calidad y automatización del MVP con RAG, MCP y agentes de IA  
**Integrante:** Ana Elena La Ruta Rosas  
**Código:** 85241  
**Responsabilidad:** Recuperación documental RAG e integración con Gemini.

## 1. Aporte individual

Mi participación comenzó con la delimitación de la funcionalidad que sería evaluada, seleccionando el criterio de aceptación CA-06, correspondiente al ordenamiento de tareas según su prioridad académica. Preparé la estructura inicial del trabajo, configuré el entorno virtual de Python y ejecuté las siete pruebas unitarias del calculador de prioridades, registrando sus resultados en formato JSONL.

Posteriormente, implementé el recuperador documental mediante búsqueda léxica, organizando tres fuentes del proyecto en ocho fragmentos temáticos con identificadores únicos. Mejoré el mecanismo de recuperación mediante normalización, expansión de términos relacionados y un umbral mínimo de relevancia.

También desarrollé la integración del RAG con Gemini, incorporando la configuración mediante variables de entorno, la generación de respuestas con referencias documentales, la validación de identificadores y el manejo de errores del servicio externo.

## 2. Evidencias de la contribución

- Rama de trabajo: `calidad-rag`.
- Commit de referencia del MVP: `7069449`.
- Archivos: `rag.py`, `rag_respuesta.py` y `cliente_gemini.py`.
- Fuentes: `DOC-01_dossier.txt`, `DOC-02_incremento.txt` y `DOC-03_pruebas.txt`.
- Registros: `flutter_test.jsonl`, `consultas_rag.jsonl` y `respuestas_rag.jsonl`.
- Documentación del alcance, arquitectura y validación del RAG.

## 3. Decisión técnica

Decidí utilizar recuperación léxica con fragmentación temática en lugar de una base de datos vectorial, debido al tamaño reducido de la base documental. Esta decisión permitió mantener una implementación sencilla, reproducible y con referencias que pueden verificarse directamente.

## 4. Verificación realizada

Ejecuté dos consultas documentales sobre las ponderaciones del algoritmo y las condiciones del criterio CA-06. Ambas generaron respuestas mediante Gemini 3.5 Flash con referencias pertenecientes a los fragmentos recuperados. Una tercera consulta, relacionada con el cálculo de asistencia, permitió comprobar que el sistema reconoce la ausencia de respaldo documental sin consultar al modelo.

## 5. Limitaciones encontradas

La recuperación léxica puede asignar relevancia elevada a fragmentos que no responden completamente una consulta. También se presentaron errores de disponibilidad y restricciones de acceso a servicios externos, por lo que se incorporaron reintentos limitados y modelos alternativos.

## 6. Uso y validación de IA

Utilicé ChatGPT como apoyo para diseñar, implementar y depurar el recuperador documental. Las propuestas fueron contrastadas mediante ejecuciones locales, revisión de los fragmentos recuperados y análisis de las respuestas registradas. Gemini se utilizó como modelo de generación dentro de la prueba de concepto.