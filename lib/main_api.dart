import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tambo_admin/providers/api_auth_provider.dart';
import 'package:tambo_admin/providers/api_pedidos_provider.dart';
import 'package:tambo_admin/providers/api_estadisticas_provider.dart';
import 'package:tambo_admin/screens/login_screen.dart';
import 'package:tambo_admin/screens/home_screen.dart';
import 'package:tambo_admin/services/api_service.dart';

void main() {
  // Activar modo debug para ver las trazas
  ApiService().setDebugMode(true);
  runApp(const TamboApiApp());
}

class TamboApiApp extends StatelessWidget {
  const TamboApiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApiAuthProvider()),
        ChangeNotifierProvider(create: (_) => ApiPedidosProvider()),
        ChangeNotifierProvider(create: (_) => ApiEstadisticasProvider()),
      ],
      child: MaterialApp(
        title: 'Tambo Admin - API Version',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1976D2),
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1976D2),
            foregroundColor: Colors.white,
            elevation: 2,
          ),
          cardTheme: CardTheme(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1976D2),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ApiAuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Verificando autenticación...'),
                ],
              ),
            ),
          );
        }

        if (authProvider.isAuthenticated) {
          return const HomeScreen(); 
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}