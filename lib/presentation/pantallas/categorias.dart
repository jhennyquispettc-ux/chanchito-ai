import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_categorias.dart';
import 'package:chanchito_ai/models/modelo_categoria.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class Categorias extends GetView<ControladorCategorias> {
  const Categorias({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        bottom: TabBar(
          controller: controller.tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Theme.of(context).colorScheme.secondary,
          tabs: const [
            Tab(icon: Icon(Icons.trending_up), text: 'Ingresos'),
            Tab(icon: Icon(Icons.trending_down), text: 'Gastos'),
          ],
        ),
      ),
      body: TabBarView(
        controller: controller.tabController,
        children: [
          Obx(() => crearLista(controller.ingresos.toList(), true)),
          Obx(() => crearLista(controller.gastos.toList(), false)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.agregarEnPestanaActual,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }

  Widget crearLista(List<ModeloCategoria> categorias, bool esIngreso) {
    if (categorias.isEmpty) {
      return const Center(child: Text('No hay categorías registradas'));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: categorias.map((categoria) {
        return Card(
          child: ListTile(
            leading: Icon(
              obtenerIconoCategoria(categoria.icono),
              color: esIngreso ? Colors.teal.shade700 : Colors.orange.shade800,
            ),
            title: Text(categoria.nombreCategoria),
            subtitle: categoria.palabrasClave.isEmpty
                ? null
                : Text(
                    categoria.palabrasClave.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            onTap: () => controller.abrirFormulario(categoria, esIngreso),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              color: Colors.red.shade700,
              onPressed: () => controller.eliminar(categoria),
            ),
          ),
        );
      }).toList(),
    );
  }
}
