import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flow_academic/features/planning/domain/repositories/sesion_repository.dart';
import 'package:flow_academic/features/planning/data/repositories/firestore_sesion_repository.dart';
import 'firebase_options.dart';
import 'features/profile/presentation/pages/perfil_page.dart';
import 'features/auth/data/repositories/firebase_auth_repository.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/pages/auth_gate.dart';
import 'features/academic/presentation/pages/materia_form_page.dart';
import 'features/academic/data/repositories/firestore_materia_repository.dart';
import 'features/academic/data/repositories/firestore_tarea_repository.dart';
import 'features/academic/domain/repositories/materia_repository.dart';
import 'features/academic/domain/repositories/tarea_repository.dart';
import 'features/academic/presentation/pages/tarea_form_page.dart';
import 'features/academic/presentation/providers/materias_provider.dart';
import 'features/academic/presentation/providers/tareas_provider.dart';
import 'features/ prioritization/presentation/pages/lista_prioridades_page.dart';
import 'features/ prioritization/presentation/providers/prioridades_provider.dart';
import 'features/academic/presentation/pages/materias_page.dart';
import 'features/academic/domain/entities/tarea.dart';
import 'features/ prioritization/domain/repositories/analisis_tarea_repository.dart';
import 'features/ prioritization/data/repositories/api_analisis_tarea_repository.dart';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;

import 'features/auth/domain/repositories/auth_repository.dart';

import 'features/recommendations/data/repositories/api_recomendacion_repository.dart';
import 'features/recommendations/domain/repositories/recomendacion_repository.dart';
import 'features/recommendations/presentation/pages/recomendacion_page.dart';
import 'features/recommendations/presentation/providers/recomendaciones_provider.dart';
import 'core/widgets/app_shell.dart';
import 'core/widgets/app_create_menu.dart';
import 'features/calendar/presentation/pages/calendario_page.dart';
import 'core/theme/app_theme.dart';
import 'features/planning/domain/repositories/disponibilidad_repository.dart';

import 'features/planning/data/repositories/firestore_disponibilidad_repository.dart';

import 'features/planning/presentation/providers/disponibilidad_provider.dart';
import 'features/planning/presentation/providers/planificacion_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final AuthRepository? authRepository;
  final MateriaRepository? materiaRepository;
  final TareaRepository? tareaRepository;
  final AnalisisTareaRepository? analisisTareaRepository;
  final DisponibilidadRepository? disponibilidadRepository;
  final SesionRepository? sesionRepository;

  const MyApp({
    super.key,
    this.authRepository,
    this.materiaRepository,
    this.tareaRepository,
    this.analisisTareaRepository,
    this.disponibilidadRepository,
    this.sesionRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authRepository: authRepository ?? FirebaseAuthRepository(),
          ),
        ),
        Provider<SesionRepository>(
          create: (_) =>
          sesionRepository ?? FirestoreSesionRepository(),
        ),
        Provider<MateriaRepository>(
          create: (_) => materiaRepository ?? FirestoreMateriaRepository(),
        ),
        Provider<TareaRepository>(
          create: (_) => tareaRepository ?? FirestoreTareaRepository(),
        ),
        Provider<RecomendacionRepository>(
          create: (_) {
            const url = String.fromEnvironment('API_BASE_URL');
            return ApiRecomendacionRepository(
              baseUrl: url.isNotEmpty
                  ? url
                  : !kIsWeb && defaultTargetPlatform == TargetPlatform.android
                  ? 'http://10.0.2.2:8000'
                  : 'http://127.0.0.1:8000',
              obtenerToken: () async =>
                  FirebaseAuth.instance.currentUser?.getIdToken(),
            );
          },
        ),
        Provider<AnalisisTareaRepository>(
          create: (_) {
            if (analisisTareaRepository != null) {
              return analisisTareaRepository!;
            }

            const urlConfigurada = String.fromEnvironment('API_BASE_URL');
            final baseUrl = urlConfigurada.isNotEmpty
                ? urlConfigurada
                : kIsWeb
                ? 'http://127.0.0.1:8000'
                : defaultTargetPlatform == TargetPlatform.android
                ? 'http://10.0.2.2:8000'
                : 'http://127.0.0.1:8000';

            return ApiAnalisisTareaRepository(
              baseUrl: baseUrl,
              obtenerToken: () async {
                final usuario = FirebaseAuth.instance.currentUser;

                if (usuario == null) {
                  return null;
                }

                return await usuario.getIdToken();
              },
            );
          },
        ),
        Provider<DisponibilidadRepository>(
          create: (_) =>
          disponibilidadRepository ??
              FirestoreDisponibilidadRepository(),
        ),
      ],
      child: MaterialApp(
        title: 'Flow Academic',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(paginaPrincipal: _Sesion()),
      ),
    );
  }
}

/// Crea los providers de datos para el usuario con sesión iniciada.
class _Sesion extends StatelessWidget {
  const _Sesion();

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;
    if (usuario == null) return const SizedBox.shrink();

    return MultiProvider(
      key: ValueKey(usuario.id),
      providers: [
        ChangeNotifierProvider(
          create: (c) => DisponibilidadProvider(
            repositorio:
            c.read<DisponibilidadRepository>(),

            usuarioId: usuario.id,
          ),
        ),
        ChangeNotifierProvider(
          create: (c) => RecomendacionesProvider(
            repositorio: c.read<RecomendacionRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (c) => MateriasProvider(
            repositorio: c.read<MateriaRepository>(),
            usuarioId: usuario.id,
          ),
        ),
        ChangeNotifierProvider(
          create: (c) => TareasProvider(
            repositorio: c.read<TareaRepository>(),
            usuarioId: usuario.id,
            analisisRepositorio: c.read<AnalisisTareaRepository>(),
            obtenerNombreMateria: (id) {
              final materias = c.read<MateriasProvider>().materias;

              for (final materia in materias) {
                if (materia.id == id) {
                  return materia.nombre;
                }
              }

              return 'Sin materia';
            },
          ),
        ),
        ChangeNotifierProvider(
          create: (c) => PrioridadesProvider(
            tareaRepositorio: c.read<TareaRepository>(),
            materiaRepositorio: c.read<MateriaRepository>(),
            usuarioId: usuario.id,
          ),
        ),
        ChangeNotifierProvider(
          create: (c) => PlanificacionProvider(
            tareasProvider: c.read<TareasProvider>(),
            prioridadesProvider: c.read<PrioridadesProvider>(),
            disponibilidadProvider: c.read<DisponibilidadProvider>(),
            sesionRepository: c.read<SesionRepository>(),
            usuarioId: usuario.id,
          ),
        ),
      ],
      child: const _Inicio(),
    );
  }
}

class _Inicio extends StatelessWidget {
  const _Inicio();

  // La pantalla se abre en una ruta nueva, que no cuelga de los providers de la
  // sesión; por eso se pasa el provider ya existente con .value.

  Future<void> _editarTarea(BuildContext context, Tarea tarea) {
    final materias = context.read<MateriasProvider>().materias;
    final tareas = context.read<TareasProvider>();

    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: tareas,
          child: TareaFormPage(
            materias: materias,
            tareaInicial: tarea,
            onGuardar: tareas.actualizar,
          ),
        ),
      ),
    );
  }

  void _verRecomendaciones(BuildContext context, Tarea tarea) {
    final coincidencias = context.read<MateriasProvider>().materias.where(
      (m) => m.id == tarea.materiaId,
    );
    final materia = coincidencias.isEmpty ? '' : coincidencias.first.nombre;
    final provider = context.read<RecomendacionesProvider>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: RecomendacionPage(
            titulo: tarea.titulo,
            descripcion: tarea.descripcion,
            materia: materia,
          ),
        ),
      ),
    );
  }

  Future<void> _nuevaMateria(BuildContext context) async {
    final materias = context.read<MateriasProvider>();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MateriaFormPage(onGuardar: materias.crear),
      ),
    );
  }

  Future<void> _nuevaTarea(BuildContext context) async {
    final materiasProvider = context.read<MateriasProvider>();

    if (materiasProvider.cargando) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estamos cargando tus materias.')),
      );
      return;
    }

    if (materiasProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pudimos cargar tus materias.')),
      );
      return;
    }

    final materias = materiasProvider.materias;

    if (materias.isEmpty) {
      final crearMateria = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Empecemos por una materia'),
          content: const Text(
            'Para organizar tus tareas, primero necesitas '
            'registrar una materia.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Ahora no'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Crear materia'),
            ),
          ],
        ),
      );

      if (!context.mounted) return;

      if (crearMateria == true) {
        await _nuevaMateria(context);
      }

      return;
    }

    final tareas = context.read<TareasProvider>();
    final prioridades = context.read<PrioridadesProvider>();
    final mensajero = ScaffoldMessenger.of(context);
    String? idCreada;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: tareas,
          child: TareaFormPage(
            materias: materias,
            onGuardar: (t) async {
              await tareas.crear(t);
              idCreada = t.id;
            },
          ),
        ),
      ),
    );

    if (idCreada == null) return;
    final puesto = prioridades.posicionDe(idCreada!);
    if (puesto != null) {
      mensajero.showSnackBar(
        SnackBar(
          content: Text(
            'Tarea guardada. Quedó en el puesto $puesto de ${prioridades.prioridades.length}.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      prioridades: ListaPrioridadesPage(
        onNuevaTarea: () => _nuevaTarea(context),

        onNuevaMateria: () => _nuevaMateria(context),

        onEditar: (tarea) =>
            _editarTarea(context, tarea),

        onVerRecomendaciones: (tarea) =>
            _verRecomendaciones(context, tarea),
      ),

      materias: MateriasPage(
        onEditarTarea: (tarea) =>
            _editarTarea(context, tarea),
      ),

      calendario: CalendarioPage(
        onEditar: (tarea) =>
            _editarTarea(context, tarea),
      ),

      perfil: const PerfilPage(),

      onLogout: () {
        context.read<AuthProvider>().signOut();
      },

      floatingActionButton: AppCreateMenu(
        onNuevaTarea: () => _nuevaTarea(context),

        onNuevaMateria: () => _nuevaMateria(context),
      ),
    );
  }
}
