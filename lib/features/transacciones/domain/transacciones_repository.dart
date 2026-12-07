import 'movimiento_inventario.dart';

abstract class TransaccionesRepository {
  Future<List<MovimientoInventario>> getMovimientos();
  Future<void> registrarMovimiento({
    required String categoriaId,
    required String productoId,
    required String tipo,
    required int cantidad,
    String? observacion,
  });
}