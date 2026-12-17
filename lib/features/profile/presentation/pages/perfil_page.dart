import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import 'package:flow_academic/core/widgets/app_background.dart';
import 'package:flow_academic/core/widgets/app_content.dart';

import 'package:flow_academic/features/auth/presentation/providers/auth_provider.dart';

import 'package:flow_academic/features/academic/domain/entities/tarea.dart';
import 'package:flow_academic/features/academic/presentation/providers/materias_provider.dart';
import 'package:flow_academic/features/academic/presentation/providers/tareas_provider.dart';
import 'editar_perfil_page.dart';
import '../widgets/perfil_seguridad.dart';

import '../widgets/perfil_encabezado.dart';
import '../widgets/perfil_estadisticas.dart';
import '../widgets/perfil_informacion.dart';
import 'package:flow_academic/features/planning/presentation/pages/disponibilidad_page.dart';

import 'package:flow_academic/features/planning/presentation/providers/disponibilidad_provider.dart';

import '../widgets/perfil_opcion.dart';
import '../widgets/perfil_seccion.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  bool _cerrandoSesion = false;
  Future<void> _abrirDisponibilidad() async {
    final provider =
    context.read<DisponibilidadProvider>();

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,

          child: const DisponibilidadPage(),
        ),
      ),
    );
  }
  Future<void> _editarPerfil() async {
    final auth = context.read<AuthProvider>();

    if (auth.gestionandoCuenta || _cerrandoSesion) {
      return;
    }

    final resultado = await Navigator.push<bool>(
      context,

      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: auth,

          child: const EditarPerfilPage(),
        ),
      ),
    );

    if (!mounted || resultado != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Tu perfil se actualizó correctamente.',
        ),
      ),
    );
  }
  Future<void> _cerrarSesion() async {
    if (_cerrandoSesion ||
        context.read<AuthProvider>().gestionandoCuenta) {
      return;
    }
    final confirmado = await showDialog<bool>(
      context: context,

      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),

        content: const Text(
          '¿Quieres cerrar tu sesión de FlowAcademic? '
              'Tus materias y tareas permanecerán guardadas.',
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),

          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmado != true || !mounted) return;

    setState(() {
      _cerrandoSesion = true;
    });

    try {
      await context.read<AuthProvider>().signOut();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No pudimos cerrar tu sesión. Intenta nuevamente.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cerrandoSesion = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;
    final materias = context.watch<MateriasProvider>();
    final tareas = context.watch<TareasProvider>();

    if (usuario == null) {
      return const SizedBox.shrink();
    }

    final pendientes = tareas.tareas
        .where((t) => t.estado == EstadoTarea.pendiente)
        .length;

    final completadas = tareas.tareas
        .where((t) => t.estado == EstadoTarea.completada)
        .length;

    return AppBackground(
      child: AppContent(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.xxl,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              _encabezado(context),

              const SizedBox(height: AppSpacing.xl),

              PerfilEncabezado(
                usuario: usuario,
              ),

              const SizedBox(height: AppSpacing.xl),

              if (materias.cargando || tareas.cargando)
                _estadoEstadisticas(
                  cargando: true,
                )
              else if (materias.error != null ||
                  tareas.error != null)
                _estadoEstadisticas(
                  cargando: false,
                )
              else
                PerfilEstadisticas(
                  materias: materias.materias.length,
                  pendientes: pendientes,
                  completadas: completadas,
                ),

              const SizedBox(height: AppSpacing.xl),

              PerfilInformacion(
                usuario: usuario,
                onEditar: _editarPerfil,
              ),

              const SizedBox(height: AppSpacing.xl),

              const PerfilSeguridad(),
              const SizedBox(height: AppSpacing.xl),

              PerfilSeccion(
                titulo: 'Tu planificación.',

                children: [
                  Consumer<DisponibilidadProvider>(
                    builder: (context, provider, child) {
                      final minutos =
                          provider.disponibilidad.minutosSemanales;

                      final horas = minutos ~/ 60;
                      final resto = minutos % 60;

                      final String descripcion;

                      if (provider.cargando) {
                        descripcion = 'Cargando tus horarios...';
                      } else if (provider.error != null) {
                        descripcion = 'No pudimos cargar tus horarios';
                      } else if (!provider.configurada) {
                        descripcion = 'Configura tu horario personal';
                      } else {
                        descripcion =
                        '$horas h'
                            '${resto > 0 ? ' $resto min' : ''}'
                            ' disponibles por semana';
                      }

                      return PerfilOpcion(
                        icono: Icons.calendar_month_outlined,
                        titulo: 'Disponibilidad semanal',
                        descripcion: descripcion,
                        onTap: _cerrandoSesion
                            ? null
                            : _abrirDisponibilidad,
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              _botonCerrarSesion(),

              const SizedBox(height: AppSpacing.xl),

              _footer(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _encabezado(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          'TU ESPACIO PERSONAL',

          style: tema.labelMedium?.copyWith(
            color: AppColors.deepSage,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          'Tu perfil.',

          style: tema.headlineLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -1,
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          'Un espacio que evoluciona contigo.',

          style: tema.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _estadoEstadisticas({
    required bool cargando,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),

        child: Row(
          children: [
            if (cargando)
              const SizedBox(
                width: 22,
                height: 22,

                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.sage,
                ),
              )
            else
              const Icon(
                Icons.info_outline,
                color: AppColors.warning,
              ),

            const SizedBox(width: AppSpacing.md),

            Expanded(
              child: Text(
                cargando
                    ? 'Estamos cargando tu actividad académica.'
                    : 'No pudimos recuperar tus estadísticas.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botonCerrarSesion() {
    return Card(
      child: ListTile(
        enabled: !_cerrandoSesion,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),

        leading: _cerrandoSesion
            ? const SizedBox(
          width: 24,
          height: 24,

          child: CircularProgressIndicator(
            strokeWidth: 2,
          ),
        )
            : const Icon(
          Icons.logout_rounded,
          color: AppColors.error,
        ),

        title: Text(
          _cerrandoSesion
              ? 'Cerrando sesión...'
              : 'Cerrar sesión',

          style: const TextStyle(
            color: AppColors.error,
            fontWeight: FontWeight.w600,
          ),
        ),

        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.error,
        ),

        onTap: _cerrandoSesion ? null : _cerrarSesion,
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          'FlowAcademic',

          style: tema.titleMedium?.copyWith(
            color: AppColors.deepSage,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppSpacing.xs),

        Text(
          'Todo fluye cuando hay orden.',

          textAlign: TextAlign.center,

          style: tema.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          'Versión 1.0.0',

          style: tema.labelSmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}