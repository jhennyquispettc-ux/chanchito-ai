import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_presupuesto.dart';
import 'package:chanchito_ai/models/modelo_gasto_fijo.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';

class Presupuesto extends GetView<ControladorPresupuesto> {
  const Presupuesto({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Presupuesto y gastos fijos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: abrirFormulario,
        icon: const Icon(Icons.add),
        label: const Text('Gasto fijo'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.presupuesto,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Presupuesto del mes (Bs)',
                        prefixIcon: Icon(Icons.account_balance_wallet),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: controller.guardarPresupuesto,
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Text(
              'Gastos fijos: ${formatearMonto(controller.totalFijos)} al mes',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => controller.gastosFijos.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Agreguen el alquiler, la luz o el internet para que '
                      'el chanchito los aparte.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    children: controller.gastosFijos.map(crearFila).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget crearFila(ModeloGastoFijo gasto) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('${gasto.diaPago}')),
        title: Text(gasto.descripcion),
        subtitle: Text(
          '${formatearMonto(gasto.monto)} · ${gasto.nombreCategoria}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            gasto.pagado
                ? const Chip(label: Text('Pagado'))
                : TextButton(
                    onPressed: () => controller.pagar(gasto),
                    child: const Text('Pagar'),
                  ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: Colors.red.shade700,
              onPressed: () => controller.eliminar(gasto),
            ),
          ],
        ),
      ),
    );
  }

  void abrirFormulario() {
    controller.limpiarFormulario();
    Get.dialog(
      AlertDialog(
        title: const Text('Nuevo gasto fijo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller.descripcion,
              decoration: const InputDecoration(labelText: 'Descripción'),
            ),
            TextField(
              controller: controller.monto,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monto (Bs)'),
            ),
            TextField(
              controller: controller.dia,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Día de pago'),
            ),
            Obx(
              () => DropdownButtonFormField<int>(
                initialValue: controller.idCategoria.value,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: controller.categorias
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.idCategoria,
                        child: Text(c.nombreCategoria),
                      ),
                    )
                    .toList(),
                onChanged: (valor) => controller.idCategoria.value = valor,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancelar')),
          FilledButton(
            onPressed: controller.agregarGastoFijo,
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
