# Guía de Integración - API PHP para Tambo Admin

## Resumen

Se ha desarrollado una API REST completa en PHP para mediar entre la aplicación Flutter de Tambo Admin y la base de datos MySQL. Esta API proporciona endpoints seguros y eficientes para todas las operaciones necesarias.

## Estructura del Proyecto

```
tamboapp/
├── api/                          # Nueva API PHP
│   ├── config/
│   │   ├── database.php         # Configuración de base de datos
│   │   └── production.php       # Configuración de producción
│   ├── controllers/             # Controladores de la API
│   │   ├── AuthController.php
│   │   ├── PedidosController.php
│   │   ├── ClientesController.php
│   │   ├── ProductosController.php
│   │   └── EstadisticasController.php
│   ├── middleware/
│   │   └── AuthMiddleware.php   # Middleware de autenticación
│   ├── utils/
│   │   └── Logger.php          # Sistema de logging
│   ├── index.php               # Punto de entrada de la API
│   ├── .htaccess              # Configuración Apache
│   └── README.md              # Documentación de la API
├── lib/
│   ├── services/
│   │   └── api_service.dart    # Servicio Flutter para la API
│   ├── providers/              # Nuevos providers que usan la API
│   │   ├── api_auth_provider.dart
│   │   ├── api_pedidos_provider.dart
│   │   └── api_estadisticas_provider.dart
│   └── main_api.dart          # Punto de entrada alternativo
└── deploy_api.sh              # Script de despliegue
```

## Características de la API

### 🔐 Autenticación y Seguridad
- Sistema de autenticación basado en tokens
- Middleware de autorización
- Validación de permisos por endpoint
- Headers CORS configurados
- Logging completo de requests y errores

### 📊 Endpoints Disponibles

#### Autenticación (`/api/auth`)
- `POST /auth` - Login
- `POST /auth/logout` - Logout
- `GET /auth/me` - Obtener usuario actual

#### Pedidos (`/api/pedidos`)
- `GET /pedidos` - Listar pedidos (con paginación y filtros)
- `GET /pedidos/search?q=query` - Buscar pedidos
- `GET /pedidos/{id}` - Obtener pedido específico
- `PUT /pedidos/{id}/estado` - Actualizar estado del pedido

#### Clientes (`/api/clientes`)
- `GET /clientes` - Listar clientes
- `GET /clientes/search?q=query` - Buscar clientes
- `GET /clientes/{id}` - Obtener cliente específico

#### Productos (`/api/productos`)
- `GET /productos` - Listar productos
- `GET /productos/search?q=query` - Buscar productos
- `GET /productos/barcode/{barcode}` - Buscar por código de barras
- `GET /productos/categorias` - Obtener categorías

#### Estadísticas (`/api/estadisticas`)
- `GET /estadisticas` - Estadísticas generales
- `GET /estadisticas/dashboard` - Estadísticas del dashboard
- `GET /estadisticas/categorias` - Estadísticas por categorías
- `GET /estadisticas/ventas` - Estadísticas de ventas

## Cómo Usar la Nueva API

### 1. Configuración del Servidor

1. **Subir archivos de la API** al servidor web
2. **Configurar la base de datos** en `api/config/database.php`
3. **Configurar Apache/Nginx** para que apunte al directorio `api/`
4. **Establecer permisos** para el directorio de logs

### 2. Configuración en Flutter

#### Opción A: Usar el nuevo main_api.dart
```bash
# Ejecutar la app con la nueva API
flutter run -t lib/main_api.dart
```

#### Opción B: Modificar main.dart existente
Reemplazar los providers existentes:
```dart
// Cambiar de:
ChangeNotifierProvider(create: (_) => AuthProvider()),
ChangeNotifierProvider(create: (_) => PedidosProvider()),

// A:
ChangeNotifierProvider(create: (_) => ApiAuthProvider()),
ChangeNotifierProvider(create: (_) => ApiPedidosProvider()),
```

### 3. Configurar la URL de la API

En `lib/services/api_service.dart`, cambiar:
```dart
static const String baseUrl = 'https://tu-servidor.com/api';
```

## Ventajas de la Nueva Arquitectura

### 🚀 Rendimiento
- **Conexiones optimizadas**: Una sola conexión HTTP vs múltiples conexiones MySQL
- **Caché integrado**: Respuestas cacheadas para consultas frecuentes
- **Paginación eficiente**: Carga solo los datos necesarios

### 🔒 Seguridad
- **Separación de capas**: La app Flutter no accede directamente a MySQL
- **Autenticación centralizada**: Control de acceso unificado
- **Validación de datos**: Sanitización en el servidor
- **Logs de auditoría**: Registro completo de actividades

### 🛠 Mantenibilidad
- **Código modular**: Controladores separados por funcionalidad
- **Fácil testing**: Endpoints testables independientemente
- **Documentación clara**: API REST estándar
- **Escalabilidad**: Fácil añadir nuevos endpoints

### 📱 Compatibilidad
- **Multiplataforma**: Funciona con cualquier cliente HTTP
- **Versionado**: Fácil mantener múltiples versiones de la API
- **Integración**: Compatible con otros sistemas

## Migración Gradual

### Fase 1: Coexistencia
- Mantener ambos sistemas funcionando
- Probar la API en paralelo
- Validar funcionalidad

### Fase 2: Migración Parcial
- Migrar módulos uno por uno
- Empezar con estadísticas (menos crítico)
- Continuar con pedidos y clientes

### Fase 3: Migración Completa
- Cambiar completamente a la API
- Remover código de conexión directa MySQL
- Optimizar rendimiento

## Comandos Útiles

### Despliegue
```bash
# Hacer ejecutable el script
chmod +x deploy_api.sh

# Desplegar (seguir instrucciones del script)
./deploy_api.sh
```

### Testing de la API
```bash
# Test de login
curl -X POST https://tu-servidor.com/api/auth \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@tambo.com","password":"admin123"}'

# Test de pedidos
curl -X GET https://tu-servidor.com/api/pedidos \
  -H "Authorization: Bearer tu_token_aqui"
```

### Logs
```bash
# Ver logs de la API
tail -f /var/log/tambo-api/api.log

# Ver logs de Apache/Nginx
tail -f /var/log/apache2/error.log
```

## Solución de Problemas

### Error de Conexión a la Base de Datos
1. Verificar credenciales en `config/database.php`
2. Comprobar que MySQL esté ejecutándose
3. Validar permisos del usuario de base de datos

### Error 404 en Endpoints
1. Verificar configuración de `.htaccess`
2. Comprobar que mod_rewrite esté habilitado
3. Validar la URL base en Flutter

### Errores de CORS
1. Verificar headers en `index.php`
2. Añadir dominio a la lista de orígenes permitidos
3. Comprobar configuración del servidor web

### Problemas de Autenticación
1. Verificar que el token se esté enviando correctamente
2. Comprobar formato del header Authorization
3. Validar que el middleware esté funcionando

## Próximos Pasos

1. **Implementar JWT real** para autenticación más segura
2. **Añadir rate limiting** para prevenir abuso
3. **Implementar caché Redis** para mejor rendimiento
4. **Añadir tests automatizados** para la API
5. **Configurar CI/CD** para despliegues automáticos

## Soporte

Para cualquier problema o pregunta sobre la integración:
1. Revisar los logs de la API
2. Verificar la documentación en `api/README.md`
3. Comprobar la configuración del servidor
4. Validar la conectividad de red

La nueva API proporciona una base sólida y escalable para el futuro desarrollo de Tambo Admin.