class ModeloMovimiento {
  final int? idMovimiento;
  final int idParticipante;
  final int idCategoria;
  final bool esIngreso;
  final double monto;
  final String descripcion;
  final DateTime fecha;
  final int? idObjetivo;
  final int? idGastoFijo;

  ModeloMovimiento({
    this.idMovimiento,
    required this.idParticipante,
    required this.idCategoria,
    required this.esIngreso,
    required this.monto,
    required this.descripcion,
    required this.fecha,
    this.idObjetivo,
    this.idGastoFijo,
  });

  Map<String, dynamic> toMap() {
    return {
      'idMovimiento': idMovimiento,
      'idParticipante': idParticipante,
      'idCategoria': idCategoria,
      'esIngreso': esIngreso ? 1 : 0,
      'monto': monto,
      'descripcion': descripcion,
      'fecha': fecha.millisecondsSinceEpoch,
      'idObjetivo': idObjetivo,
      'idGastoFijo': idGastoFijo,
    };
  }

  factory ModeloMovimiento.fromMap(Map<String, dynamic> map) {
    return ModeloMovimiento(
      idMovimiento: map['idMovimiento'],
      idParticipante: map['idParticipante'],
      idCategoria: map['idCategoria'],
      esIngreso: map['esIngreso'] == 1,
      monto: (map['monto'] as num).toDouble(),
      descripcion: map['descripcion'],
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha']),
      idObjetivo: map['idObjetivo'],
      idGastoFijo: map['idGastoFijo'],
    );
  }
}
