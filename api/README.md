# API REST Tambo Admin

API REST en PHP para la aplicación de administración de pedidos de supermercado Tambo.

## Configuración

### Requisitos
- PHP 7.4 o superior
- MySQL 5.7 o superior
- Apache con mod_rewrite habilitado
- Extensiones PHP: PDO, PDO_MySQL

### Instalación
1. Copiar la carpeta `api` al servidor web
2. Configurar la base de datos en `config/database.php`
3. Asegurar que Apache tenga mod_rewrite habilitado
4. Configurar permisos de escritura si es necesario

## Endpoints

### Autenticación

#### POST /api/auth
Iniciar sesión
```json
{
  "email": "usuario@ejemplo.com",
  "password": "admin123"
}
```

#### POST /api/auth/logout
Cerrar sesión

#### GET /api/auth/me
Obtener información del usuario actual

### Pedidos

#### GET /api/pedidos
Obtener lista de pedidos
- Parámetros: `page`, `limit`, `estado`, `fecha_inicio`, `fecha_fin`

#### GET /api/pedidos/search?q=término
Buscar pedidos

#### GET /api/pedidos/{id}
Obtener pedido específico

#### PUT /api/pedidos/{id}/estado
Actualizar estado del pedido
```json
{
  "estado": "preparando|listo_recogida|en_reparto|entregado|cancelado"
}
```

### Clientes

#### GET /api/clientes
Obtener lista de clientes
- Parámetros: `page`, `limit`, `activo`

#### GET /api/clientes/search?q=término
Buscar clientes

#### GET /api/clientes/{id}
Obtener cliente específico

#### POST /api/clientes
Crear nuevo cliente
```json
{
  "nombre": "Juan",
  "apellidos": "Pérez",
  "email": "juan@ejemplo.com",
  "telefono": "123456789",
  "direccion": "Calle Principal 123",
  "ciudad": "Madrid",
  "codigo_postal": "28001",
  "provincia": "Madrid"
}
```

#### PUT /api/clientes/{id}
Actualizar cliente

#### DELETE /api/clientes/{id}
Desactivar cliente

### Productos

#### GET /api/productos
Obtener lista de productos
- Parámetros: `page`, `limit`, `categoria`, `activo`

#### GET /api/productos/search?q=término
Buscar productos

#### GET /api/productos/{id}
Obtener producto específico

#### GET /api/productos/barcode/{codigo}
Obtener producto por código de barras

#### GET /api/productos/categorias
Obtener categorías y subcategorías

#### POST /api/productos
Crear nuevo producto
```json
{
  "nombre": "Producto Ejemplo",
  "sku": "PROD001",
  "categoria": "Alimentación",
  "subcategoria": "Lácteos",
  "marca": "Marca Ejemplo",
  "precio": 2.50,
  "stock": 100,
  "stock_minimo": 10,
  "codigo_barras": "1234567890123",
  "descripcion": "Descripción del producto"
}
```

#### PUT /api/productos/{id}
Actualizar producto

#### DELETE /api/productos/{id}
Desactivar producto

### Estadísticas

#### GET /api/estadisticas
Obtener estadísticas generales
- Parámetros: `fecha_inicio`, `fecha_fin`

#### GET /api/estadisticas/dashboard
Obtener estadísticas del dashboard

#### GET /api/estadisticas/categorias
Obtener estadísticas por categorías
- Parámetros: `fecha_inicio`, `fecha_fin`

#### GET /api/estadisticas/ventas
Obtener estadísticas de ventas
- Parámetros: `periodo` (dia|semana|mes|año), `fecha_inicio`, `fecha_fin`

## Autenticación

Todas las peticiones (excepto login) requieren el header:
```
Authorization: Bearer valid_token_123
```

## Respuestas

### Formato exitoso
```json
{
  "data": {...},
  "pagination": {...} // Solo en listados
}
```

### Formato de error
```json
{
  "error": "Mensaje de error"
}
```

## Códigos de estado HTTP

- 200: Éxito
- 201: Creado
- 400: Error en la petición
- 401: No autorizado
- 404: No encontrado
- 405: Método no permitido
- 500: Error interno del servidor

## Notas de seguridad

- En producción, implementar JWT real para autenticación
- Usar HTTPS en producción
- Validar y sanitizar todas las entradas
- Implementar rate limiting
- Configurar CORS apropiadamente