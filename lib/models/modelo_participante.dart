class ModeloParticipante {
  final int? idParticipante;
  final String nombre;
  final String color;
  final List<String> accesorios;

  ModeloParticipante({
    this.idParticipante,
    required this.nombre,
    required this.color,
    this.accesorios = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'idParticipante': idParticipante,
      'nombre': nombre,
      'color': color,
      'accesorios': accesorios.join(','),
    };
  }

  factory ModeloParticipante.fromMap(Map<String, dynamic> map) {
    final String accesorios = map['accesorios'] ?? '';
    return ModeloParticipante(
      idParticipante: map['idParticipante'],
      nombre: map['nombre'],
      color: map['color'],
      accesorios: accesorios.isEmpty ? [] : accesorios.split(','),
    );
  }
}
