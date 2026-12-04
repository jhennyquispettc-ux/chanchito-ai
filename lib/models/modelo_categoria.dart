class ModeloCategoria {
  final int? idCategoria;
  final String nombreCategoria;
  final bool esIngreso;
  final String icono;
  final List<String> palabrasClave;

  ModeloCategoria({
    this.idCategoria,
    required this.nombreCategoria,
    required this.esIngreso,
    this.icono = 'otro',
    this.palabrasClave = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'idCategoria': idCategoria,
      'nombreCategoria': nombreCategoria,
      'esIngreso': esIngreso ? 1 : 0,
      'icono': icono,
      'palabrasClave': palabrasClave.join(','),
    };
  }

  factory ModeloCategoria.fromMap(Map<String, dynamic> map) {
    final String palabras = map['palabrasClave'] ?? '';
    return ModeloCategoria(
      idCategoria: map['idCategoria'],
      nombreCategoria: map['nombreCategoria'],
      esIngreso: map['esIngreso'] == 1,
      icono: map['icono'] ?? 'otro',
      palabrasClave: palabras.isEmpty ? [] : palabras.split(','),
    );
  }
}
