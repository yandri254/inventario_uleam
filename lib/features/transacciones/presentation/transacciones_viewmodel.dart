import 'package:flutter/foundation.dart';
import '../../maestros/presentation/maestros_viewmodel.dart';
import '../domain/movimiento_inventario.dart';
import '../domain/transacciones_repository.dart';

class TransaccionesViewModel extends ChangeNotifier {
  final TransaccionesRepository _repository;
  TransaccionesViewModel(this._repository);

  DataStatus status = DataStatus.initial;
  List<MovimientoInventario> movimientos = [];
  String? errorMessage;
  bool isSaving = false;

  Future<void> cargarMovimientos() async {
    status = DataStatus.loading;
    notifyListeners();
    try {
      movimientos = await _repository.getMovimientos();
      status = movimientos.isEmpty ? DataStatus.empty : DataStatus.loaded;
    } catch (e) {
      errorMessage = e.toString();
      status = DataStatus.error;
    }
    notifyListeners();
  }

  Future<bool> crearMovimiento({
    required String categoriaId,
    required String productoId,
    required String tipo,
    required int cantidad,
    String? observacion,
  }) async {
    isSaving = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.registrarMovimiento(
        categoriaId: categoriaId,
        productoId: productoId,
        tipo: tipo,
        cantidad: cantidad,
        observacion: observacion,
      );
      isSaving = false;
      await cargarMovimientos();
      return true;
    } catch (e) {
      isSaving = false;
      errorMessage = 'Error al guardar en la nube: $e';
      notifyListeners();
      return false;
    }
  }
}