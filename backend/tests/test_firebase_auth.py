
import pytest

from unittest.mock import patch, MagicMock

from fastapi import HTTPException
from fastapi.security import HTTPAuthorizationCredentials

from firebase_admin import auth

from security.firebase_auth import (
    inicializar_firebase,
    verificar_token,
)


@pytest.fixture
def credenciales_validas():
    return HTTPAuthorizationCredentials(
        scheme="Bearer",
        credentials="token-firebase-prueba",
    )


# PRUEBAS DE VERIFICACION DE TOKENS


def test_sin_token():
    with pytest.raises(HTTPException) as error:
        verificar_token(None)

    assert error.value.status_code == 401

    assert error.value.detail == (
        "Token de autenticacion requerido"
    )

    assert error.value.headers == {
        "WWW-Authenticate": "Bearer"
    }


def test_token_valido(credenciales_validas):
    app_simulada = MagicMock()

    with patch(
            "security.firebase_auth.inicializar_firebase",
            return_value=app_simulada,
    ), patch(
        "security.firebase_auth.auth.verify_id_token"
    ) as mock:

        mock.return_value = {
            "uid": "usuario-prueba-123"
        }

        uid = verificar_token(credenciales_validas)

        assert uid == "usuario-prueba-123"

        mock.assert_called_once_with(
            "token-firebase-prueba",
            app=app_simulada,
            check_revoked=True,
        )


@pytest.mark.parametrize(
    "tipo_error",
    [
        auth.InvalidIdTokenError,
        auth.ExpiredIdTokenError,
        auth.RevokedIdTokenError,
        auth.UserDisabledError,
        auth.UserNotFoundError,
    ],
)
def test_token_o_usuario_invalido(
        tipo_error,
        credenciales_validas,
):
    with patch(
            "security.firebase_auth.inicializar_firebase"
    ), patch(
        "security.firebase_auth.auth.verify_id_token"
    ) as mock:
        if tipo_error is auth.ExpiredIdTokenError:
            mock.side_effect = tipo_error(
                "Token expirado",
                cause=None,
            )
        else:
            mock.side_effect = tipo_error(
                "Error simulado de autenticacion"
            )

        with pytest.raises(HTTPException) as error:
            verificar_token(credenciales_validas)

        assert error.value.status_code == 401

        assert error.value.detail == (
            "Token invalido o expirado"
        )

        assert error.value.headers == {
            "WWW-Authenticate": "Bearer"
        }


def test_error_inesperado_firebase(credenciales_validas):
    with patch(
            "security.firebase_auth.inicializar_firebase"
    ), patch(
        "security.firebase_auth.auth.verify_id_token"
    ) as mock:

        mock.side_effect = RuntimeError(
            "Error interno simulado"
        )

        with pytest.raises(HTTPException) as error:
            verificar_token(credenciales_validas)

        assert error.value.status_code == 503

        assert error.value.detail == (
            "Servicio de autenticacion no disponible"
        )


def test_error_inicializacion(credenciales_validas):
    with patch(
            "security.firebase_auth.inicializar_firebase"
    ) as inicializar, patch(
        "security.firebase_auth.auth.verify_id_token"
    ) as verificar:

        inicializar.side_effect = RuntimeError(
            "No se pudo inicializar Firebase"
        )

        with pytest.raises(HTTPException) as error:
            verificar_token(credenciales_validas)

        assert error.value.status_code == 503

        verificar.assert_not_called()


# PRUEBAS DE INICIALIZACION DE FIREBASE


def test_firebase_ya_inicializado():
    app_simulada = MagicMock()

    with patch(
            "security.firebase_auth.firebase_admin.get_app",
            return_value=app_simulada,
    ), patch(
        "security.firebase_auth.firebase_admin.initialize_app"
    ) as inicializar:

        resultado = inicializar_firebase()

        assert resultado is app_simulada

        inicializar.assert_not_called()


def test_credenciales_no_configuradas(monkeypatch):
    monkeypatch.delenv(
        "FIREBASE_CREDENTIALS_PATH",
        raising=False,
    )

    with patch(
            "security.firebase_auth.firebase_admin.get_app",
            side_effect=ValueError("Firebase no inicializado"),
    ):
        with pytest.raises(
                RuntimeError,
                match="FIREBASE_CREDENTIALS_PATH no configurado",
        ):
            inicializar_firebase()


def test_archivo_credenciales_inexistente(
        monkeypatch,
        tmp_path,
):
    archivo = tmp_path / "inexistente.json"

    monkeypatch.setenv(
        "FIREBASE_CREDENTIALS_PATH",
        str(archivo),
    )

    with patch(
            "security.firebase_auth.firebase_admin.get_app",
            side_effect=ValueError("Firebase no inicializado"),
    ):
        with pytest.raises(
                RuntimeError,
                match="No se encontraron las credenciales de Firebase",
        ):
            inicializar_firebase()


def test_inicializar_firebase_correctamente(
        monkeypatch,
        tmp_path,
):
    archivo = tmp_path / "credenciales-prueba.json"

    archivo.write_text("{}", encoding="utf-8")

    monkeypatch.setenv(
        "FIREBASE_CREDENTIALS_PATH",
        str(archivo),
    )

    credencial_simulada = MagicMock()
    app_simulada = MagicMock()

    with patch(
            "security.firebase_auth.firebase_admin.get_app",
            side_effect=ValueError("Firebase no inicializado"),
    ), patch(
        "security.firebase_auth.credentials.Certificate",
        return_value=credencial_simulada,
    ) as certificado, patch(
        "security.firebase_auth.firebase_admin.initialize_app",
        return_value=app_simulada,
    ) as inicializar:

        resultado = inicializar_firebase()

        assert resultado is app_simulada

        certificado.assert_called_once_with(str(archivo))

        inicializar.assert_called_once_with(
            credencial_simulada
        )
