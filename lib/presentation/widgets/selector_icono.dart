import 'package:flutter/material.dart';

const Map<String, IconData> iconosObjetivo = {
  'casa': Icons.home,
  'auto': Icons.directions_car,
  'viaje': Icons.flight,
  'boda': Icons.diamond,
  'bebe': Icons.child_friendly,
  'estudio': Icons.school,
  'tecnologia': Icons.devices,
  'mascota': Icons.pets,
  'regalo': Icons.card_giftcard,
  'salud': Icons.health_and_safety,
  'fiesta': Icons.celebration,
  'ahorro': Icons.savings,
};

const Map<String, String> nombresIcono = {
  'casa': 'Casa',
  'auto': 'Auto',
  'viaje': 'Viaje',
  'boda': 'Boda',
  'bebe': 'Bebé',
  'estudio': 'Estudio',
  'tecnologia': 'Tecnología',
  'mascota': 'Mascota',
  'regalo': 'Regalo',
  'salud': 'Salud',
  'fiesta': 'Fiesta',
  'ahorro': 'Ahorro',
};

const Map<String, IconData> iconosCategoria = {
  'comida': Icons.restaurant,
  'transporte': Icons.directions_bus,
  'casa': Icons.home,
  'servicios': Icons.bolt,
  'estudio': Icons.school,
  'ocio': Icons.sports_esports,
  'salud': Icons.local_pharmacy,
  'ropa': Icons.checkroom,
  'mascota': Icons.pets,
  'sueldo': Icons.work,
  'extra': Icons.add_card,
  'regalo': Icons.card_giftcard,
  'otro': Icons.more_horiz,
};

const Map<String, String> nombresIconoCategoria = {
  'comida': 'Comida',
  'transporte': 'Pasaje',
  'casa': 'Casa',
  'servicios': 'Servicios',
  'estudio': 'Estudio',
  'ocio': 'Ocio',
  'salud': 'Salud',
  'ropa': 'Ropa',
  'mascota': 'Mascota',
  'sueldo': 'Sueldo',
  'extra': 'Extra',
  'regalo': 'Regalo',
  'otro': 'Otro',
};

IconData obtenerIcono(String clave) {
  return iconosObjetivo[clave] ?? Icons.flag;
}

IconData obtenerIconoCategoria(String clave) {
  return iconosCategoria[clave] ?? Icons.more_horiz;
}

class SelectorIcono extends StatelessWidget {
  final String? iconoSeleccionado;
  final ValueChanged<String> seleccionar;
  final Map<String, IconData> iconos;
  final Map<String, String> nombres;

  const SelectorIcono({
    super.key,
    required this.iconoSeleccionado,
    required this.seleccionar,
    this.iconos = iconosObjetivo,
    this.nombres = nombresIcono,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: iconos.keys
          .map((clave) => crearOpcion(context, clave))
          .toList(),
    );
  }

  Widget crearOpcion(BuildContext context, String clave) {
    final bool elegido = clave == iconoSeleccionado;
    final ColorScheme colores = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => seleccionar(clave),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: elegido ? colores.secondary : colores.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: elegido ? 1.3 : 1,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: Icon(
                iconos[clave],
                color: elegido ? Colors.white : colores.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              nombres[clave] ?? clave,
              style: TextStyle(
                fontSize: 11,
                color: elegido ? Colors.white : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
