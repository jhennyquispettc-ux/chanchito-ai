import 'package:chanchito_ai/data/servicios/api.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';

class ServicioParticipante {
  Future<List<ModeloParticipante>> obtenerParticipantes() async {
    final List<dynamic> datos = await Api.obtener('/participantes');
    return datos.map((fila) => ModeloParticipante.fromMap(fila)).toList();
  }

  Future<void> actualizarParticipante(ModeloParticipante participante) async {
    await Api.actualizar(
      '/participantes/${participante.idParticipante}',
      participante.toMap(),
    );
  }
}
