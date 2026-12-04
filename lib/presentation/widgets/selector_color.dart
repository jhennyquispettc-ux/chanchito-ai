import 'package:flutter/material.dart';

const List<String> coloresParticipante = [
  '#00897B',
  '#FB8C00',
  '#3949AB',
  '#D81B60',
  '#8E24AA',
  '#43A047',
  '#1E88E5',
  '#6D4C41',
];

Color convertirColor(String hex) {
  return Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
}

class SelectorColor extends StatelessWidget {
  final String colorSeleccionado;
  final List<String> coloresOcupados;
  final ValueChanged<String> seleccionar;

  const SelectorColor({
    super.key,
    required this.colorSeleccionado,
    required this.coloresOcupados,
    required this.seleccionar,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: coloresParticipante.map(_crearCirculo).toList(),
    );
  }

  Widget _crearCirculo(String hex) {
    final bool ocupado = coloresOcupados.contains(hex);
    final bool elegido = hex == colorSeleccionado;

    return GestureDetector(
      onTap: ocupado ? null : () => seleccionar(hex),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        width: elegido ? 44 : 36,
        height: elegido ? 44 : 36,
        decoration: BoxDecoration(
          color: convertirColor(hex).withValues(alpha: ocupado ? 0.25 : 1),
          shape: BoxShape.circle,
          border: elegido ? Border.all(color: Colors.black87, width: 3) : null,
        ),
        child: elegido
            ? const Icon(Icons.check, color: Colors.white)
            : ocupado
            ? const Icon(Icons.block, color: Colors.white, size: 16)
            : null,
      ),
    );
  }
}
