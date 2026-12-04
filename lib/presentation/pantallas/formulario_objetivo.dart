import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_objetivo.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class FormularioObjetivo extends GetView<ControladorFormularioObjetivo> {
  const FormularioObjetivo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(controller.objetivo == null ? 'Nueva meta' : 'Editar meta'),
      ),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: controller.monto,
              validator: controller.validarMonto,
              autofocus: controller.objetivo == null,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.bold,
              ),
              decoration: const InputDecoration(
                labelText: 'Monto a ahorrar',
                prefixText: 'Bs ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: controller.descripcion,
              validator: controller.validarDescripcion,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                hintText: 'Ej. Nuestra casita',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller.aporte,
              validator: controller.validarAporte,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Aporte mensual planificado (opcional)',
                helperText: 'Cuánto piensan ahorrar cada mes para esta meta',
                prefixText: 'Bs ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Text('Icono', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Obx(
              () => SelectorIcono(
                iconoSeleccionado: controller.icono.value,
                seleccionar: controller.seleccionarIcono,
              ),
            ),
            const SizedBox(height: 24),
            Obx(
              () => FilledButton.icon(
                onPressed: controller.guardando.value
                    ? null
                    : controller.guardar,
                icon: const Icon(Icons.save),
                label: const Text('Guardar'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
