<?php
require_once 'config/database.php';

class ProductosController {
    private $db;

    public function __construct() {
        $this->db = getDB();
    }

    public function handleRequest($method, $path_parts) {
        // Validar autenticación
        $token = getAuthToken();
        if (!validateToken($token)) {
            errorResponse('Token inválido', 401);
        }

        switch ($method) {
            case 'GET':
                if (empty($path_parts[0])) {
                    $this->getAllProductos();
                } elseif ($path_parts[0] === 'search') {
                    $this->searchProductos();
                } elseif ($path_parts[0] === 'categorias') {
                    $this->getCategorias();
                } elseif ($path_parts[0] === 'barcode' && !empty($path_parts[1])) {
                    $this->getProductoByBarcode($path_parts[1]);
                } else {
                    $this->getProductoById($path_parts[0]);
                }
                break;
            case 'POST':
                $this->createProducto();
                break;
            case 'PUT':
                if (!empty($path_parts[0])) {
                    $this->updateProducto($path_parts[0]);
                }
                break;
            case 'DELETE':
                if (!empty($path_parts[0])) {
                    $this->deleteProducto($path_parts[0]);
                }
                break;
            default:
                errorResponse('Método no permitido', 405);
        }
    }

    private function getAllProductos() {
        try {
            $page = $_GET['page'] ?? 1;
            $limit = $_GET['limit'] ?? 20;
            $categoria = $_GET['categoria'] ?? null;
            $activo = $_GET['activo'] ?? null;

            $offset = ($page - 1) * $limit;

            $where_conditions = [];
            $params = [];

            if ($categoria) {
                $where_conditions[] = "categoria = ?";
                $params[] = $categoria;
            }

            if ($activo !== null) {
                $where_conditions[] = "activo = ?";
                $params[] = $activo;
            }

            $where_clause = !empty($where_conditions) ? 'WHERE ' . implode(' AND ', $where_conditions) : '';

            // Consulta principal
            $sql = "
                SELECT 
                    id_producto,
                    nombre,
                    sku,
                    categoria,
                    subcategoria,
                    marca,
                    precio,
                    stock,
                    stock_minimo,
                    codigo_barras,
                    descripcion,
                    activo,
                    fecha_creacion,
                    fecha_actualizacion
                FROM azu_productos
                $where_clause
                ORDER BY nombre ASC
                LIMIT ? OFFSET ?
            ";

            $params[] = $limit;
            $params[] = $offset;

            $stmt = $this->db->prepare($sql);
            $stmt->execute($params);
            $productos = $stmt->fetchAll();

            // Contar total de productos
            $count_sql = "SELECT COUNT(*) as total FROM azu_productos $where_clause";
            $count_params = array_slice($params, 0, -2); // Remover limit y offset
            $count_stmt = $this->db->prepare($count_sql);
            $count_stmt->execute($count_params);
            $total = $count_stmt->fetch()['total'];

            jsonResponse([
                'productos' => $productos,
                'pagination' => [
                    'current_page' => (int)$page,
                    'per_page' => (int)$limit,
                    'total' => (int)$total,
                    'total_pages' => ceil($total / $limit)
                ]
            ]);

        } catch (Exception $e) {
            errorResponse('Error al obtener productos: ' . $e->getMessage(), 500);
        }
    }

    private function searchProductos() {
        try {
            $query = $_GET['q'] ?? '';
            
            if (empty($query)) {
                errorResponse('Parámetro de búsqueda requerido');
            }

            $sql = "
                SELECT 
                    id_producto,
                    nombre,
                    sku,
                    categoria,
                    subcategoria,
                    marca,
                    precio,
                    stock,
                    stock_minimo,
                    codigo_barras,
                    descripcion,
                    activo,
                    fecha_creacion,
                    fecha_actualizacion
                FROM azu_productos
                WHERE 
                    nombre LIKE ? OR
                    sku LIKE ? OR
                    codigo_barras LIKE ? OR
                    marca LIKE ?
                ORDER BY nombre ASC
                LIMIT 50
            ";

            $search_term = "%$query%";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$search_term, $search_term, $search_term, $search_term]);
            $productos = $stmt->fetchAll();

            jsonResponse(['productos' => $productos]);

        } catch (Exception $e) {
            errorResponse('Error en la búsqueda de productos: ' . $e->getMessage(), 500);
        }
    }

    private function getProductoById($id) {
        try {
            $sql = "
                SELECT 
                    id_producto,
                    nombre,
                    sku,
                    categoria,
                    subcategoria,
                    marca,
                    precio,
                    stock,
                    stock_minimo,
                    codigo_barras,
                    descripcion,
                    activo,
                    fecha_creacion,
                    fecha_actualizacion
                FROM azu_productos
                WHERE id_producto = ?
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id]);
            $producto = $stmt->fetch();

            if (!$producto) {
                errorResponse('Producto no encontrado', 404);
            }

            // Obtener estadísticas de ventas del producto
            $producto['estadisticas_ventas'] = $this->getEstadisticasVentasProducto($id);

            jsonResponse($producto);

        } catch (Exception $e) {
            errorResponse('Error al obtener producto: ' . $e->getMessage(), 500);
        }
    }

    private function getProductoByBarcode($barcode) {
        try {
            $sql = "
                SELECT 
                    id_producto,
                    nombre,
                    sku,
                    categoria,
                    subcategoria,
                    marca,
                    precio,
                    stock,
                    stock_minimo,
                    codigo_barras,
                    descripcion,
                    activo
                FROM azu_productos
                WHERE codigo_barras = ? AND activo = 1
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$barcode]);
            $producto = $stmt->fetch();

            if (!$producto) {
                errorResponse('Producto no encontrado', 404);
            }

            jsonResponse($producto);

        } catch (Exception $e) {
            errorResponse('Error al obtener producto por código de barras: ' . $e->getMessage(), 500);
        }
    }

    private function getCategorias() {
        try {
            $sql = "
                SELECT 
                    categoria,
                    COUNT(*) as total_productos,
                    SUM(CASE WHEN activo = 1 THEN 1 ELSE 0 END) as productos_activos,
                    AVG(precio) as precio_promedio
                FROM azu_productos
                GROUP BY categoria
                ORDER BY categoria ASC
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute();
            $categorias = $stmt->fetchAll();

            // También obtener subcategorías
            $sql_sub = "
                SELECT 
                    categoria,
                    subcategoria,
                    COUNT(*) as total_productos
                FROM azu_productos
                WHERE subcategoria IS NOT NULL AND subcategoria != ''
                GROUP BY categoria, subcategoria
                ORDER BY categoria ASC, subcategoria ASC
            ";

            $stmt_sub = $this->db->prepare($sql_sub);
            $stmt_sub->execute();
            $subcategorias = $stmt_sub->fetchAll();

            jsonResponse([
                'categorias' => $categorias,
                'subcategorias' => $subcategorias
            ]);

        } catch (Exception $e) {
            errorResponse('Error al obtener categorías: ' . $e->getMessage(), 500);
        }
    }

    private function createProducto() {
        try {
            $input = json_decode(file_get_contents('php://input'), true);
            
            $required_fields = ['nombre', 'sku', 'categoria', 'precio'];
            foreach ($required_fields as $field) {
                if (!isset($input[$field]) || empty($input[$field])) {
                    errorResponse("El campo $field es requerido");
                }
            }

            // Verificar que el SKU no exista
            $stmt = $this->db->prepare("SELECT id_producto FROM azu_productos WHERE sku = ?");
            $stmt->execute([$input['sku']]);
            if ($stmt->fetch()) {
                errorResponse('El SKU ya está registrado');
            }

            $sql = "
                INSERT INTO azu_productos (
                    nombre, sku, categoria, subcategoria, marca, precio, 
                    stock, stock_minimo, codigo_barras, descripcion, 
                    activo, fecha_creacion
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, NOW())
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([
                $input['nombre'],
                $input['sku'],
                $input['categoria'],
                $input['subcategoria'] ?? null,
                $input['marca'] ?? null,
                $input['precio'],
                $input['stock'] ?? 0,
                $input['stock_minimo'] ?? 0,
                $input['codigo_barras'] ?? null,
                $input['descripcion'] ?? null
            ]);

            $producto_id = $this->db->lastInsertId();

            jsonResponse([
                'success' => true,
                'message' => 'Producto creado correctamente',
                'producto_id' => $producto_id
            ], 201);

        } catch (Exception $e) {
            errorResponse('Error al crear producto: ' . $e->getMessage(), 500);
        }
    }

    private function updateProducto($id) {
        try {
            $input = json_decode(file_get_contents('php://input'), true);
            
            // Verificar que el producto existe
            $stmt = $this->db->prepare("SELECT id_producto FROM azu_productos WHERE id_producto = ?");
            $stmt->execute([$id]);
            if (!$stmt->fetch()) {
                errorResponse('Producto no encontrado', 404);
            }

            $update_fields = [];
            $params = [];

            $allowed_fields = [
                'nombre', 'sku', 'categoria', 'subcategoria', 'marca', 
                'precio', 'stock', 'stock_minimo', 'codigo_barras', 
                'descripcion', 'activo'
            ];
            
            foreach ($allowed_fields as $field) {
                if (isset($input[$field])) {
                    $update_fields[] = "$field = ?";
                    $params[] = $input[$field];
                }
            }

            if (empty($update_fields)) {
                errorResponse('No hay campos para actualizar');
            }

            $update_fields[] = "fecha_actualizacion = NOW()";
            $params[] = $id;
            
            $sql = "UPDATE azu_productos SET " . implode(', ', $update_fields) . " WHERE id_producto = ?";
            
            $stmt = $this->db->prepare($sql);
            $stmt->execute($params);

            jsonResponse(['success' => true, 'message' => 'Producto actualizado correctamente']);

        } catch (Exception $e) {
            errorResponse('Error al actualizar producto: ' . $e->getMessage(), 500);
        }
    }

    private function deleteProducto($id) {
        try {
            // En lugar de eliminar, desactivar el producto
            $stmt = $this->db->prepare("UPDATE azu_productos SET activo = 0, fecha_actualizacion = NOW() WHERE id_producto = ?");
            $stmt->execute([$id]);

            if ($stmt->rowCount() === 0) {
                errorResponse('Producto no encontrado', 404);
            }

            jsonResponse(['success' => true, 'message' => 'Producto desactivado correctamente']);

        } catch (Exception $e) {
            errorResponse('Error al desactivar producto: ' . $e->getMessage(), 500);
        }
    }

    private function getEstadisticasVentasProducto($producto_id) {
        try {
            $sql = "
                SELECT 
                    SUM(pp.cantidad) as total_vendido,
                    COUNT(DISTINCT pp.id_pedido) as pedidos_incluido,
                    SUM(pp.cantidad * pp.precio_unitario) as ingresos_generados,
                    AVG(pp.precio_unitario) as precio_promedio_venta,
                    MAX(p.fecha_pedido) as ultima_venta
                FROM azu_pedido_productos pp
                JOIN azu_pedidos p ON pp.id_pedido = p.id_pedido
                WHERE pp.id_producto = ? AND p.estado != 'cancelado'
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$producto_id]);
            $stats = $stmt->fetch();

            return [
                'total_vendido' => (int)($stats['total_vendido'] ?? 0),
                'pedidos_incluido' => (int)($stats['pedidos_incluido'] ?? 0),
                'ingresos_generados' => (float)($stats['ingresos_generados'] ?? 0),
                'precio_promedio_venta' => (float)($stats['precio_promedio_venta'] ?? 0),
                'ultima_venta' => $stats['ultima_venta']
            ];

        } catch (Exception $e) {
            return [
                'total_vendido' => 0,
                'pedidos_incluido' => 0,
                'ingresos_generados' => 0.0,
                'precio_promedio_venta' => 0.0,
                'ultima_venta' => null
            ];
        }
    }
}
?>