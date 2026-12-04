import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String urlApi = String.fromEnvironment(
  'API',
  defaultValue: kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000',
);

class Api {
  static Future<String?> leerToken() async {
    final SharedPreferences preferencias =
        await SharedPreferences.getInstance();
    return preferencias.getString('token');
  }

  static Future<Map<String, String>> crearCabeceras() async {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${await leerToken()}',
    };
  }

  static dynamic revisarRespuesta(http.Response respuesta) {
    final dynamic datos = jsonDecode(respuesta.body);
    if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
      throw Exception(datos['error']);
    }
    return datos;
  }

  static Future<dynamic> obtener(
    String ruta, [
    Map<String, String>? filtros,
  ]) async {
    final http.Response respuesta = await http.get(
      Uri.parse('$urlApi$ruta').replace(queryParameters: filtros),
      headers: await crearCabeceras(),
    );
    return revisarRespuesta(respuesta);
  }

  static Future<dynamic> enviar(String ruta, Map<String, dynamic> datos) async {
    final http.Response respuesta = await http.post(
      Uri.parse('$urlApi$ruta'),
      headers: await crearCabeceras(),
      body: jsonEncode(datos),
    );
    return revisarRespuesta(respuesta);
  }

  static Future<dynamic> actualizar(
    String ruta,
    Map<String, dynamic> datos,
  ) async {
    final http.Response respuesta = await http.put(
      Uri.parse('$urlApi$ruta'),
      headers: await crearCabeceras(),
      body: jsonEncode(datos),
    );
    return revisarRespuesta(respuesta);
  }

  static Future<dynamic> eliminar(String ruta) async {
    final http.Response respuesta = await http.delete(
      Uri.parse('$urlApi$ruta'),
      headers: await crearCabeceras(),
    );
    return revisarRespuesta(respuesta);
  }
}
