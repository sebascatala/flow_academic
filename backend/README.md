FlowAcademic API
Backend de FlowAcademic, una aplicación de organización y priorización de tareas académicas. La API proporciona análisis de tareas mediante inteligencia artificial y se integra con el frontend Flutter.

Versión de la API: 1.0.0
Arquitectura
- FastAPI y Uvicorn: API REST y servidor ASGI.
- Pydantic: validación de solicitudes y respuestas.
- Firebase Admin SDK: verificación de tokens de Firebase Authentication.
- Google Gen AI SDK: integración con Gemini.
- Pytest: pruebas automatizadas.
  
Flutter envía una solicitud autenticada al backend. La API verifica el token, aplica los límites de solicitudes y concurrencia, valida los datos y solicita el análisis a Gemini. El frontend utiliza el resultado como insumo para su algoritmo de priorización híbrida. La gestión académica y la persistencia en Cloud Firestore corresponden al frontend; esta API no expone endpoints CRUD de materias o tareas.
Estructura del proyecto

  backend/
  ├── credentials/           # Credenciales locales (no versionadas)
  ├── schemas/
  │   └── tarea_schema.py    # Modelos de solicitud y respuesta
  ├── security/
  │   ├── concurrency_limiter.py
  │   ├── firebase_auth.py
  │   └── rate_limiter.py
  ├── services/
  │   ├── gemini_service.py
  │   └── ia_exceptions.py
  ├── tests/
  ├── cliente_gemini.py
  ├── main.py
  ├── requirements.txt
  ├── .env                   # Configuración privada
  ├── .env.example           # Plantilla recomendada
  └── README.md
  
Instalación local
n Requisitos: Python compatible con las dependencias de requirements.txt, acceso a un proyecto Firebase y una clave válida de Gemini API. La versión exacta de Python debe comprobarse en el entorno de desarrollo con python --version.

Desde la raíz del repositorio, en PowerShell:
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
Si ya existe un entorno virtual funcional, basta con activarlo e instalar las dependencias necesarias.

En Linux o macOS:
cd backend
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
Configuración
Crear un archivo .env dentro de backend a partir de la plantilla siguiente:
GEMINI_API_KEY=
GEMINI_MODEL=gemini-3.5-flash
GEMINI_FALLBACK_MODELS=gemini-3.5-flash-lite,gemini-3.1-flash-lite
Variable	Descripción
GEMINI_API_KEY	Clave privada de acceso a Gemini API.
GEMINI_MODEL	Modelo principal configurado.
GEMINI_FALLBACK_MODELS	Lista de modelos alternativos separados por comas.


Los identificadores anteriores corresponden a la configuración proporcionada; su disponibilidad debe verificarse en la cuenta de Gemini utilizada.

Para Firebase, utilizar las credenciales del proyecto autorizado. La estructura local contiene credentials/firebase-service-account.json. La ruta efectiva y el mecanismo de inicialización deben coincidir con security/firebase_auth.py.

Nunca publicar el archivo .env, claves privadas, tokens de usuarios ni archivos de cuentas de servicio. El .gitignore de la raíz excluye estos archivos y los entornos virtuales locales.
Ejecución
Con el entorno virtual activo y desde backend:
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
- API local: http://localhost:8000
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc
- OpenAPI: http://localhost:8000/openapi.json
  La opción --reload está destinada al desarrollo local.
  Endpoints
  Método	Ruta	Autenticación	Descripción
  GET	/	No	Comprueba que la API responde.
  POST	/analizar-tarea	Token Firebase	Genera un análisis de una tarea académica.


GET /
Respuesta HTTP 200:
{"mensaje": "FlowAcademic API funcionando"}
POST /analizar-tarea
Enviar el token de identificación de Firebase mediante el encabezado Authorization: Bearer <TOKEN> y un cuerpo JSON conforme al modelo TareaRequest.

La respuesta exitosa utiliza el modelo AnalisisTarea. El análisis contempla complejidad, esfuerzo, tiempo estimado, temas relacionados, necesidad de investigación o práctica y justificación. Consultar /docs para los nombres exactos de campos, tipos, restricciones y ejemplos generados a partir de los esquemas reales.
Seguridad y resiliencia
- Verificación del token mediante la dependencia verificar_token.
- Limitación de solicitudes por identificador de usuario antes de invocar Gemini.
- Control de concurrencia para evitar saturar el servicio de análisis.
- Validación de datos mediante los esquemas Pydantic.
- Manejo centralizado de excepciones del servicio de IA.
- Registro de errores sin incluir el contenido de las tareas ni los tokens en los mensajes de main.py.
- CORS restringido a orígenes HTTP de localhost y 127.0.0.1, con puerto opcional; credenciales CORS deshabilitadas y encabezado Retry-After expuesto.
La configuración de desarrollo reportada contempla hasta tres análisis simultáneos, timeout de 15 segundos y hasta dos intentos ante errores transitorios. Consultar los módulos de seguridad y servicio para verificar los valores efectivos antes de desplegar.

Manejo de errores

  HTTP	Situación
  401	Fallo de autenticación (según el módulo de autenticación).
  422	Solicitud que no cumple el esquema.
  429	Límite de solicitudes alcanzado (según el limitador).
  500	Error de configuración del servicio de IA.
  502	Respuesta inválida de IA, error de IA no mapeado o error inesperado.
  503	Servicio de IA no disponible, cuota agotada o límite de concurrencia alcanzado.
  504	Tiempo de espera del servicio de IA agotado.


Los errores tipificados de IA contienen detail.codigo y detail.mensaje. Cuando se alcanza el límite de concurrencia, la API devuelve HTTP 503 con el código IA_SERVIDOR_OCUPADO y el encabezado Retry-After: 5. Los errores inesperados devuelven un mensaje genérico.
Pruebas automatizadas
Desde backend, con el entorno virtual activo:
python -m pytest -v
Para una salida resumida:
python -m pytest -q
La última ejecución exitosa reportada registró 121 pruebas aprobadas. Las suites abarcan autenticación, esquemas, endpoints, servicio Gemini, limitación de solicitudes y concurrencia, incluidas pruebas de integración internas del backend. No es necesario iniciar Uvicorn para ejecutar las pruebas automatizadas habituales. Este resultado no equivale a una validación integral con servicios externos reales ni a las pruebas de integración de Flutter.
Integración con Flutter
Con el backend iniciado, desde la raíz del proyecto Flutter:
flutter pub get
flutter devices
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000
Sustituir emulator-5554 por el identificador real del dispositivo. 10.0.2.2 permite acceder al host desde el emulador estándar de Android. Para ejecución local en el navegador o escritorio, utilizar http://localhost:8000 cuando corresponda.

El frontend obtiene el token de Firebase y lo adjunta a las solicitudes de análisis. Si el análisis no está disponible, la aplicación conserva la gestión de tareas y utiliza la priorización tradicional como alternativa.
Preparación para despliegue
El despliegue en la nube está pendiente. Antes de publicar la API:
- Verificar la versión de Python y la instalación limpia de las dependencias.
- Configurar secretos mediante el mecanismo seguro de la plataforma de alojamiento.
- Adaptar la inicialización de Firebase a las credenciales disponibles en el servidor.
- Utilizar HTTPS y configurar los orígenes CORS autorizados si se utiliza Flutter Web.
- Ejecutar Uvicorn sin --reload y con el puerto asignado por la plataforma.
- Revisar el alcance de los limitadores antes de utilizar múltiples procesos o réplicas; si son locales al proceso, no proporcionan límites globales.
- Verificar autenticación, análisis de tareas, errores y conectividad desde Flutter con la URL pública.
  
Estado actual
  API implementada para el alcance del MVP, con pruebas automatizadas del backend aprobadas en la última ejecución reportada. La validación del entorno desplegado y las pruebas integrales de la aplicación permanecen pendientes.