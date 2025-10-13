import 'package:flutter/material.dart';
import 'package:tambo_admin/screens/reparto_screen.dart';
import 'package:tambo_admin/screens/reparto_mapa_screen.dart';

class AccesoRepartidorScreen extends StatelessWidget {
  const AccesoRepartidorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acceso Repartidor'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text('Ver pedidos de reparto'),
                subtitle: const Text('Accede al listado y gestiona entregas'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RepartoScreen()),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.map),
                title: const Text('Ver mapa de reparto'),
                subtitle:
                    const Text('Consulta localización y planifica rutas'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RepartoMapaScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}