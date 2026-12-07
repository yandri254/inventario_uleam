import '../domain/movimiento_inventario.dart';
import '../domain/transacciones_repository.dart';
import 'transacciones_remote_datasource.dart';

class TransaccionesRepositoryImpl implements TransaccionesRepository {
  final TransaccionesRemoteDataSource _dataSource;
  TransaccionesRepositoryImpl(this._dataSource);

  @override
  Future<List<MovimientoInventario>> getMovimientos() =>
      _dataSource.fetchMovimientos();

  @override
  Future<void> registrarMovimiento({
    required String categoriaId,
    required String productoId,
    required String tipo,
    required int cantidad,
    String? observacion,
  }) {
    return _dataSource.insertMovimiento(
      categoriaId: categoriaId,
      productoId: productoId,
      tipo: tipo,
      cantidad: cantidad,
      observacion: observacion,
    );
  }
}