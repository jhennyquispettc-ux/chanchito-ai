import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_login.dart';
import 'package:chanchito_ai/presentation/tema.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';

class Login extends GetView<ControladorLogin> {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/personajes/rosa_sonrie.svg',
                        height: 110,
                      ),
                      SvgPicture.asset(
                        'assets/personajes/salmon_sonrie.svg',
                        height: 110,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Chanchito AI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: azulNoche,
                    ),
                  ),
                  Text(
                    controller.esRegistro.value
                        ? 'Crea tu cuenta'
                        : 'Entra a tu cuenta',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: controller.usuario,
                    decoration: const InputDecoration(
                      labelText: 'Usuario',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller.clave,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Clave',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                  if (controller.esRegistro.value) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller.nombre,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(
                          Icons.face,
                          color: convertirColor(controller.color.value),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SelectorColor(
                      colorSeleccionado: controller.color.value,
                      coloresOcupados: const [],
                      seleccionar: controller.seleccionarColor,
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: controller.cargando.value
                        ? null
                        : controller.autenticar,
                    style: FilledButton.styleFrom(
                      backgroundColor: rosaChanchito,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      controller.esRegistro.value ? 'Crear cuenta' : 'Entrar',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: controller.cambiarModo,
                    child: Text(
                      controller.esRegistro.value
                          ? 'Ya tengo cuenta'
                          : '¿No tienes cuenta? Crear cuenta',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
