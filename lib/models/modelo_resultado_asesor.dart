class ModeloResultadoAsesor {
  final double z;
  final String etiqueta;
  final String explicacion;

  ModeloResultadoAsesor({
    required this.z,
    required this.etiqueta,
    required this.explicacion,
  });

  factory ModeloResultadoAsesor.fromJson(Map<String, dynamic> json) {
    return ModeloResultadoAsesor(
      z: (json['z'] as num).toDouble(),
      etiqueta: json['etiqueta'],
      explicacion: json['explicacion'],
    );
  }
}
