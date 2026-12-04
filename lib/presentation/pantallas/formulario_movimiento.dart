import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_movimiento.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class FormularioMovimiento extends GetView<ControladorFormularioMovimiento> {
  const FormularioMovimiento({super.key});

  @override
  Widget build(BuildContext context) {
    final Color colorTipo = controller.esIngreso
        ? Colors.teal.shade700
        : Colors.orange.shade800;

    return Scaffold(
      appBar: AppBar(title: Text(controller.titulo)),
      body: Obx(
        () => controller.cargando.value
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: controller.formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (controller.objetivoCierre != null)
                      crearAvisoCierre(context),
                    TextFormField(
                      controller: controller.monto,
                      validator: controller.validarMonto,
                      autofocus: controller.movimiento == null,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: colorTipo,
                            fontWeight: FontWeight.bold,
                          ),
                      decoration: const InputDecoration(
                        labelText: 'Monto',
                        prefixText: 'Bs ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            key: ValueKey(
                              'categoria-${controller.idCategoria.value}',
                            ),
                            initialValue: controller.idCategoria.value,
                            decoration: const InputDecoration(
                              labelText: 'Categoría',
                              border: OutlineInputBorder(),
                            ),
                            items: controller.categorias.map((categoria) {
                              return DropdownMenuItem<int>(
                                value: categoria.idCategoria,
                                child: Row(
                                  children: [
                                    Icon(
                                      obtenerIconoCategoria(categoria.icono),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(categoria.nombreCategoria),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: controller.seleccionarCategoria,
                            validator: (valor) =>
                                valor == null ? 'Elija una categoría' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          onPressed: controller.crearCategoria,
                          icon: const Icon(Icons.add),
                          tooltip: 'Nueva categoría',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: controller.seleccionarFecha,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Fecha',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(formatearFecha(controller.fecha.value)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: controller.descripcion,
                      maxLength: 100,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Descripción (opcional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: controller.guardando.value
                          ? null
                          : controller.guardar,
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget crearAvisoCierre(BuildContext context) {
    final objetivo = controller.objetivoCierre!;
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      margin: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        leading: Icon(obtenerIcono(objetivo.icono)),
        title: Text(objetivo.descripcion),
        subtitle: const Text(
          'Registren el gasto con el que cumplieron la meta. '
          'Pueden cambiar el monto si gastaron otra cantidad.',
        ),
      ),
    );
  }
}
