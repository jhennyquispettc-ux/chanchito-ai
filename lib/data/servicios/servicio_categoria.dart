import 'package:chanchito_ai/data/servicios/api.dart';
import 'package:chanchito_ai/models/modelo_categoria.dart';

class ServicioCategoria {
  Future<List<ModeloCategoria>> obtenerCategoriasPorTipo(bool esIngreso) async {
    final List<dynamic> datos = await Api.obtener('/categorias', {
      'esIngreso': esIngreso ? '1' : '0',
    });
    return datos.map((fila) => ModeloCategoria.fromMap(fila)).toList();
  }

  Future<List<ModeloCategoria>> obtenerCategorias() async {
    final List<dynamic> datos = await Api.obtener('/categorias');
    return datos.map((fila) => ModeloCategoria.fromMap(fila)).toList();
  }

  Future<int> insertarCategoria(ModeloCategoria categoria) async {
    final Map<String, dynamic> datos = await Api.enviar(
      '/categorias',
      categoria.toMap(),
    );
    return datos['id'];
  }

  Future<void> actualizarCategoria(ModeloCategoria categoria) async {
    await Api.actualizar(
      '/categorias/${categoria.idCategoria}',
      categoria.toMap(),
    );
  }

  Future<void> eliminarCategoria(ModeloCategoria categoria) async {
    await Api.eliminar('/categorias/${categoria.idCategoria}');
  }
}
