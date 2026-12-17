import os
import logging

from pathlib import Path
from threading import Lock

import firebase_admin

from firebase_admin import credentials, auth
from dotenv import load_dotenv

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials


BASE_DIR = Path(__file__).resolve().parent.parent

load_dotenv(BASE_DIR / ".env")

logger = logging.getLogger(__name__)

security = HTTPBearer(auto_error=False)

firebase_lock = Lock()


def inicializar_firebase():

    with firebase_lock:

        try:
            return firebase_admin.get_app()

        except ValueError:

            ruta = os.getenv("FIREBASE_CREDENTIALS_PATH")

            if not ruta:
                raise RuntimeError(
                    "FIREBASE_CREDENTIALS_PATH no configurado"
                )

            archivo = BASE_DIR / ruta

            if not archivo.is_file():
                raise RuntimeError(
                    "No se encontraron las credenciales de Firebase"
                )

            credencial = credentials.Certificate(str(archivo))

            return firebase_admin.initialize_app(credencial)


def verificar_token(
        credenciales: HTTPAuthorizationCredentials | None = Depends(security),
) -> str:

    if credenciales is None:

        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token de autenticacion requerido",
            headers={"WWW-Authenticate": "Bearer"},
        )

    try:

        app = inicializar_firebase()

        token_decodificado = auth.verify_id_token(
            credenciales.credentials,
            app=app,
            check_revoked=True,
        )

        return token_decodificado["uid"]

    except (
            auth.InvalidIdTokenError,
            auth.ExpiredIdTokenError,
            auth.RevokedIdTokenError,
            auth.UserDisabledError,
            auth.UserNotFoundError,
    ):

        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token invalido o expirado",
            headers={"WWW-Authenticate": "Bearer"},
        )

    except Exception:

        logger.exception("Error al verificar autenticacion")

        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Servicio de autenticacion no disponible",
        )