import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/router/app_router.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/presentation/auth_viewmodel.dart';
import 'features/maestros/data/maestros_remote_datasource.dart';
import 'features/maestros/data/maestros_repository_impl.dart';
import 'features/maestros/presentation/maestros_viewmodel.dart';
import 'features/transacciones/data/transacciones_remote_datasource.dart';
import 'features/transacciones/data/transacciones_repository_impl.dart';
import 'features/transacciones/presentation/transacciones_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
  );

  final supabaseClient = Supabase.instance.client;

  final authRepository = AuthRepositoryImpl(supabaseClient);
  final authViewModel = AuthViewModel(authRepository);

  final maestrosDataSource = MaestrosRemoteDataSource(supabaseClient);
  final maestrosRepository = MaestrosRepositoryImpl(maestrosDataSource);

  final transaccionesDataSource = TransaccionesRemoteDataSource(supabaseClient);
  final transaccionesRepository = TransaccionesRepositoryImpl(transaccionesDataSource);

  final router = AppRouter.createRouter(authViewModel);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authViewModel),
        ChangeNotifierProvider(create: (_) => MaestrosViewModel(maestrosRepository)),
        ChangeNotifierProvider(create: (_) => TransaccionesViewModel(transaccionesRepository)),
      ],
      child: MaterialApp.router(
        title: 'Inventario Automatizado',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
        ),
        routerConfig: router,
      ),
    ),
  );
}