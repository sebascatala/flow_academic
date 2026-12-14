FlowAcademic API
Backend de FlowAcademic, una aplicación de organización y priorización de tareas académicas. La API proporciona análisis de tareas mediante inteligencia artificial y se integra con el frontend Flutter.
Información	Valor
Versión de la API	1.0.0
Lenguaje	Python 3.14.5 (entorno validado)
Framework	FastAPI
Modelo de IA	gemini-3.5-flash-lite
Alojamiento	Render
API pública	https://flowacademic-api.onrender.com
Pruebas del backend	125 aprobadas
1. Arquitectura
- FastAPI y Uvicorn: API REST y servidor ASGI.
- Pydantic: validación de solicitudes y respuestas.
- Firebase Admin SDK: verificación de tokens de Firebase Authentication.
- Google Gen AI SDK: integración con Gemini.
- httpx y httpx2: compatibilidad con excepciones de transporte HTTP.
- Pytest: pruebas automatizadas.
- Render: alojamiento del backend mediante HTTPS.
```mermaid
flowchart LR
    A[Flutter] -->|Token Firebase + datos de tarea| B[FastAPI]
    B --> C[Verificación Firebase]
    C --> D[Límites de solicitudes y concurrencia]
    D --> E[Servicio Gemini]
    E --> F[Validación Pydantic]
    F -->|Análisis JSON| A
    A --> G[Priorización híbrida]
    A --> H[Cloud Firestore]
```
Flutter envía una solicitud autenticada al backend. La API valida los datos y el token, aplica los límites de solicitudes y concurrencia y solicita el análisis a Gemini. El frontend utiliza el resultado como insumo para su algoritmo de priorización híbrida.

La gestión académica y la persistencia en Cloud Firestore corresponden al frontend. Esta API no expone endpoints CRUD de materias o tareas.
2. Estructura del proyecto
   backend/
   ├── credentials/                  # Credenciales locales no versionadas
   ├── schemas/
   │   └── tarea_schema.py           # Esquemas de solicitud y respuesta
   ├── security/
   │   ├── concurrency_limiter.py    # Control de concurrencia
   │   ├── firebase_auth.py          # Autenticación
   │   └── rate_limiter.py           # Límite de solicitudes
   ├── services/
   │   ├── gemini_service.py         # Integración con Gemini
   │   └── ia_exceptions.py          # Excepciones tipificadas
   ├── tests/                        # Pruebas automatizadas
   ├── main.py                       # Aplicación FastAPI
   ├── requirements.txt             # Dependencias
   ├── .env                         # Configuración privada no versionada
   ├── .env.example                 # Plantilla de configuración
   └── README.md
3. Instalación local
   Requisitos
- Python 3.14.5, versión utilizada en el entorno validado.
- Acceso a un proyecto Firebase autorizado.
- Credenciales de una cuenta de servicio de Firebase.
- Una API key válida de Gemini.
  Windows (PowerShell)
  Desde la raíz del repositorio:
  cd backend
  python -m venv .venv
  .\.venv\Scripts\Activate.ps1
  python -m pip install -r requirements.txt
  Si ya existe un entorno virtual funcional, no es necesario volver a crearlo. En cada nueva terminal, activarlo antes de ejecutar el backend.
  Linux o macOS
  cd backend
  python3 -m venv .venv
  source .venv/bin/activate
  python -m pip install -r requirements.txt
  Verificación del entorno
  python --version
  python -m pip check
4. Configuración
   Crear backend/.env a partir de .env.example y completar los valores privados.
   GEMINI_API_KEY=
   GEMINI_MODEL=gemini-3.5-flash-lite
   FIREBASE_CREDENTIALS_PATH=credentials/firebase-service-account.json
   Variable	Descripción
   GEMINI_API_KEY	Clave privada de acceso a Gemini API.
   GEMINI_MODEL	Modelo utilizado para generar el análisis académico.
   FIREBASE_CREDENTIALS_PATH	Ruta relativa al backend o absoluta del archivo de credenciales de Firebase.
   El modelo gemini-3.5-flash-lite fue validado mediante una consulta directa y pruebas funcionales de la aplicación. Su disponibilidad depende del proveedor y de la cuenta utilizada.

El backend utiliza un único modelo configurable. No existe actualmente un mecanismo automático de fallback entre modelos.
Credenciales de Firebase
En desarrollo local, colocar el archivo de cuenta de servicio autorizado en:
backend/credentials/firebase-service-account.json
Nunca publicar archivos .env, claves privadas, tokens ni archivos de cuentas de servicio. El .gitignore excluye las credenciales y los entornos virtuales locales. Si una credencial se expone, revocarla o rotarla y actualizar los entornos afectados.
5. Ejecución local
   Desde backend, con el entorno virtual activo:
   python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
   Recurso	URL
   API	http://localhost:8000
   Swagger UI	http://localhost:8000/docs
   ReDoc	http://localhost:8000/redoc
   OpenAPI	http://localhost:8000/openapi.json
   La opción --reload está destinada exclusivamente al desarrollo local. Utilizar Ctrl+C para detener el servidor.
6. Endpoints
   Método	Ruta	Autenticación	Descripción
   GET	/	No	Comprueba que la API responde.
   POST	/analizar-tarea	Token Firebase	Genera el análisis de una tarea académica.
   GET /
   Respuesta HTTP 200:
   {"mensaje": "FlowAcademic API funcionando"}
   Este endpoint comprueba la disponibilidad de FastAPI, no la disponibilidad de Gemini ni la autenticación de Firebase.
   POST /analizar-tarea
   Encabezados:
   Content-Type: application/json
   Authorization: Bearer <FIREBASE_ID_TOKEN>
   Ejemplo de solicitud:
   {
   "titulo": "Desarrollo de API REST",
   "descripcion": "Implementar autenticación JWT y pruebas unitarias.",
   "materia": "Ingeniería de Software"
   }
   Ejemplo ilustrativo de respuesta HTTP 200:
   {
   "complejidad": 4,
   "esfuerzo": 4,
   "tiempo_estimado_minutos": 180,
   "temas": ["API REST", "JWT", "Pruebas unitarias"],
   "requiere_investigacion": true,
   "requiere_practica": true,
   "justificacion": "La tarea requiere conocimientos de backend y autenticación."
   }
   Los valores del análisis son estimaciones generadas por IA y pueden variar. Consultar /docs para conocer los esquemas y restricciones vigentes de TareaRequest y AnalisisTarea.
7. Seguridad y resiliencia
- Verificación de tokens de Firebase, incluida la comprobación de revocación.
- Limitación de solicitudes por identificador de usuario antes de invocar Gemini.
- Control de concurrencia mediante semáforo.
- Validación de datos y respuestas con Pydantic.
- Manejo centralizado de excepciones del servicio de IA.
- Clasificación de errores de timeout y conexión de httpx y httpx2.
- Reintentos ante errores transitorios; no se reintentan errores permanentes de configuración o respuestas inválidas.
- CORS restringido a orígenes HTTP de localhost y 127.0.0.1, con puerto opcional. Credenciales CORS deshabilitadas y encabezado Retry-After expuesto.
- Registro de errores sin incluir deliberadamente tokens ni contenido de tareas en los mensajes de main.py.
  Límites y tiempos de espera
  Parámetro	Configuración base validada
  Solicitudes por usuario	10 cada 60 segundos
  Análisis simultáneos	3 por proceso
  Timeout de Gemini por intento	15 segundos
  Máximo de intentos	2
  Espera entre intentos	1 segundo
  Tiempo nominal acumulado de Gemini	31 segundos
  Timeout HTTP de Flutter	45 segundos
  Los 31 segundos son una estimación nominal, no un límite estricto de extremo a extremo. La autenticación, la red y el arranque en frío pueden aumentar el tiempo total. Verificar los valores efectivos en gemini_service.py y api_analisis_tarea_repository.dart antes de cambiar esta configuración.

Los limitadores mantienen su estado en memoria. No proporcionan límites globales entre múltiples procesos o réplicas y su estado se pierde al reiniciar el servicio.
8. Manejo de errores
   HTTP	Situación
   401	Token ausente, inválido, expirado o revocado; usuario no autorizado.
   422	Solicitud que no cumple el esquema.
   429	Límite de solicitudes por usuario alcanzado.
   500	Error de configuración del servicio de IA.
   502	Respuesta inválida de IA, error de IA no mapeado o error inesperado.
   503	IA no disponible, cuota agotada, concurrencia alcanzada o servicio de autenticación no disponible.
   504	Tiempo de espera del servicio de IA agotado.
   Los errores tipificados de IA contienen detail.codigo y detail.mensaje.
   Código	Descripción
   IA_CONFIGURACION	Configuración de IA inválida.
   IA_RESPUESTA_INVALIDA	Respuesta de IA que no cumple el esquema.
   IA_ERROR	Error de IA no clasificado.
   IA_NO_DISPONIBLE	Servicio de IA temporalmente no disponible.
   IA_CUOTA_AGOTADA	Cuota del proveedor agotada.
   IA_SERVIDOR_OCUPADO	Límite de concurrencia alcanzado.
   IA_TIMEOUT	Tiempo de espera agotado.
   El límite de solicitudes devuelve HTTP 429 con Retry-After. El límite de concurrencia devuelve HTTP 503, código IA_SERVIDOR_OCUPADO y Retry-After: 5.

Los errores de autenticación, validación y errores inesperados pueden utilizar una estructura detail diferente.
9. Pruebas automatizadas
   Desde backend, con el entorno virtual activo:
   python -m pytest -v
   Salida resumida:
   python -m pytest -q
   Pruebas específicas de compatibilidad con httpx2:
   python -m pytest tests/test_gemini_service.py -k httpx2 -v
   Últimos resultados reportados
   Suite	Pruebas aprobadas
   Backend	125
   Frontend Flutter (validación anterior)	127
   Total	252
   La última ejecución completa del backend registró 125 passed in 2.92s.

Las suites abarcan autenticación, esquemas, endpoints, servicio Gemini, reintentos, clasificación de excepciones, limitación de solicitudes y concurrencia, incluidas pruebas de integración internas del backend.

Las pruebas específicas de httpx2 verifican errores persistentes y recuperación después de fallos temporales de conexión y timeout.

No es necesario iniciar Uvicorn para ejecutar las pruebas automatizadas habituales. Las pruebas simuladas no garantizan la disponibilidad de servicios externos ni sustituyen las pruebas de integración de Flutter.
10. Despliegue en Render
    El backend está desplegado como servicio web en Render.
- API: https://flowacademic-api.onrender.com
- Swagger UI: https://flowacademic-api.onrender.com/docs
- ReDoc: https://flowacademic-api.onrender.com/redoc
  Configuración de referencia
  Parámetro	Valor
  Nombre del servicio	flowacademic-api
  Rama de despliegue	IA-Integration
  Root Directory	backend
  Runtime	Python
  Build Command	pip install -r requirements.txt
  Health Check Path	/
  Procesos Uvicorn	1
  Start Command:
  python -m uvicorn main:app --host 0.0.0.0 --port $PORT --workers 1
  No utilizar --reload en el despliegue remoto.
  Variables de entorno
  Configurar en la sección Environment de Render:
  PYTHON_VERSION=3.14.5
  GEMINI_API_KEY=<CLAVE_PRIVADA>
  GEMINI_MODEL=gemini-3.5-flash-lite
  FIREBASE_CREDENTIALS_PATH=/etc/secrets/firebase-service-account.json
  Agregar firebase-service-account.json mediante Secret Files, no mediante el repositorio. Render proporciona el archivo en /etc/secrets/.
  Actualización del servicio
1. Subir los cambios validados a la rama configurada.
2. Iniciar el despliegue del commit correspondiente, si no se realiza automáticamente.
3. Verificar que el servicio inicia correctamente.
4. Comprobar GET / y realizar una solicitud autenticada de análisis desde Flutter.
5. Revisar los logs de Render y confirmar una respuesta HTTP 200 del endpoint de análisis.
   Mantener un único proceso mientras los limitadores dependan de memoria local. Para escalar a múltiples procesos o instancias, evaluar un mecanismo de control distribuido.

El plan gratuito puede experimentar arranques en frío y retrasos en las primeras solicitudes.
11. Integración con Flutter
    Desde la raíz del proyecto Flutter:
    flutter pub get
    flutter devices
    Backend local: emulador Android
    flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000
    Sustituir emulator-5554 por el identificador real del dispositivo. 10.0.2.2 permite acceder al host desde el emulador estándar de Android.
    Backend local: Chrome
    flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
    Backend remoto: Render
    flutter run -d chrome --dart-define=API_BASE_URL=https://flowacademic-api.onrender.com
    Para utilizar el backend remoto no es necesario iniciar Uvicorn localmente. El navegador puede mostrar una dirección localhost correspondiente al frontend aunque la API se encuentre en Render.

El frontend obtiene el token de Firebase y lo adjunta a las solicitudes. Si el análisis de IA no está disponible, conserva la gestión de tareas y utiliza la priorización tradicional como alternativa.

Si Flutter Web se publica en un dominio externo, agregar explícitamente su origen a la configuración CORS del backend. No confundir el despliegue de la API con el alojamiento del frontend.
12. Solución de problemas
    Problema	Diagnóstico y acción
    python.exe no encuentra la ruta	Activar .venv y verificar python --version.
    HTTP 401	Revisar sesión y token de Firebase.
    HTTP 429	Respetar el tiempo indicado por Retry-After.
    HTTP 503 de autenticación	Revisar la ruta y disponibilidad de las credenciales Firebase.
    HTTP 503 IA_NO_DISPONIBLE	Revisar los logs y la disponibilidad del modelo de Gemini.
    HTTP 503 IA_SERVIDOR_OCUPADO	Esperar el intervalo indicado antes de reintentar.
    HTTP 504	Revisar latencia y timeouts del proveedor y del cliente.
    Primera solicitud remota lenta	Considerar el arranque en frío de Render.
    Error CORS	Verificar el origen del frontend y la configuración de FastAPI.
    Diagnóstico directo de Gemini
    Para aislar un fallo del proveedor sin utilizar Flutter, Firebase, FastAPI ni Render, ejecutar desde backend con .venv activo:
    python -c "import os; from dotenv import load_dotenv; from google import genai; load_dotenv(); c = genai.Client(api_key=os.environ['GEMINI_API_KEY']); print(c.models.generate_content(model=os.environ['GEMINI_MODEL'], contents='Responde solamente OK').text); c.close()"
    El comando no imprime la API key, aunque realiza una solicitud real al proveedor.

Durante la validación se identificó un HTTP 503 de gemini-3.5-flash cuyo mensaje indicaba alta demanda del modelo. La consulta directa reprodujo el error fuera de FlowAcademic. El cambio a gemini-3.5-flash-lite permitió recuperar el funcionamiento del análisis.

Si vuelve a ocurrir una saturación, comprobar primero el proveedor y la disponibilidad de un modelo alternativo. Cambiar GEMINI_MODEL solo después de verificar que el modelo funciona con el esquema de análisis. Reiniciar el backend local o actualizar el entorno de Render según corresponda.
13. Estado actual y limitaciones
- API implementada para el alcance del MVP.
- Backend desplegado en Render y análisis funcional reportado en local y remoto.
- 125 pruebas automatizadas del backend aprobadas.
- Integración con Gemini Flash Lite, autenticación Firebase y priorización híbrida operativas en las pruebas funcionales reportadas.
- Gestión de errores, reintentos y limitadores implementados.
- Dependencia de la disponibilidad, latencia y cuota de Gemini.
- Limitadores en memoria, sin coordinación distribuida.
- Sin fallback automático entre modelos.
- Pruebas de integración completas de Flutter pendientes.
  Los resultados corresponden a las validaciones reportadas durante el desarrollo y no constituyen una garantía de disponibilidad continua del servicio externo.