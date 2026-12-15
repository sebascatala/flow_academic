import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/recomendaciones_provider.dart';

class RecomendacionPage extends StatefulWidget {
  const RecomendacionPage({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.materia,
  });
  final String titulo, descripcion, materia;

  @override
  State<RecomendacionPage> createState() => _RecomendacionPageState();
}

class _RecomendacionPageState extends State<RecomendacionPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cargar();
    });
  }

  void _cargar() => context.read<RecomendacionesProvider>().cargar(
    widget.titulo,
    widget.descripcion,
    widget.materia,
  );

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RecomendacionesProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Recursos: ${widget.titulo}')),
      body: p.cargando
          ? const Center(child: CircularProgressIndicator())
          : p.error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(p.error!),
                  TextButton(
                    onPressed: _cargar,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            )
          : p.recomendaciones.isEmpty
          ? const Center(child: Text('No se encontraron recursos.'))
          : ListView(
              children: [
                for (final r in p.recomendaciones)
                  ListTile(
                    leading: r.miniatura != null
                        ? Image.network(r.miniatura!, width: 80)
                        : const Icon(Icons.article_outlined),
                    title: Text(r.titulo),
                    subtitle: Text(r.fuente),
                    onTap: () => launchUrl(
                      Uri.parse(r.url),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
              ],
            ),
    );
  }
}
