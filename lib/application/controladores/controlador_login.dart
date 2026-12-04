import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';

class ControladorLogin extends GetxController {
  final ServicioSesion _servicioSesion = Get.find<ServicioSesion>();
  final TextEditingController usuario = TextEditingController();
  final TextEditingController clave = TextEditingController();
  final TextEditingController nombre = TextEditingController();
  final RxString color = coloresParticipante[0].obs;
  final RxBool esRegistro = false.obs;
  final RxBool cargando = false.obs;

  @override
  void onClose() {
    usuario.dispose();
    clave.dispose();
    nombre.dispose();
    super.onClose();
  }

  void cambiarModo() {
    esRegistro.toggle();
  }

  void seleccionarColor(String hex) {
    color.value = hex;
  }

  Future<void> autenticar() async {
    cargando.value = true;
    try {
      await _servicioSesion.autenticar(esRegistro.value, {
        'usuario': usuario.text.trim(),
        'clave': clave.text,
        'nombre': nombre.text.trim(),
        'color': color.value,
      });
      Get.offAllNamed(Rutas.menu);
    } catch (e) {
      cargando.value = false;
      mostrarError(e);
    }
  }
}
