import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_theme.dart';

class DiagnosticoPermisosScreen extends StatefulWidget {
  const DiagnosticoPermisosScreen({super.key});

  @override
  State<DiagnosticoPermisosScreen> createState() =>
      _DiagnosticoPermisosScreenState();
}

class _DiagnosticoPermisosScreenState extends State<DiagnosticoPermisosScreen> {
  Map<Permission, PermissionStatus> _permisos = {};
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _verificarPermisos();
  }

  Future<void> _verificarPermisos() async {
    setState(() => _cargando = true);

    final permisos = [
      Permission.camera,
      Permission.phone,
      Permission.microphone,
      Permission.photos,
    ];

    final Map<Permission, PermissionStatus> estados = {};

    for (final permiso in permisos) {
      estados[permiso] = await permiso.status;
    }

    setState(() {
      _permisos = estados;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnóstico de Permisos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _verificarPermisos,
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(),
                  const SizedBox(height: 16),
                  _buildPermisosCard(),
                  const SizedBox(height: 16),
                  _buildAccionesCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Información del Sistema',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Plataforma', Theme.of(context).platform.name),
            _buildInfoRow('App', 'Tambo Admin v1.0.0'),
            _buildInfoRow('Bundle ID', 'com.tambo.admin'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$titulo:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(valor),
          ),
        ],
      ),
    );
  }

  Widget _buildPermisosCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.security, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Estado de Permisos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._permisos.entries
                .map((entry) => _buildPermisoRow(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildPermisoRow(Permission permiso, PermissionStatus estado) {
    final nombre = _getNombrePermiso(permiso);
    final color = _getColorEstado(estado);
    final icono = _getIconoEstado(estado);
    final descripcion = _getDescripcionEstado(estado);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icono, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  descripcion,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (estado != PermissionStatus.granted)
            TextButton(
              onPressed: () => _solicitarPermiso(permiso),
              child: const Text('Solicitar'),
            ),
        ],
      ),
    );
  }

  Widget _buildAccionesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.build, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Acciones de Solución',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildAccionButton(
              'Solicitar Todos los Permisos',
              Icons.security,
              _solicitarTodosLosPermisos,
            ),
            const SizedBox(height: 8),
            _buildAccionButton(
              'Abrir Configuración del Sistema',
              Icons.settings,
              openAppSettings,
            ),
            const SizedBox(height: 8),
            _buildAccionButton(
              'Probar Cámara',
              Icons.camera_alt,
              _probarCamara,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccionButton(
      String texto, IconData icono, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icono),
        label: Text(texto),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  String _getNombrePermiso(Permission permiso) {
    switch (permiso) {
      case Permission.camera:
        return 'Cámara';
      case Permission.phone:
        return 'Teléfono';
      case Permission.microphone:
        return 'Micrófono';
      case Permission.photos:
        return 'Fotos';
      default:
        return permiso.toString();
    }
  }

  Color _getColorEstado(PermissionStatus estado) {
    switch (estado) {
      case PermissionStatus.granted:
        return AppTheme.successColor;
      case PermissionStatus.denied:
        return AppTheme.warningColor;
      case PermissionStatus.permanentlyDenied:
        return AppTheme.errorColor;
      case PermissionStatus.restricted:
        return AppTheme.errorColor;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconoEstado(PermissionStatus estado) {
    switch (estado) {
      case PermissionStatus.granted:
        return Icons.check_circle;
      case PermissionStatus.denied:
        return Icons.warning;
      case PermissionStatus.permanentlyDenied:
        return Icons.block;
      case PermissionStatus.restricted:
        return Icons.lock;
      default:
        return Icons.help;
    }
  }

  String _getDescripcionEstado(PermissionStatus estado) {
    switch (estado) {
      case PermissionStatus.granted:
        return 'Permiso concedido ✅';
      case PermissionStatus.denied:
        return 'Permiso denegado - Se puede solicitar';
      case PermissionStatus.permanentlyDenied:
        return 'Permiso denegado permanentemente - Ir a Configuración';
      case PermissionStatus.restricted:
        return 'Permiso restringido por el sistema';
      default:
        return 'Estado desconocido';
    }
  }

  Future<void> _solicitarPermiso(Permission permiso) async {
    final resultado = await permiso.request();
    await _verificarPermisos();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Permiso ${_getNombrePermiso(permiso)}: ${_getDescripcionEstado(resultado)}'),
          backgroundColor: _getColorEstado(resultado),
        ),
      );
    }
  }

  Future<void> _solicitarTodosLosPermisos() async {
    final permisos = [
      Permission.camera,
      Permission.phone,
      Permission.microphone,
      Permission.photos
    ];
    await permisos.request();
    await _verificarPermisos();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permisos solicitados. Revisa el estado arriba.'),
          backgroundColor: AppTheme.primaryColor,
        ),
      );
    }
  }

  Future<void> _probarCamara() async {
    final estado = await Permission.camera.status;

    if (estado == PermissionStatus.granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Cámara disponible. Puedes usar el escáner.'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '❌ Cámara no disponible: ${_getDescripcionEstado(estado)}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }
}
