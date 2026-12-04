import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';

const String _borde =
    'stroke="#2E1F28" stroke-opacity="0.3" stroke-width="1.5"';

const Map<String, String> disenosAccesorios = {
  'Moño':
      '<path d="M0 84 L-22 73 Q-26 84 -22 95 Z M0 84 L22 73 Q26 84 22 95 Z" fill="COLOR" $_borde/>'
      '<circle cx="0" cy="84" r="6" fill="COLOR" $_borde/>',
  'Corbata':
      '<path d="M-7 76 L7 76 L5 86 L-5 86 Z" fill="COLOR" $_borde/>'
      '<path d="M-5 86 L5 86 L11 100 L0 108 L-11 100 Z" fill="COLOR" $_borde/>',
  'Lazo':
      '<g transform="translate(28 -44) rotate(-15)">'
      '<path d="M0 0 L-17 -11 L-17 11 Z M0 0 L17 -11 L17 11 Z" fill="COLOR" $_borde/>'
      '<circle r="5" fill="COLOR" $_borde/></g>',
  'Lentes':
      '<g fill="none" stroke="COLOR" stroke-width="3.5">'
      '<circle cx="-21" cy="4" r="12"/><circle cx="21" cy="4" r="12"/>'
      '<path d="M-9 3 Q0 -3 9 3"/></g>',
};

class ChanchitoPersonaje extends StatelessWidget {
  final ModeloParticipante participante;
  final String cara;
  final double alto;

  const ChanchitoPersonaje({
    super.key,
    required this.participante,
    this.cara = 'sonrie',
    this.alto = 90,
  });

  String crearAccesorios() {
    final String dibujos = participante.accesorios
        .map((a) => disenosAccesorios[a] ?? '')
        .join()
        .replaceAll('COLOR', participante.color);
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-95 -100 190 210">$dibujos</svg>';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: alto,
      width: alto * 190 / 210,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            'assets/personajes/${participante.personaje}_$cara.svg',
          ),
          SvgPicture.string(crearAccesorios()),
        ],
      ),
    );
  }
}
