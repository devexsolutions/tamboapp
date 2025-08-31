<?php
require_once 'config/database.php';

class PedidosController {
    private $db;

    public function __construct() {
        $this->db = getDB();
    }

    public function handleRequest($method, $path_parts) {
        // Validar autenticación para todas las operaciones
        /*$token = getAuthToken();
        if (!validateToken($token)) {
            errorResponse('Token inválido', 401);
        }*/

        switch ($method) {
            case 'GET':
                if (empty($path_parts[0])) {
                    $this->getAllPedidos();
                } elseif ($path_parts[0] === 'search') {
                    $this->searchPedidos();
                } else {
                    $this->getPedidoById($path_parts[0]);
                }
                break;
            case 'POST':
                $this->createPedido();
                break;
            case 'PUT':
                if (!empty($path_parts[0])) {
                    if ($path_parts[1] === 'estado') {
                        $this->updateEstadoPedido($path_parts[0]);
                    } else {
                        $this->updatePedido($path_parts[0]);
                    }
                }
                break;
            case 'DELETE':
                if (!empty($path_parts[0])) {
                    $this->deletePedido($path_parts[0]);
                }
                break;
            default:
                errorResponse('Método no permitido', 405);
        }
    }

    private function getAllPedidos() {
        try {
            $page = (int)($_GET['page'] ?? 1);
            $limit = (int)($_GET['limit'] ?? 20);
            $estado = $_GET['estado'] ?? null;
            $fecha_inicio = $_GET['fecha_inicio'] ?? null;
            $fecha_fin = $_GET['fecha_fin'] ?? null;
    
            $offset = ($page - 1) * $limit;
    
            // CORREGIDO: Usar azu_pedidos directamente en lugar de azu_envios
            $where_conditions = ["p.tipo = 'envio'"];
            $params = [];
    
            if ($estado) {
                $where_conditions[] = "p.estado = ?";
                $params[] = $estado;
            }
    
            if ($fecha_inicio) {
                $where_conditions[] = "DATE(p.fecha_entrega) >= ?";
                $params[] = $fecha_inicio;
            }
    
            if ($fecha_fin) {
                $where_conditions[] = "DATE(p.fecha_entrega) <= ?";
                $params[] = $fecha_fin;
            }
    
            $where_clause = 'WHERE ' . implode(' AND ', $where_conditions);
    
            // CORREGIDO: Consulta usando azu_pedidos y mapeo de estados
            $sql = "
                SELECT 
                    p.id_pedido,
                    CONCAT(c.nombre, ' ', c.apellidos) AS nombre_cliente,
                    p.fecha_entrega,
                    p.franja_entrega,
                    f.inicio AS hora_inicio,
                    f.fin AS hora_fin,
                    p.estado,
                    CASE p.estado 
                        WHEN 1 THEN 'En espera de preparación'
                        WHEN 2 THEN 'Servido'
                        WHEN 3 THEN 'Pendiente de Pago'
                        WHEN 4 THEN 'Pago TPV Correcto'
                        WHEN 5 THEN 'Pago TPV Incorrecto'
                        WHEN 6 THEN 'Pago con tarjeta en domicilio'
                        ELSE 'Otro'
                    END AS estado_desc,
                    p.tipo_entrega,
                    p.total,
                    p.metodo_pago,
                    p.observaciones_generales
                FROM azu_pedidos AS p
                JOIN azu_clientes AS c ON p.id_cliente = c.id_cliente
                LEFT JOIN azu_franjas AS f ON p.franja_entrega = f.id
                $where_clause
                ORDER BY p.id_pedido DESC
                LIMIT $limit OFFSET $offset
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute($params);
            $pedidos = $stmt->fetchAll();

            // Procesar los resultados para formatear las franjas horarias
            foreach ($pedidos as &$pedido) {
                // CORREGIDO: Convertir estado a string simple
                $pedido['estado'] = (string)$pedido['estado'];
                
                // Formatear franja horaria
                if (!empty($pedido['fecha_entrega']) && $pedido['franja_entrega'] !== null) {
                    $fecha_fmt = date('d-m-Y', strtotime($pedido['fecha_entrega']));
                    $hora_inicio = intval($pedido['hora_inicio']);
                    $hora_fin = intval($pedido['hora_fin']);
                    $pedido['franja'] = sprintf(
                        'De %02d:00 a %02d:00 el %s',
                        $hora_inicio,
                        $hora_fin,
                        $fecha_fmt
                    );
                } else {
                    $pedido['franja'] = '';
                }

                // Eliminar campos intermedios
                unset($pedido['fecha_entrega'], $pedido['franja_entrega'], $pedido['hora_inicio'], $pedido['hora_fin']);

                // Obtener productos para cada pedido
                $pedido['productos'] = $this->getProductosPedido($pedido['id_pedido']);
                $pedido['resumen'] = $this->getResumenPedido($pedido['id_pedido']);
            }

            // Contar total de envíos
            $count_sql = "
                SELECT COUNT(*) as total
                FROM azu_envios AS e
                JOIN azu_pedidos AS p ON e.id_pedido = p.id_pedido
                JOIN azu_clientes AS c ON p.id_cliente = c.id_cliente
                LEFT JOIN azu_franjas AS f ON p.franja_entrega = f.id
                $where_clause
            ";
            
            $count_stmt = $this->db->prepare($count_sql);
            $count_stmt->execute($params);
            $total = $count_stmt->fetch()['total'];

            jsonResponse([
                'pedidos' => $pedidos,
                'pagination' => [
                    'current_page' => (int)$page,
                    'per_page' => (int)$limit,
                    'total' => (int)$total,
                    'total_pages' => ceil($total / $limit)
                ]
            ]);

        } catch (Exception $e) {
            errorResponse('Error al obtener pedidos: ' . $e->getMessage(), 500);
        }
    }

    private function searchPedidos() {
        try {
            $query = $_GET['q'] ?? '';
            
            if (empty($query)) {
                errorResponse('Parámetro de búsqueda requerido');
            }

            $sql = "
                SELECT 
                    p.id_pedido,
                    p.fecha_pedido,
                    p.fecha_entrega_estimada,
                    p.tipo_entrega,
                    p.franja_horaria,
                    p.estado,
                    p.observaciones_generales,
                    p.metodo_pago,
                    p.estado_pago,
                    p.repartidor,
                    p.vehiculo,
                    p.codigo_recogida,
                    p.tiempo_estimado_llegada,
                    p.total,
                    c.id_cliente,
                    c.nombre,
                    c.apellidos,
                    c.email,
                    c.telefono,
                    c.direccion,
                    c.ciudad,
                    c.codigo_postal,
                    c.provincia
                FROM azu_pedidos p
                JOIN azu_clientes c ON p.id_cliente = c.id_cliente
                WHERE 
                    p.id_pedido LIKE ? OR
                    c.nombre LIKE ? OR
                    c.apellidos LIKE ? OR
                    c.email LIKE ? OR
                    c.telefono LIKE ?
                ORDER BY p.fecha_pedido DESC
                LIMIT 50
            ";

            $search_term = "%$query%";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$search_term, $search_term, $search_term, $search_term, $search_term]);
            $pedidos = $stmt->fetchAll();

            // Obtener productos para cada pedido
            foreach ($pedidos as &$pedido) {
                $pedido['productos'] = $this->getProductosPedido($pedido['id_pedido']);
                $pedido['resumen'] = $this->getResumenPedido($pedido['id_pedido']);
            }

            jsonResponse(['pedidos' => $pedidos]);

        } catch (Exception $e) {
            errorResponse('Error en la búsqueda: ' . $e->getMessage(), 500);
        }
    }

    private function getPedidoById($id) {
        try {
            $sql = "
                SELECT 
                    p.*,
                    c.id_cliente,
                    c.nombre,
                    c.apellidos,
                    c.email,
                    c.telefono,
                    c.direccion,
                    c.ciudad,
                    c.codigo_postal,
                    c.provincia
                FROM azu_pedidos p
                JOIN azu_clientes c ON p.id_cliente = c.id_cliente
                WHERE p.id_pedido = ?
            ";
    
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id]);
            $pedido = $stmt->fetch();
    
            if (!$pedido) {
                errorResponse('Pedido no encontrado', 404);
            }
    
            // CORREGIDO: Convertir estado a string simple (igual que getAllPedidos)
            $pedido['estado'] = (string)$pedido['estado'];
    
            $pedido['productos'] = $this->getProductosPedido($id);
            $pedido['resumen'] = $this->getResumenPedido($id);
    
            jsonResponse($pedido);
    
        } catch (Exception $e) {
            errorResponse('Error al obtener pedido: ' . $e->getMessage(), 500);
        }
    }

    private function updateEstadoPedido($id) {
        try {
            $input = json_decode(file_get_contents('php://input'), true);
            
            if (!isset($input['estado'])) {
                errorResponse('Estado es requerido');
            }
    
            // Mapeo lógico de estados de la app a IDs de la base de datos
            $mapeo_estados = [
                'preparando' => 1,           // En espera de preparacion
                'preparado' => 2,            // Servido (cuando está listo)
                'listo_recogida' => 2,       // Servido (mismo que preparado) - AGREGADO
                'pendiente_pago' => 3,       // Pendiente de Pago con tarjeta
                'pago_correcto' => 4,        // Pago TPV Correcto
                'pago_incorrecto' => 5,      // Pago TPV Incorrecto
                'pago_domicilio' => 6,       // Pago con tarjeta en domicilio
                // Estados adicionales que podrían usarse
                'en_reparto' => 1,           // Vuelve a espera (si hay problema)
                'cancelado' => 5             // Usar pago incorrecto para cancelados
            ];
    
            $estado_recibido = $input['estado'];
            
            if (!isset($mapeo_estados[$estado_recibido])) {
                errorResponse('Estado inválido: ' . $estado_recibido . '. Estados válidos: ' . implode(', ', array_keys($mapeo_estados)));
            }
    
            $id_estado = $mapeo_estados[$estado_recibido];
    
            $sql = "UPDATE azu_pedidos SET estado = ?, fecha_actualizacion = NOW() WHERE id_pedido = ?";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id_estado, $id]);
    
            if ($stmt->rowCount() === 0) {
                errorResponse('Pedido no encontrado', 404);
            }
            
            // ACTUALIZACIÓN ADICIONAL: sincronizar estado también en azu_envios
            // 1) Siempre actualizar estado textual
            $sqlEnvioEstado = "UPDATE azu_envios SET estado = ? WHERE id_pedido = ?";
            $stmtEnvioEstado = $this->db->prepare($sqlEnvioEstado);
            $stmtEnvioEstado->execute([$estado_recibido, $id]);

            // 2) Actualizar fecha_procesado SOLO para estados finales/de salida
            $estadosFinales = ['listo_recogida', 'preparado', 'en_reparto', 'entregado'];
            if (in_array($estado_recibido, $estadosFinales, true)) {
                $sqlEnvioFecha = "UPDATE azu_envios SET fecha_procesado = NOW() WHERE id_pedido = ?";
                $stmtEnvioFecha = $this->db->prepare($sqlEnvioFecha);
                $stmtEnvioFecha->execute([$id]);
            }
            $enviosActualizados = $stmtEnvio->rowCount(); // Puede ser 0 si no hay registro de envío
            
            jsonResponse([
                'success' => true, 
                'message' => 'Estado actualizado correctamente',
                'estado_anterior' => $estado_recibido,
                'id_estado_bd' => $id_estado,
                'envios_actualizados' => $enviosActualizados
            ]);
    
        } catch (Exception $e) {
            errorResponse('Error al actualizar estado: ' . $e->getMessage(), 500);
        }
    }

    private function getProductosPedido($pedido_id) {
        $sql = "
            SELECT 
                pp.*,
                pr.nombre,                
                GROUP_CONCAT(pe.ean SEPARATOR ',') as eans,
                ct.id_categoria as categoria_id,
                ct.nombre as categoria_nombre,
                ct.descripcion as categoria_descripcion
            FROM azu_pedido_productos pp
            JOIN azu_productos pr ON pp.id_producto = pr.id_producto
            LEFT JOIN azu_productos_ean pe ON pr.id_producto = pe.id_producto
            LEFT JOIN azu_categorias ct ON pr.categoria = ct.id_categoria
            WHERE pp.id_pedido = ?
            GROUP BY pp.id_producto, pp.id_pedido
        ";
    
        $stmt = $this->db->prepare($sql);
        $stmt->execute([$pedido_id]);
        $productos = $stmt->fetchAll();
        
        // Convertir la cadena de EANs en un array para cada producto
        foreach ($productos as &$producto) {
            if (!empty($producto['eans'])) {
                $producto['eans_array'] = explode(',', $producto['eans']);
            } else {
                $producto['eans_array'] = [];
            }
        }
        
        // Agrupar productos por categorías principales
        return $this->agruparProductosPorCategoria($productos);
    }
    
    private function getAncestroPrincipal($categoria_id) {
        if (!$categoria_id) {
            return 'OTROS';
        }

        $categorias_principales_ids = [
            'CARNICERÍA' => 603,
            'CHARCUTERÍA AL CORTE' => 1333,
            'FRUTERÍA' => 557
        ];

        $current_categoria_id = $categoria_id;

        // Límite de 10 iteraciones para evitar bucles infinitos en caso de una jerarquía de categorías mal configurada
        for ($i = 0; $i < 10; $i++) {
            // Comprobar si la categoría actual es una de las principales
            foreach ($categorias_principales_ids as $nombre => $id) {
                if ($current_categoria_id == $id) {
                    return $nombre;
                }
            }

            // Obtener la categoría padre desde la base de datos
            // Se asume que la tabla 'azu_categorias' tiene una columna 'id_parent' que referencia a 'id_categoria'
            $sql = "SELECT id_parent FROM azu_categorias WHERE id_categoria = ?";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$current_categoria_id]);
            $parent = $stmt->fetch();

            // Si no hay padre o el padre es 0, hemos llegado a la raíz de la jerarquía para esta rama
            if (!$parent || $parent['id_parent'] == 0) {
                break;
            }

            $current_categoria_id = $parent['id_parent'];
        }

        return 'OTROS';
    }

    private function agruparProductosPorCategoria($productos) {
        $agrupados = [
            'CARNICERÍA' => [],
            'CHARCUTERÍA AL CORTE' => [],
            'FRUTERÍA' => [],
            'OTROS' => []
        ];

        foreach ($productos as $producto) {
            $categoria_principal = $this->getAncestroPrincipal($producto['categoria_id']);
            $agrupados[$categoria_principal][] = $producto;
        }

        return $agrupados;
    }

    private function getResumenPedido($pedido_id) {
        $sql = "
            SELECT 
                SUM(pp.cantidad * pp.precio_unitario) as subtotal,
                COUNT(pp.id_producto) as total_productos,
                SUM(pp.cantidad) as total_items
            FROM azu_pedido_productos pp
            WHERE pp.id_pedido = ?
        ";

        $stmt = $this->db->prepare($sql);
        $stmt->execute([$pedido_id]);
        $resumen = $stmt->fetch();

        return [
            'subtotal' => (float)($resumen['subtotal'] ?? 0),
            'total_productos' => (int)($resumen['total_productos'] ?? 0),
            'total_items' => (int)($resumen['total_items'] ?? 0),
            'descuentos' => 0.0,
            'impuestos' => 0.0,
            'gastos_envio' => 0.0,
            'total' => (float)($resumen['subtotal'] ?? 0)
        ];
    }

    private function createPedido() {
        // Implementar creación de pedidos
        errorResponse('Funcionalidad en desarrollo', 501);
    }

    private function updatePedido($id) {
        // Implementar actualización de pedidos
        errorResponse('Funcionalidad en desarrollo', 501);
    }

    private function deletePedido($id) {
        // Implementar eliminación de pedidos
        errorResponse('Funcionalidad en desarrollo', 501);
    }
}
?>