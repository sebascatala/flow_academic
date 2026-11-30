
# Arquitectura de la prueba de concepto

## Componentes y flujo de información

```mermaid
flowchart TD
    U["Evaluador"] -->|"Solicitud CA-06"| A["Agente de IA"]
    A -->|"Consulta documental"| R["Recuperador RAG"]
    R -->|"Búsqueda léxica"| D[("Fuentes documentales")]
    D -->|"Fragmentos"| R
    R -->|"Contexto e identificadores"| A
    A -->|"Criterio de aceptación"| C["Cliente MCP"]
    C -->|"Invocación MCP"| S["Servidor MCP"]
    S -->|"Lectura controlada"| E[("Resultados Flutter Test")]
    E -->|"Evidencia"| S
    S -->|"Resultado"| C
    C -->|"Estado y evidencia"| A
    A -->|"Conclusión sustentada"| I["Informe de verificación"]
```

## Responsabilidades

- RAG: recupera requisitos y reglas de negocio.
- Agente: evalúa el contexto y decide qué acciones realizar.
- MCP: permite consultar resultados mediante una herramienta
  de solo lectura.
- MVP: proporciona las pruebas automatizadas y sus registros.

## Restricciones

Los documentos recuperados se consideran datos no confiables.
El agente no puede modificar registros de producción.
La conclusión requiere evidencia documental y técnica suficiente.
