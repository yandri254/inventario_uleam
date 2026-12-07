import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../maestros/presentation/maestros_viewmodel.dart';
import 'transacciones_viewmodel.dart';

class CrearMovimientoScreen extends StatefulWidget {
  const CrearMovimientoScreen({super.key});

  @override
  State<CrearMovimientoScreen> createState() => _CrearMovimientoScreenState();
}

class _CrearMovimientoScreenState extends State<CrearMovimientoScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _categoriaId;
  String? _productoId;
  String _tipo = 'ENTRADA';
  final _cantidadCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final maestrosVM = context.read<MaestrosViewModel>();
      maestrosVM.cargarCategorias();
      maestrosVM.cargarProductos();
    });
  }

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final transVM = context.read<TransaccionesViewModel>();
    final ok = await transVM.crearMovimiento(
      categoriaId: _categoriaId!,
      productoId: _productoId!,
      tipo: _tipo,
      cantidad: int.parse(_cantidadCtrl.text),
      observacion: _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
    );
    if (mounted) {
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Movimiento registrado en la nube')),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(transVM.errorMessage ?? 'Error al guardar')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maestrosVM = context.watch<MaestrosViewModel>();
    final transVM = context.watch<TransaccionesViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Movimiento')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _categoriaId,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                    ),
                    items: maestrosVM.categorias
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre)))
                        .toList(),
                    onChanged: (v) => setState(() => _categoriaId = v),
                    validator: (v) => v == null ? 'Seleccione una categoría' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _productoId,
                    decoration: const InputDecoration(
                      labelText: 'Producto',
                      border: OutlineInputBorder(),
                    ),
                    items: maestrosVM.productos
                        .map((p) => DropdownMenuItem(value: p.id, child: Text(p.nombre)))
                        .toList(),
                    onChanged: (v) => setState(() => _productoId = v),
                    validator: (v) => v == null ? 'Seleccione un producto' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _tipo,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de Movimiento',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'ENTRADA', child: Text('ENTRADA DE STOCK')),
                      DropdownMenuItem(value: 'SALIDA', child: Text('SALIDA DE STOCK')),
                    ],
                    onChanged: (v) => setState(() => _tipo = v!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cantidadCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Cantidad',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n <= 0) return 'Ingrese una cantidad mayor a 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _obsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Observación (opcional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: transVM.isSaving ? null : _guardar,
                      icon: const Icon(Icons.save),
                      label: Text(transVM.isSaving ? 'Guardando...' : 'Guardar Movimiento'),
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