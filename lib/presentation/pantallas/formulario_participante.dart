import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_participante.dart';
import 'package:chanchito_ai/presentation/widgets/chanchito_personaje.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';

class FormularioParticipante
    extends GetView<ControladorFormularioParticipante> {
  const FormularioParticipante({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mi perfil'),
      content: SingleChildScrollView(
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ChanchitoPersonaje(
                  participante: controller.crearParticipante(),
                  alto: 130,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.nombre,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Mi chanchito'),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'rosa', label: Text('Rosa')),
                  ButtonSegment(value: 'salmon', label: Text('Salmón')),
                ],
                selected: {controller.personaje.value},
                onSelectionChanged: (valor) =>
                    controller.personaje.value = valor.first,
              ),
              const SizedBox(height: 16),
              const Text('Accesorios'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: disenosAccesorios.keys
                    .map(
                      (a) => FilterChip(
                        label: Text(a),
                        selected: controller.accesorios.contains(a),
                        onSelected: (_) => controller.alternarAccesorio(a),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              const Text('Mi color'),
              const SizedBox(height: 8),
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
