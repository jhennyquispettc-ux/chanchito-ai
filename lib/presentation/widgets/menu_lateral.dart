import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_menu.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';

class MenuLateral extends GetView<ControladorMenu> {
  const MenuLateral({super.key});

  Future<void> abrirPantalla(String ruta) async {
    Get.back();
    await Get.toNamed(ruta);
    controller.recargarTodo();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colores.primary),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: controller.participantes
                        .map(crearAvatar)
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.participantes.map((p) => p.nombre).join(' & '),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Chanchito AI',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.savings_outlined),
            title: const Text('¿Nos damos este gusto?'),
            onTap: () => abrirPantalla(Rutas.asesor),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Presupuesto y gastos fijos'),
            onTap: () => abrirPantalla(Rutas.presupuesto),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text('Mi pareja'),
            onTap: () => abrirPantalla(Rutas.miPareja),
          ),
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: const Text('Categorías'),
            onTap: () => abrirPantalla(Rutas.categorias),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: const Text('Reportes'),
            onTap: () => abrirPantalla(Rutas.reportes),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Manual de uso'),
            onTap: () => abrirPantalla(Rutas.ayuda),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: controller.cerrarSesion,
          ),
        ],
      ),
    );
  }

  Widget crearAvatar(ModeloParticipante participante) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: 21,
          backgroundColor: convertirColor(participante.color),
          foregroundColor: Colors.white,
          child: Text(
            participante.nombre[0].toUpperCase(),
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
