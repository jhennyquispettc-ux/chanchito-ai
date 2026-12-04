import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_menu.dart';
import 'package:chanchito_ai/presentation/pantallas/dashboard.dart';
import 'package:chanchito_ai/presentation/pantallas/movimientos.dart';
import 'package:chanchito_ai/presentation/pantallas/objetivos.dart';

class Menu extends GetView<ControladorMenu> {
  const Menu({super.key});

  static const List<Widget> pantallas = [
    Dashboard(),
    Movimientos(key: ValueKey('ingresos'), esIngreso: true),
    Movimientos(key: ValueKey('gastos'), esIngreso: false),
    Objetivos(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: pantallas[controller.indice.value],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.indice.value,
          onDestinationSelected: controller.seleccionarPantalla,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.trending_up_outlined),
              selectedIcon: Icon(Icons.trending_up),
              label: 'Ingresos',
            ),
            NavigationDestination(
              icon: Icon(Icons.trending_down_outlined),
              selectedIcon: Icon(Icons.trending_down),
              label: 'Gastos',
            ),
            NavigationDestination(
              icon: Icon(Icons.flag_outlined),
              selectedIcon: Icon(Icons.flag),
              label: 'Objetivos',
            ),
          ],
        ),
      ),
    );
  }
}
