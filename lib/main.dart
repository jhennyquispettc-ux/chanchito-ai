import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/bindings/dependencias_binding.dart';
import 'package:chanchito_ai/data/servicios/servicio_notificaciones.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/presentation/rutas/paginas.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';
import 'package:chanchito_ai/presentation/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DependenciasBinding().dependencies();
  await Get.find<ServicioNotificaciones>().inicializar();
  final bool conSesion = await Get.find<ServicioSesion>().verificarSesion();
  runApp(MainApp(rutaInicial: conSesion ? Rutas.menu : Rutas.login));
}

class MainApp extends StatelessWidget {
  final String rutaInicial;

  const MainApp({super.key, required this.rutaInicial});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Chanchito AI',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: tema,
      initialRoute: rutaInicial,
      getPages: paginas,
    );
  }
}
