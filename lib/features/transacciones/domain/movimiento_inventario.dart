class MovimientoInventario {
  final String id;
  final String categoriaId;
  final String productoId;
  final String? categoriaNombre;
  final String? productoNombre;
  final String tipo;
  final int cantidad;
  final String? observacion;
  final DateTime fecha;

  MovimientoInventario({
    required this.id,
    required this.categoriaId,
    required this.productoId,
    this.categoriaNombre,
    this.productoNombre,
    required this.tipo,
    required this.cantidad,
    this.observacion,
    required this.fecha,
  });

  factory MovimientoInventario.fromJson(Map<String, dynamic> json) {
    return MovimientoInventario(
      id: json['id'] as String,
      categoriaId: json['categoria_id'] as String,
      productoId: json['producto_id'] as String,
      categoriaNombre: json['categorias']?['nombre'] as String?,
      productoNombre: json['productos']?['nombre'] as String?,
      tipo: json['tipo'] as String,
      cantidad: (json['cantidad'] as num).toInt(),
      observacion: json['observacion'] as String?,
      fecha: DateTime.parse(json['fecha'] as String),
    );
  }
}