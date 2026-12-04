import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_participante.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';

class FormularioParticipante
    extends GetView<ControladorFormularioParticipante> {
  const FormularioParticipante({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mi perfil'),
      content: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller.nombre,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SelectorColor(
              colorSeleccionado: controller.color.value,
              coloresOcupados: controller.coloresOcupados,
              seleccionar: controller.seleccionarColor,
            ),
            if (controller.error.value != null) ...[
              const SizedBox(height: 12),
              Text(
                controller.error.value!,
                style: TextStyle(color: Colors.red.shade700),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: controller.guardar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
