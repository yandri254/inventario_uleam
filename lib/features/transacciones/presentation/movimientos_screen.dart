import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../auth/presentation/auth_viewmodel.dart';
import '../../maestros/presentation/maestros_viewmodel.dart';
import 'transacciones_viewmodel.dart';

class MovimientosScreen extends StatefulWidget {
  const MovimientosScreen({super.key});

  @override
  State<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends State<MovimientosScreen> {
 @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TransaccionesViewModel>().cargarMovimientos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransaccionesViewModel>();
    final authVM = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimientos de Inventario'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: () => vm.cargarMovimientos(),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => authVM.signOut(),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text('Usuario Autenticado'),
              accountEmail: Text(authVM.userEmail ?? ''),
              currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: const Text('Movimientos'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Categorías'),
              onTap: () {
                Navigator.pop(context);
                context.push('/categorias');
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('Productos'),
              onTap: () {
                Navigator.pop(context);
                context.push('/productos');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Cerrar Sesión'),
              onTap: () => authVM.signOut(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/movimientos/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Registrar Movimiento'),
      ),
      body: switch (vm.status) {
        DataStatus.initial || DataStatus.loading => const LoadingStateWidget(),
        DataStatus.empty => EmptyStateWidget(
            message: 'Aún no hay movimientos registrados.',
            onRefresh: vm.cargarMovimientos,
          ),
        DataStatus.error => ErrorRetryWidget(
            errorMessage: vm.errorMessage ?? 'Error al cargar movimientos',
            onRetry: vm.cargarMovimientos,
          ),
        DataStatus.loaded => ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: vm.movimientos.length,
            itemBuilder: (_, i) {
              final mov = vm.movimientos[i];
              final isEntrada = mov.tipo == 'ENTRADA';
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isEntrada ? Colors.green.shade100 : Colors.orange.shade100,
                    child: Icon(
                      isEntrada ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isEntrada ? Colors.green : Colors.orange,
                    ),
                  ),
                  title: Text('${mov.productoNombre ?? "Producto"} (${mov.tipo})'),
                  subtitle: Text(
                    'Categoría: ${mov.categoriaNombre ?? "N/A"}\n'
                    'Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(mov.fecha.toLocal())}',
                  ),
                  trailing: Text(
                    '${isEntrada ? "+" : "-"}${mov.cantidad}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isEntrada ? Colors.green : Colors.orange,
                    ),
                  ),
                  onTap: () => context.push('/movimientos/detalle/${mov.id}'),
                ),
              );
            },
          ),
      },
    );
  }
}