import 'package:chanchito_ai/models/modelo_categoria.dart';

class ModeloInterpretacion {
  final String frase;
  final double? confianza;
  final double? monto;
  final ModeloCategoria? categoria;
  final Map<String, String> resaltados;
  final String origen;

  ModeloInterpretacion({
    required this.frase,
    this.confianza,
    this.monto,
    this.categoria,
    this.resaltados = const {},
    this.origen = 'Reglas',
  });
}
