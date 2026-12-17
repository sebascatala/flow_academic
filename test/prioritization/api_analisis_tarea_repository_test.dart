import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flow_academic/features/academic/domain/entities/analisis_tarea.dart';
import 'package:flow_academic/features/ prioritization/data/repositories/api_analisis_tarea_repository.dart';
import 'package:flow_academic/features/ prioritization/domain/exceptions/ia_exception.dart';
import 'package:flow_academic/features/ prioritization/domain/exceptions/rate_limit_exception.dart';

void main() {
  const baseUrl = 'http://localhost:8000';

  Map<String, dynamic> datosValidos() => {
    'complejidad': 4,
    'esfuerzo': 4,
    'tiempo_estimado_minutos': 240,
    'temas': [
      'API REST',
      'Autenticacion JWT',
    ],
    'requiere_investigacion': true,
    'requiere_practica': true,
    'justificacion': 'Requiere conocimientos de backend.',
  };

  ApiAnalisisTareaRepository crearRepositorio(
      MockClient cliente, {
        String? token = 'token-de-prueba',
      }) {
    addTearDown(cliente.close);

    return ApiAnalisisTareaRepository(
      baseUrl: baseUrl,
      obtenerToken: () async => token,
      clienteHttp: cliente,
    );
  }

  Future<AnalisisTarea> analizar(
      ApiAnalisisTareaRepository repositorio,
      ) {
    return repositorio.analizar(
      titulo: 'Desarrollo de API REST',
      descripcion: 'Implementar autenticacion JWT',
      materia: 'Ingenieria de Software',
    );
  }

  http.Response respuestaError(
      int statusCode,
      String codigo, {
        Map<String, String> headers = const {},
      }) {
    return http.Response(
      jsonEncode({
        'detail': {
          'codigo': codigo,
          'mensaje': 'Error simulado',
        },
      }),
      statusCode,
      headers: headers,
    );
  }

  group('ApiAnalisisTareaRepository', () {

    // RESPUESTAS CORRECTAS

    test('01 - Analisis correcto HTTP 200', () async {
      final cliente = MockClient((request) async {
        return http.Response(
          jsonEncode(datosValidos()),
          200,
        );
      });

      final resultado = await analizar(
        crearRepositorio(cliente),
      );

      expect(resultado, isA<AnalisisTarea>());
      expect(resultado.complejidad, 4);
      expect(resultado.esfuerzo, 4);
      expect(resultado.tiempoEstimadoMinutos, 240);
      expect(resultado.requiereInvestigacion, isTrue);
      expect(resultado.requierePractica, isTrue);
      expect(resultado.temas, [
        'API REST',
        'Autenticacion JWT',
      ]);
      expect(
        resultado.justificacion,
        'Requiere conocimientos de backend.',
      );
    });

    test('02 - Envia URL, metodo, headers y JSON correctos',
            () async {
          final cliente = MockClient((request) async {
            expect(
              request.url.toString(),
              '$baseUrl/analizar-tarea',
            );

            expect(request.method, 'POST');

            expect(
              request.headers['authorization'],
              'Bearer token-de-prueba',
            );

            expect(
              request.headers['content-type'],
              contains('application/json'),
            );

            final contenido = jsonDecode(request.body);

            expect(contenido['titulo'], 'Desarrollo de API REST');

            expect(
              contenido['descripcion'],
              'Implementar autenticacion JWT',
            );

            expect(
              contenido['materia'],
              'Ingenieria de Software',
            );

            return http.Response(
              jsonEncode(datosValidos()),
              200,
            );
          });

          await analizar(crearRepositorio(cliente));
        });

    // AUTENTICACION

    test('03 - Token nulo impide la solicitud HTTP', () async {
      int solicitudes = 0;

      final cliente = MockClient((request) async {
        solicitudes++;
        return http.Response('', 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente, token: null)),
        throwsA(isA<IAAutenticacionException>()),
      );

      expect(solicitudes, 0);
    });

    test('04 - Token vacio impide la solicitud HTTP', () async {
      int solicitudes = 0;

      final cliente = MockClient((request) async {
        solicitudes++;
        return http.Response('', 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente, token: '')),
        throwsA(isA<IAAutenticacionException>()),
      );

      expect(solicitudes, 0);
    });

    test('05 - HTTP 401 genera error de autenticacion', () async {
      final cliente = MockClient((request) async {
        return http.Response(
          '{"detail":"Token invalido"}',
          401,
        );
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IAAutenticacionException>()),
      );
    });

    // VALIDACION DE DATOS

    test('06 - HTTP 422 genera error de datos invalidos', () async {
      final cliente = MockClient((request) async {
        return http.Response(
          '{"detail":[]}',
          422,
        );
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IADatosInvalidosException>()),
      );
    });

    // RATE LIMIT

    test('07 - HTTP 429 interpreta Retry-After', () async {
      final cliente = MockClient((request) async {
        return respuestaError(
          429,
          'IA_RATE_LIMIT',
          headers: {'retry-after': '30'},
        );
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(
          isA<RateLimitException>().having(
                (e) => e.segundosEspera,
            'segundosEspera',
            30,
          ),
        ),
      );
    });

    test('08 - HTTP 429 sin Retry-After utiliza 60 segundos',
            () async {
          final cliente = MockClient((request) async {
            return respuestaError(429, 'IA_RATE_LIMIT');
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(
              isA<RateLimitException>().having(
                    (e) => e.segundosEspera,
                'segundosEspera',
                60,
              ),
            ),
          );
        });

    test('09 - Retry-After invalido utiliza 60 segundos', () async {
      final cliente = MockClient((request) async {
        return respuestaError(
          429,
          'IA_RATE_LIMIT',
          headers: {'retry-after': 'invalido'},
        );
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(
          isA<RateLimitException>().having(
                (e) => e.segundosEspera,
            'segundosEspera',
            60,
          ),
        ),
      );
    });

    test('10 - Retry-After negativo utiliza un segundo', () async {
      final cliente = MockClient((request) async {
        return respuestaError(
          429,
          'IA_RATE_LIMIT',
          headers: {'retry-after': '-10'},
        );
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(
          isA<RateLimitException>().having(
                (e) => e.segundosEspera,
            'segundosEspera',
            1,
          ),
        ),
      );
    });

    test('11 - Retry-After igual a cero utiliza un segundo',
            () async {
          final cliente = MockClient((request) async {
            return respuestaError(
              429,
              'IA_RATE_LIMIT',
              headers: {'retry-after': '0'},
            );
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(
              isA<RateLimitException>().having(
                    (e) => e.segundosEspera,
                'segundosEspera',
                1,
              ),
            ),
          );
        });

    // ERRORES DEL SERVICIO DE IA

    test('12 - HTTP 500 genera error de configuracion', () async {
      final cliente = MockClient((request) async {
        return respuestaError(500, 'IA_CONFIGURACION');
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IAConfiguracionException>()),
      );
    });

    test('13 - HTTP 502 genera error de respuesta invalida',
            () async {
          final cliente = MockClient((request) async {
            return respuestaError(502, 'IA_RESPUESTA_INVALIDA');
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(isA<IARespuestaInvalidaException>()),
          );
        });

    test('14 - HTTP 503 genera error de cuota agotada', () async {
      final cliente = MockClient((request) async {
        return respuestaError(503, 'IA_CUOTA_AGOTADA');
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IACuotaAgotadaException>()),
      );
    });

    test('15 - HTTP 503 genera error de servidor ocupado',
            () async {
          final cliente = MockClient((request) async {
            return respuestaError(
              503,
              'IA_SERVIDOR_OCUPADO',
              headers: {'retry-after': '10'},
            );
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(
              isA<IAServidorOcupadoException>().having(
                    (e) => e.segundosEspera,
                'segundosEspera',
                10,
              ),
            ),
          );
        });

    test('16 - Servidor ocupado sin Retry-After utiliza 5 segundos',
            () async {
          final cliente = MockClient((request) async {
            return respuestaError(503, 'IA_SERVIDOR_OCUPADO');
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(
              isA<IAServidorOcupadoException>().having(
                    (e) => e.segundosEspera,
                'segundosEspera',
                5,
              ),
            ),
          );
        });

    test('17 - HTTP 503 genera error de servicio no disponible',
            () async {
          final cliente = MockClient((request) async {
            return respuestaError(503, 'IA_NO_DISPONIBLE');
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(isA<IANoDisponibleException>()),
          );
        });

    test('18 - HTTP 504 genera error de timeout', () async {
      final cliente = MockClient((request) async {
        return respuestaError(504, 'IA_TIMEOUT');
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IATimeoutException>()),
      );
    });

    test('19 - Codigo HTTP desconocido genera error generico',
            () async {
          final cliente = MockClient((request) async {
            return http.Response('', 418);
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(isA<IADesconocidaException>()),
          );
        });

    test('20 - HTTP 500 sin codigo genera error generico',
            () async {
          final cliente = MockClient((request) async {
            return http.Response('Error interno', 500);
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(isA<IADesconocidaException>()),
          );
        });

    test('21 - HTTP 502 sin codigo genera error generico',
            () async {
          final cliente = MockClient((request) async {
            return http.Response('Bad Gateway', 502);
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(isA<IADesconocidaException>()),
          );
        });

    test('22 - HTTP 503 sin codigo genera error no disponible',
            () async {
          final cliente = MockClient((request) async {
            return http.Response('Service Unavailable', 503);
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(isA<IANoDisponibleException>()),
          );
        });

    // RESPUESTAS INVALIDAS

    test('23 - JSON invalido genera error de respuesta', () async {
      final cliente = MockClient((request) async {
        return http.Response('JSON invalido', 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IARespuestaInvalidaException>()),
      );
    });

    test('24 - Respuesta incompleta genera error', () async {
      final datos = datosValidos();
      datos.remove('esfuerzo');

      final cliente = MockClient((request) async {
        return http.Response(jsonEncode(datos), 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IARespuestaInvalidaException>()),
      );
    });

    test('25 - Complejidad fuera de rango genera error', () async {
      final datos = datosValidos();
      datos['complejidad'] = 8;

      final cliente = MockClient((request) async {
        return http.Response(jsonEncode(datos), 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IARespuestaInvalidaException>()),
      );
    });

    test('26 - Esfuerzo fuera de rango genera error', () async {
      final datos = datosValidos();
      datos['esfuerzo'] = 0;

      final cliente = MockClient((request) async {
        return http.Response(jsonEncode(datos), 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IARespuestaInvalidaException>()),
      );
    });

    test('27 - Tiempo estimado negativo genera error', () async {
      final datos = datosValidos();
      datos['tiempo_estimado_minutos'] = -60;

      final cliente = MockClient((request) async {
        return http.Response(jsonEncode(datos), 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IARespuestaInvalidaException>()),
      );
    });

    test('28 - Tipo de dato incorrecto genera error', () async {
      final datos = datosValidos();
      datos['requiere_practica'] = 'true';

      final cliente = MockClient((request) async {
        return http.Response(jsonEncode(datos), 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IARespuestaInvalidaException>()),
      );
    });

    test('29 - Respuesta vacia genera error', () async {
      final cliente = MockClient((request) async {
        return http.Response('', 200);
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IARespuestaInvalidaException>()),
      );
    });

    // ERRORES DE RED

    test('30 - Error de conexion genera IAConexionException',
            () async {
          final cliente = MockClient((request) async {
            throw http.ClientException(
              'Error de conexion simulado',
            );
          });

          await expectLater(
            analizar(crearRepositorio(cliente)),
            throwsA(isA<IAConexionException>()),
          );
        });

    test('31 - Timeout genera IATimeoutException', () async {
      final cliente = MockClient((request) async {
        throw TimeoutException(
          'Timeout simulado',
        );
      });

      await expectLater(
        analizar(crearRepositorio(cliente)),
        throwsA(isA<IATimeoutException>()),
      );
    });

    // CODIFICACION DE CARACTERES

    test('32 - Interpreta correctamente caracteres UTF-8',
            () async {
          final datos = datosValidos();

          datos['justificacion'] =
          'Requiere investigación, práctica y programación.';

          final cliente = MockClient((request) async {
            return http.Response.bytes(
              utf8.encode(jsonEncode(datos)),
              200,
              headers: {
                'content-type': 'application/json; charset=utf-8',
              },
            );
          });

          final resultado = await analizar(
            crearRepositorio(cliente),
          );

          expect(
            resultado.justificacion,
            'Requiere investigación, práctica y programación.',
          );
        });
  });
}