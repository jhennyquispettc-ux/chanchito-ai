import 'package:chanchito_ai/data/servicios/api.dart';

class ServicioPareja {
  Future<Map<String, dynamic>> generarCodigo() async {
    return await Api.enviar('/pareja/codigo', {});
  }

  Future<void> vincular(String codigo) async {
    await Api.enviar('/pareja/vincular', {'codigo': codigo});
  }

  Future<void> desvincular() async {
    await Api.enviar('/pareja/desvincular', {});
  }
}
