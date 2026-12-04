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
  late final RxString personaje;
  late final RxList<String> accesorios;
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
    personaje = participante.personaje.obs;
    accesorios = participante.accesorios.toList().obs;
  }

  @override
  void onClose() {
    nombre.dispose();
    super.onClose();
  }

  void seleccionarColor(String hex) {
    color.value = hex;
  }

  void alternarAccesorio(String accesorio) {
    if (!accesorios.remove(accesorio)) accesorios.add(accesorio);
  }

  ModeloParticipante crearParticipante() {
    return ModeloParticipante(
      idParticipante: participante.idParticipante,
      nombre: nombre.text,
      color: color.value,
      accesorios: accesorios.toList(),
      personaje: personaje.value,
    );
  }

  Future<void> guardar() async {
    try {
      await _servicioParticipante.actualizarParticipante(crearParticipante());
      Get.back(result: true);
    } catch (e) {
      error.value = obtenerMensajeError(e);
    }
  }
}
