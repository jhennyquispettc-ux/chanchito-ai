class ModeloGastoFijo {
  final int? idGastoFijo;
  final String descripcion;
  final double monto;
  final int idCategoria;
  final int diaPago;
  final String nombreCategoria;
  final bool pagado;

  ModeloGastoFijo({
    this.idGastoFijo,
    required this.descripcion,
    required this.monto,
    required this.idCategoria,
    required this.diaPago,
    this.nombreCategoria = '',
    this.pagado = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'descripcion': descripcion,
      'monto': monto,
      'idCategoria': idCategoria,
      'diaPago': diaPago,
    };
  }

  factory ModeloGastoFijo.fromMap(Map<String, dynamic> map) {
    return ModeloGastoFijo(
      idGastoFijo: map['idGastoFijo'],
      descripcion: map['descripcion'],
      monto: (map['monto'] as num).toDouble(),
      idCategoria: map['idCategoria'],
      diaPago: map['diaPago'],
      nombreCategoria: map['nombreCategoria'],
      pagado: map['pagado'],
    );
  }
}
