import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_participante.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorFormularioParticipante extends GetxController {
  final ModeloParticipante participante;
  final List<String> coloresOcupados;
  final ServicioParticipante _servicioParticipante =
      Get.find<ServicioParticipante>();

  late final TextEditingController nombre;
  late final RxString color;
  final RxnString error = RxnString();

  ControladorFormularioParticipante({
    required this.participante,
    required this.coloresOcupados,
  });

  @override
  void onInit() {
    super.onInit();
    nombre = TextEditingController(text: participante.nombre);
    color = participante.color.obs;
  }

  @override
  void onClose() {
    nombre.dispose();
    super.onClose();
  }

  void seleccionarColor(String hex) {
    color.value = hex;
  }

  Future<void> guardar() async {
    try {
      await _servicioParticipante.actualizarParticipante(
        ModeloParticipante(
          idParticipante: participante.idParticipante,
          nombre: nombre.text,
          color: color.value,
          accesorios: participante.accesorios,
        ),
      );
      Get.back(result: true);
    } catch (e) {
      error.value = obtenerMensajeError(e);
    }
  }
}
