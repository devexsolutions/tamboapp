import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tambo_admin/providers/api_pedidos_provider.dart';
import 'package:tambo_admin/providers/api_auth_provider.dart';
import 'package:tambo_admin/providers/api_estadisticas_provider.dart';
import 'package:tambo_admin/screens/home_screen.dart';
import 'package:tambo_admin/screens/pedido_detail_screen.dart';
import 'package:tambo_admin/screens/login_screen.dart';
import 'package:tambo_admin/theme/app_theme.dart';
import 'package:tambo_admin/services/api_service.dart';
import 'package:tambo_admin/screens/preparacion_pedido_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configurar el servicio API
  await ApiService().init();
  runApp(const TamboAdminApp());
}

class TamboAdminApp extends StatelessWidget {
  const TamboAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApiAuthProvider()),
        ChangeNotifierProvider(create: (_) => ApiPedidosProvider()),
        ChangeNotifierProvider(create: (_) => ApiEstadisticasProvider()),
      ],
      child: Consumer<ApiAuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp.router(
            title: 'Tambo Admin',
            theme: AppTheme.lightTheme,
            routerConfig: _router(authProvider),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }

  GoRouter _router(ApiAuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/login', // Cambiar de '/' a '/login'
      redirect: (context, state) {
        // Permitir acceso directo a todas las rutas sin autenticación
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/pedido/:id',
          builder: (context, state) {
            final pedidoId = int.parse(state.pathParameters['id']!);
            return PedidoDetailScreen(pedidoId: pedidoId);
          },
        ),
        // En las rutas, agregar:
        GoRoute(
          path: '/preparacion/:id',
          builder: (context, state) {
            final pedidoId = int.parse(state.pathParameters['id']!);
            return PreparacionPedidoScreen(pedidoId: pedidoId);
          },
        ),
      ],
    );
  }
}
