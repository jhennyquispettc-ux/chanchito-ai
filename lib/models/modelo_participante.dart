class ModeloParticipante {
  final int? idParticipante;
  final String nombre;
  final String color;
  final List<String> accesorios;
  final String personaje;

  ModeloParticipante({
    this.idParticipante,
    required this.nombre,
    required this.color,
    this.accesorios = const [],
    this.personaje = 'rosa',
  });

  Map<String, dynamic> toMap() {
    return {
      'idParticipante': idParticipante,
      'nombre': nombre,
      'color': color,
      'accesorios': accesorios.join(','),
      'personaje': personaje,
    };
  }

  factory ModeloParticipante.fromMap(Map<String, dynamic> map) {
    final String accesorios = map['accesorios'] ?? '';
    return ModeloParticipante(
      idParticipante: map['idParticipante'],
      nombre: map['nombre'],
      color: map['color'],
      accesorios: accesorios.isEmpty ? [] : accesorios.split(','),
      personaje: map['personaje'] ?? 'rosa',
    );
  }
}
