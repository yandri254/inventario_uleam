import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/movimiento_inventario.dart';

class TransaccionesRemoteDataSource {
  final SupabaseClient _client;
  TransaccionesRemoteDataSource(this._client);

  Future<List<MovimientoInventario>> fetchMovimientos() async {
    final response = await _client
        .from('movimientos_inventario')
        .select('*, categorias(nombre), productos(nombre)')
        .order('fecha', ascending: false);
    return (response as List)
        .map((e) => MovimientoInventario.fromJson(e))
        .toList();
  }

  Future<void> insertMovimiento({
    required String categoriaId,
    required String productoId,
    required String tipo,
    required int cantidad,
    String? observacion,
  }) async {
    await _client.from('movimientos_inventario').insert({
      'categoria_id': categoriaId,
      'producto_id': productoId,
      'tipo': tipo,
      'cantidad': cantidad,
      'observacion': observacion,
    });
  }
}