import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_categoria.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class FormularioCategoria extends GetView<ControladorFormularioCategoria> {
  const FormularioCategoria({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(controller.titulo),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller.nombre,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller.palabras,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Palabras clave',
                    helperText:
                        'Separadas por coma, el chanchito las usa '
                        'para reconocer la categoría',
                    helperMaxLines: 2,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Icono'),
                const SizedBox(height: 8),
                SelectorIcono(
                  iconoSeleccionado: controller.icono.value,
                  seleccionar: controller.seleccionarIcono,
                  iconos: iconosCategoria,
                  nombres: nombresIconoCategoria,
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
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Cancelar')),
        FilledButton(
          onPressed: controller.guardar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
