class ModeloObjetivo {
  final int? idObjetivo;
  final String descripcion;
  final double montoObjetivo;
  final double aporteMensual;
  final String icono;
  final bool completado;
  final DateTime fechaInicio;
  final DateTime? fechaCompletado;

  ModeloObjetivo({
    this.idObjetivo,
    required this.descripcion,
    required this.montoObjetivo,
    this.aporteMensual = 0,
    required this.icono,
    this.completado = false,
    required this.fechaInicio,
    this.fechaCompletado,
  });

  Map<String, dynamic> toMap() {
    return {
      'idObjetivo': idObjetivo,
      'descripcion': descripcion,
      'montoObjetivo': montoObjetivo,
      'aporteMensual': aporteMensual,
      'icono': icono,
      'completado': completado ? 1 : 0,
      'fechaInicio': fechaInicio.millisecondsSinceEpoch,
      'fechaCompletado': fechaCompletado?.millisecondsSinceEpoch,
    };
  }

  factory ModeloObjetivo.fromMap(Map<String, dynamic> map) {
    return ModeloObjetivo(
      idObjetivo: map['idObjetivo'],
      descripcion: map['descripcion'],
      montoObjetivo: (map['montoObjetivo'] as num).toDouble(),
      aporteMensual: (map['aporteMensual'] as num? ?? 0).toDouble(),
      icono: map['icono'],
      completado: map['completado'] == 1,
      fechaInicio: DateTime.fromMillisecondsSinceEpoch(map['fechaInicio']),
      fechaCompletado: map['fechaCompletado'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['fechaCompletado']),
    );
  }
}
