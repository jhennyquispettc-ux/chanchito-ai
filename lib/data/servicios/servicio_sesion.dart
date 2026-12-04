import 'package:shared_preferences/shared_preferences.dart';
import 'package:chanchito_ai/data/servicios/api.dart';

class ServicioSesion {
  Future<void> autenticar(bool esRegistro, Map<String, dynamic> datos) async {
    final Map<String, dynamic> sesion = await Api.enviar(
      esRegistro ? '/auth/registro' : '/auth/login',
      datos,
    );
    final SharedPreferences preferencias =
        await SharedPreferences.getInstance();
    await preferencias.setString('token', sesion['token']);
    await preferencias.setInt('idParticipante', sesion['idParticipante']);
  }

  Future<bool> verificarSesion() async {
    if (await Api.leerToken() == null) return false;
    try {
      await Api.obtener('/participantes');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<int?> leerYo() async {
    final SharedPreferences preferencias =
        await SharedPreferences.getInstance();
    return preferencias.getInt('idParticipante');
  }

  Future<void> cerrarSesion() async {
    final SharedPreferences preferencias =
        await SharedPreferences.getInstance();
    await preferencias.remove('token');
    await preferencias.remove('idParticipante');
  }
}
