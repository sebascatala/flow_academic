import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';

import 'features/auth/data/repositories/firebase_auth_repository.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/pages/auth_gate.dart';

import 'features/academic/data/repositories/firestore_materia_repository.dart';
import 'features/academic/data/repositories/firestore_tarea_repository.dart';
import 'features/academic/domain/entities/materia.dart';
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
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: FirebaseAuthRepository()),
        ),
        Provider<MateriaRepository>(create: (_) => FirestoreMateriaRepository()),
        Provider<TareaRepository>(create: (_) => FirestoreTareaRepository()),
        Provider<AnalisisTareaRepository>(
          create: (_) {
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
      ],
      child: MaterialApp(
        title: 'Flow Academic',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const AuthGate(paginaPrincipal: _Sesion()),
      ),

    );
  }
}

/// Crea los providers de datos para el usuario con sesión iniciada.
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
          create: (c) => MateriasProvider(
              repositorio: c.read<MateriaRepository>(), usuarioId: usuario.id),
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
      ],
      child: const _Inicio(),
    );
  }
}

class _Inicio extends StatelessWidget {
  const _Inicio();

  // La pantalla se abre en una ruta nueva, que no cuelga de los providers de la
  // sesión; por eso se pasa el provider ya existente con .value.
  void _abrirMaterias(BuildContext context) {
    final materias = context.read<MateriasProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: materias,
          child: const MateriasPage(),
        ),
      ),
    );
  }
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

  Future<void> _nuevaTarea(BuildContext context) async {
    final materias = context.read<MateriasProvider>().materias;
    if (materias.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Primero registra una materia para poder crear tareas.')));
      _abrirMaterias(context);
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
      mensajero.showSnackBar(SnackBar(
        content: Text(
            'Tarea guardada. Quedó en el puesto $puesto de ${prioridades.prioridades.length}.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListaPrioridadesPage(
      onNuevaTarea: () => _nuevaTarea(context),
      onEditar: (tarea) => _editarTarea(context, tarea),
      acciones: [
        IconButton(
          icon: const Icon(Icons.menu_book_outlined),
          tooltip: 'Mis materias',
          onPressed: () => _abrirMaterias(context),
        ),
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Cerrar sesión',
          onPressed: () => context.read<AuthProvider>().signOut(),
        ),
      ],
    );
  }
}
class _InicioTemporal extends StatelessWidget {
  const _InicioTemporal();

  Future<void> _cargarDatosDePrueba(BuildContext context) async {
    final materias = context.read<MateriasProvider>();
    await materias.crear(const Materia(
        id: 'cal', nombre: 'Cálculo II', codigo: 'MAT-201',
        docente: 'Docente', creditos: 5, promedio: 40));
    await materias.crear(const Materia(
        id: 'his', nombre: 'Historia', codigo: 'HUM-101',
        docente: 'Docente', creditos: 3, promedio: 90));
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;
    final materias = context.watch<MateriasProvider>();
    final tareas = context.watch<TareasProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Hola, ${usuario?.nombre ?? ''}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
      body: ListView(
        children: [
          ListTile(
            title: Text(
                '${materias.materias.length} materias · ${tareas.tareas.length} tareas'),
          ),
          TextButton(
            onPressed: () => _cargarDatosDePrueba(context),
            child: const Text('Cargar materias de prueba'),
          ),
          for (final t in tareas.tareas)
            ListTile(
              title: Text(t.titulo),
              subtitle: Text('${t.materiaId} · ${t.estado.name}'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TareaFormPage(
              materias: materias.materias,
              onGuardar: tareas.crear,
            ),
          ),
        ),
      ),
    );
  }
}