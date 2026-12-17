import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flow_academic/core/theme/app_colors.dart';
import 'package:flow_academic/core/theme/app_spacing.dart';

import 'package:flow_academic/core/widgets/app_background.dart';
import 'package:flow_academic/core/widgets/app_form_header.dart';

import 'package:flow_academic/features/auth/presentation/providers/auth_provider.dart';

class EditarPerfilPage extends StatefulWidget {
  const EditarPerfilPage({super.key});

  @override
  State<EditarPerfilPage> createState() =>
      _EditarPerfilPageState();
}

class _EditarPerfilPageState
    extends State<EditarPerfilPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _carreraController = TextEditingController();

  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    final usuario = context.read<AuthProvider>().usuario;

    _nombreController.text = usuario?.nombre ?? '';
    _carreraController.text = usuario?.carrera ?? '';
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _carreraController.dispose();

    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _guardando = true;
      _error = null;
    });

    final auth = context.read<AuthProvider>();

    final resultado = await auth.actualizarPerfil(
      nombre: _nombreController.text.trim(),
      carrera: _carreraController.text.trim(),
    );

    if (!mounted) return;

    if (resultado) {
      Navigator.pop(context, true);
      return;
    }

    setState(() {
      _guardando = false;

      _error = auth.errorCuenta ??
          'No pudimos guardar los cambios.';
    });
  }

  String? _validarCampo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Completa este campo.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final usuario = auth.usuario;

    final ocupado = _guardando ||
        auth.gestionandoCuenta;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar perfil'),
      ),

      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.formMaxWidth,
              ),

              child: SingleChildScrollView(
                padding: const EdgeInsets.all(
                  AppSpacing.lg,
                ),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.stretch,

                    children: [
                      const AppFormHeader(
                        icono: Icons.person_outline,
                        etiqueta: 'TU ESPACIO PERSONAL',
                        titulo: 'Tu identidad.',
                        descripcion:
                        'Un espacio que evoluciona contigo.',
                      ),

                      const SizedBox(
                        height: AppSpacing.xl,
                      ),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(
                            AppSpacing.lg,
                          ),

                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,

                            children: [
                              Text(
                                'Información personal',

                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge,
                              ),

                              const SizedBox(
                                height: AppSpacing.lg,
                              ),

                              TextFormField(
                                controller:
                                _nombreController,

                                enabled: !ocupado,

                                textCapitalization:
                                TextCapitalization.words,

                                textInputAction:
                                TextInputAction.next,

                                decoration:
                                const InputDecoration(
                                  labelText:
                                  'Nombre completo',

                                  prefixIcon: Icon(
                                    Icons.person_outline,
                                  ),
                                ),

                                validator: _validarCampo,
                              ),

                              const SizedBox(
                                height: AppSpacing.md,
                              ),

                              TextFormField(
                                controller:
                                _carreraController,

                                enabled: !ocupado,

                                textCapitalization:
                                TextCapitalization.sentences,

                                decoration:
                                const InputDecoration(
                                  labelText: 'Carrera',

                                  prefixIcon: Icon(
                                    Icons.school_outlined,
                                  ),
                                ),

                                validator: _validarCampo,
                              ),

                              const SizedBox(
                                height: AppSpacing.lg,
                              ),

                              const Divider(),

                              const SizedBox(
                                height: AppSpacing.lg,
                              ),

                              InputDecorator(
                                decoration:
                                const InputDecoration(
                                  labelText:
                                  'Correo electrónico',

                                  filled: true,

                                  fillColor:
                                  AppColors.surfaceSecondary,

                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                  ),

                                  suffixIcon: Icon(
                                    Icons.lock_outline,
                                  ),
                                ),

                                child: Text(
                                  usuario?.email ?? '',
                                ),
                              ),

                              const SizedBox(
                                height: AppSpacing.sm,
                              ),

                              Text(
                                'Tu correo está asociado '
                                    'a la seguridad de tu cuenta.',

                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                  color: AppColors
                                      .textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (_error != null) ...[
                        const SizedBox(
                          height: AppSpacing.md,
                        ),

                        Text(
                          _error!,

                          style: const TextStyle(
                            color: AppColors.error,
                          ),
                        ),
                      ],

                      const SizedBox(
                        height: AppSpacing.xl,
                      ),

                      FilledButton.icon(
                        onPressed:
                        ocupado || usuario == null
                            ? null
                            : _guardar,

                        icon: ocupado
                            ? const SizedBox(
                          width: 18,
                          height: 18,

                          child:
                          CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(
                          Icons.check_rounded,
                        ),

                        label: Text(
                          ocupado
                              ? 'Guardando cambios...'
                              : 'Guardar cambios',
                        ),
                      ),

                      const SizedBox(
                        height: AppSpacing.xxl,
                      ),

                      const Text(
                        'Todo fluye cuando hay orden.',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}