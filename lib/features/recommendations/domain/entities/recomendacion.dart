class Recomendacion {
  final String tipo, titulo, url, fuente;
  final String? miniatura;

  const Recomendacion({
    required this.tipo,
    required this.titulo,
    required this.url,
    this.fuente = '',
    this.miniatura,
  });
}
