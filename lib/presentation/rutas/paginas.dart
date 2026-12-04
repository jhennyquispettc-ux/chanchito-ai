import 'package:get/get.dart';
import 'package:chanchito_ai/application/bindings/reportes_binding.dart';
import 'package:chanchito_ai/application/bindings/mi_pareja_binding.dart';
import 'package:chanchito_ai/application/bindings/menu_binding.dart';
import 'package:chanchito_ai/application/bindings/login_binding.dart';
import 'package:chanchito_ai/application/bindings/formulario_objetivo_binding.dart';
import 'package:chanchito_ai/application/bindings/formulario_movimiento_binding.dart';
import 'package:chanchito_ai/application/bindings/chanchito_binding.dart';
import 'package:chanchito_ai/application/bindings/categorias_binding.dart';
import 'package:chanchito_ai/application/bindings/asesor_binding.dart';
import 'package:chanchito_ai/application/bindings/presupuesto_binding.dart';
import 'package:chanchito_ai/presentation/pantallas/asesor.dart';
import 'package:chanchito_ai/presentation/pantallas/ayuda.dart';
import 'package:chanchito_ai/presentation/pantallas/categorias.dart';
import 'package:chanchito_ai/presentation/pantallas/chanchito.dart';
import 'package:chanchito_ai/presentation/pantallas/formulario_movimiento.dart';
import 'package:chanchito_ai/presentation/pantallas/formulario_objetivo.dart';
import 'package:chanchito_ai/presentation/pantallas/login.dart';
import 'package:chanchito_ai/presentation/pantallas/menu.dart';
import 'package:chanchito_ai/presentation/pantallas/mi_pareja.dart';
import 'package:chanchito_ai/presentation/pantallas/presupuesto.dart';
import 'package:chanchito_ai/presentation/pantallas/reportes.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';

final List<GetPage> paginas = [
  GetPage(
    name: Rutas.login,
    page: () => const Login(),
    binding: LoginBinding(),
  ),
  GetPage(name: Rutas.menu, page: () => const Menu(), binding: MenuBinding()),
  GetPage(
    name: Rutas.formularioMovimiento,
    page: () => const FormularioMovimiento(),
    binding: FormularioMovimientoBinding(),
  ),
  GetPage(
    name: Rutas.formularioObjetivo,
    page: () => const FormularioObjetivo(),
    binding: FormularioObjetivoBinding(),
  ),
  GetPage(
    name: Rutas.miPareja,
    page: () => const MiPareja(),
    binding: MiParejaBinding(),
  ),
  GetPage(
    name: Rutas.categorias,
    page: () => const Categorias(),
    binding: CategoriasBinding(),
  ),
  GetPage(
    name: Rutas.reportes,
    page: () => const Reportes(),
    binding: ReportesBinding(),
  ),
  GetPage(
    name: Rutas.asesor,
    page: () => const Asesor(),
    binding: AsesorBinding(),
  ),
  GetPage(
    name: Rutas.chanchito,
    page: () => const Chanchito(),
    binding: ChanchitoBinding(),
  ),
  GetPage(
    name: Rutas.presupuesto,
    page: () => const Presupuesto(),
    binding: PresupuestoBinding(),
  ),
  GetPage(name: Rutas.ayuda, page: () => const Ayuda()),
];
