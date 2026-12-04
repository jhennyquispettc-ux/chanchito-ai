import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TemaAyuda {
  final IconData icono;
  final String titulo;
  final List<String> pasos;

  const TemaAyuda(this.icono, this.titulo, this.pasos);
}

const List<TemaAyuda> temasAyuda = [
  TemaAyuda(Icons.favorite_outline, 'Primer uso', [
    'Cada uno crea su cuenta con usuario, clave, nombre y color.',
    'En Mi pareja uno genera un código de 6 dígitos y el otro lo escribe para vincularse.',
    'Ya vinculados comparten categorías, metas y presupuesto.',
  ]),
  TemaAyuda(Icons.dashboard_outlined, 'Dashboard', [
    'Muestra los ingresos, los gastos y el ahorro de los dos juntos, con gráficas por tiempo y por categoría.',
    'Arriba eligen el periodo, este mes, 3 meses, 6 meses, este año o todo.',
    'Si tienen una meta activa, aparece su avance.',
  ]),
  TemaAyuda(Icons.swap_vert, 'Ingresos y gastos', [
    'En las pestañas Ingresos y Gastos pulsen Nuevo ingreso o Nuevo gasto con el monto, la categoría y la fecha.',
    'Ven los movimientos de los dos, pero cada uno solo edita o elimina los suyos.',
    'El gasto con el que se cumplió una meta no se puede eliminar.',
  ]),
  TemaAyuda(Icons.mic_none, 'Anotar con el chanchito', [
    'El chanchito escucha y habla: díganle por ejemplo "gasté 50 en comida".',
    'Pregunta lo que falte, avisa si se pasan del presupuesto y lo anota al confirmar.',
  ]),
  TemaAyuda(Icons.flag_outlined, 'Metas', [
    'En Objetivos pulsen Nueva meta con una descripción, el monto, el aporte mensual y un icono.',
    'Solo hay una meta activa a la vez. Cuando el ahorro llega al 100 % se habilita Completar.',
  ]),
  TemaAyuda(Icons.savings_outlined, '¿Nos damos este gusto?', [
    'Escriban qué quieren comprar, cuánto cuesta y qué tan necesario es de 0 a 10.',
    'Los chanchitos responden con No ahora, Mejor espera, Con cuidado o Dale, usando lógica difusa Mamdani.',
  ]),
  TemaAyuda(Icons.label_outline, 'Categorías y reportes', [
    'Desde el menú lateral entran a Categorías y Reportes.',
    'En Reportes eligen fechas, tipo, quién lo registró y categorías, y descargan o comparten el PDF.',
  ]),
  TemaAyuda(Icons.lock_outline, 'Sus datos', [
    'Todo se guarda en el servidor, protegido con su cuenta.',
    'Pueden entrar desde otro celular con su usuario y clave.',
  ]),
];

class Ayuda extends StatelessWidget {
  const Ayuda({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Manual de uso')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              SvgPicture.asset('assets/marca/pareja.svg', height: 64),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '¿Cómo se usa Chanchito AI?',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < temasAyuda.length; i++)
            Card(
              child: ExpansionTile(
                initiallyExpanded: i == 0,
                shape: const Border(),
                leading: CircleAvatar(
                  backgroundColor: colores.secondaryContainer,
                  foregroundColor: colores.primary,
                  child: Icon(temasAyuda[i].icono),
                ),
                title: Text(
                  '${i + 1}. ${temasAyuda[i].titulo}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [
                  for (final p in temasAyuda[i].pasos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 7, right: 10),
                            child: CircleAvatar(
                              radius: 3,
                              backgroundColor: colores.secondary,
                            ),
                          ),
                          Expanded(child: Text(p)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
