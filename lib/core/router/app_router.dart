import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_viewmodel.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/maestros/presentation/categorias_screen.dart';
import '../../features/maestros/presentation/productos_screen.dart';
import '../../features/transacciones/presentation/crear_movimiento_screen.dart';
import '../../features/transacciones/presentation/movimientos_screen.dart';

class AppRouter {
  static GoRouter createRouter(AuthViewModel authViewModel) {
    return GoRouter(
      initialLocation: '/movimientos',
      refreshListenable: authViewModel,
      redirect: (context, state) {
        final isLoggedIn = authViewModel.isAuthenticated;
        final isAuthRoute =
            state.matchedLocation == '/login' || state.matchedLocation == '/register';

        if (!isLoggedIn && !isAuthRoute) return '/login';
        if (isLoggedIn && isAuthRoute) return '/movimientos';
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (_, _) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/movimientos',
          builder: (_, _) => const MovimientosScreen(),
        ),
        GoRoute(
          path: '/movimientos/nuevo',
          builder: (_, _) => const CrearMovimientoScreen(),
        ),
        GoRoute(
          path: '/movimientos/detalle/:id',
          builder: (_, state) {
            final id = state.pathParameters['id']!;
            return Scaffold(
              appBar: AppBar(title: const Text('Detalle de Transacción')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('ID de Transacción Remota:\n$id', textAlign: TextAlign.center),
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: '/categorias',
          builder: (_, _) => const CategoriasScreen(),
        ),
        GoRoute(
          path: '/productos',
          builder: (_, _) => const ProductosScreen(),
        ),
      ],
    );
  }
}