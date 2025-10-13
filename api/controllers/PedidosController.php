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

		//print_r ($path_parts);
		//die();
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
                if (!empty($path_parts[0]) && isset($path_parts[1]) && $path_parts[1] === 'productos') {
					$this->addProductoPedido($path_parts[0]);
				} else {
					$this->createPedido();
				}
				break;
            case 'PUT':
                if (!empty($path_parts[0])) {
				if ($path_parts[1] === 'estado') {
					$this->updateEstadoPedido($path_parts[0]);
				} elseif ($path_parts[1] === 'bultos') {
					// NUEVO endpoint: PUT /api/pedidos/{id}/bultos
					$this->updateObservacionesBultos($path_parts[0]);
				} elseif ($path_parts[1] === 'productos' && !empty($path_parts[2]) && $path_parts[3] === 'estado') {
					// Endpoint existente: PUT /api/pedidos/{id}/productos/{producto_id}/estado
					$this->updateEstadoProducto($path_parts[0], $path_parts[2]);
				} elseif ($path_parts[1] === 'productos' && !empty($path_parts[2]) && $path_parts[3] === 'sustituir') {
					// NUEVO endpoint: PUT /api/pedidos/{id}/productos/{producto_id}/sustituir
					$this->sustituirProducto($path_parts[0], $path_parts[2]);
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

                       
            // Por estas:
            $where_conditions = ["p.tipo = 'envio'"];
            $params = [];

            if ($estado) {
                $where_conditions[] = "e.estado = ?";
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
            // Consulta principal adaptada con envíos y franjas - CORRIGIENDO JOIN con direcciones
            $sql = "
                SELECT 
                    e.id_envio,
                    p.id_pedido,
                    CONCAT(c.nombre, ' ', c.apellidos) AS nombre_cliente,
                    c.id_cliente,
                    c.nombre,
                    c.apellidos,
                    c.email,
                    c.telefono AS telefono_cliente,
                    d.telefono AS telefono_direccion,
                    d.empresa,
                    d.tipo_via,
                    d.nombre_via,
                    d.num,
                    d.piso,
                    d.puerta,
                    d.escalera,
                    d.urbanizacion,
                    d.bloque,
                    d.localidad,
                    d.codigo_postal,
                    p.fecha_entrega,
                    p.franja_entrega,
                    f.inicio AS hora_inicio,
                    f.fin AS hora_fin,
                    e.estado,
                    CASE e.estado 
                        WHEN '1' THEN 'En espera de preparación'
                        WHEN '2' THEN 'Servido'
                        WHEN '3' THEN 'Pendiente de Pago'
                        ELSE 'Otro'
                    END AS estado_desc,
                    CASE e.id_empleado 
                        WHEN 0 THEN 'Sin asignar'
                        ELSE 'Asignado'
                    END AS tipo_entrega,
                    p.total,
                    p.metodo_pago,
                    p.observaciones
                FROM azu_envios AS e
                JOIN azu_pedidos AS p ON e.id_pedido = p.id_pedido
                JOIN azu_clientes AS c ON p.id_cliente = c.id_cliente
                LEFT JOIN (
                    SELECT d1.* 
                    FROM azu_direcciones d1
                    WHERE d1.id_direccion = (
                        SELECT MIN(d2.id_direccion) 
                        FROM azu_direcciones d2 
                        WHERE d2.id_cliente = d1.id_cliente
                    )
                ) AS d ON c.id_cliente = d.id_cliente
                LEFT JOIN azu_franjas AS f ON p.franja_entrega = f.id
                $where_clause
                ORDER BY e.id_envio DESC
                LIMIT $limit OFFSET $offset               
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute($params);
            $pedidos = $stmt->fetchAll();

            // Procesar los resultados para formatear las franjas horarias
            foreach ($pedidos as &$pedido) {
                // AGREGADO: Convertir estado a string para consistencia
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

                // CORREGIDO: Estructurar el objeto clienteObj con campos de azu_direcciones
                $pedido['clienteObj'] = [
                    'id' => (string)$pedido['id_cliente'],
                    'nombre' => trim(($pedido['nombre'] ?? '') . ' ' . ($pedido['apellidos'] ?? '')),
                    'email' => $pedido['email'] ?? '',
                    'telefono' => $pedido['telefono_direccion'] ?? $pedido['telefono_cliente'] ?? '',
                    'direccionEntrega' => [
                        'direccion' => trim(($pedido['tipo_via'] ?? '') . ' ' . ($pedido['nombre_via'] ?? '') . ' ' . ($pedido['num'] ?? '')),
                        'ciudad' => $pedido['localidad'] ?? '',
                        'codigoPostal' => (string)($pedido['codigo_postal'] ?? ''),
                        'provincia' => '', // No disponible en azu_direcciones
                        'piso' => $pedido['piso'] ?? '',
                        'puerta' => $pedido['puerta'] ?? '',
                        'escalera' => $pedido['escalera'] ?? '',
                        'bloque' => $pedido['bloque'] ?? '',
                        'urbanizacion' => $pedido['urbanizacion'] ?? ''
                    ]
                ];

                // Eliminar campos intermedios
                unset($pedido['fecha_entrega'], $pedido['franja_entrega'], $pedido['hora_inicio'], $pedido['hora_fin']);
                // CORREGIDO: Limpiar campos de direcciones
                unset($pedido['id_cliente'], $pedido['nombre'], $pedido['apellidos'], $pedido['email'], 
                      $pedido['telefono_cliente'], $pedido['telefono_direccion'], $pedido['empresa'],
                      $pedido['tipo_via'], $pedido['nombre_via'], $pedido['num'], $pedido['piso'],
                      $pedido['puerta'], $pedido['escalera'], $pedido['urbanizacion'], $pedido['bloque'],
                      $pedido['localidad'], $pedido['codigo_postal']);

                // Obtener productos para cada pedido
                $pedido['productos'] = $this->getProductosPedido($pedido['id_pedido']);
                $pedido['resumen'] = $this->getResumenPedido($pedido['id_pedido']);
            }

            // Contar total de envíos - CORRIGIENDO para evitar duplicados
            $count_sql = "
                SELECT COUNT(DISTINCT e.id_envio) as total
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
	
	
	

    private function getProductosPedido($pedido_id) {
        $sql = "
            SELECT 
                pp.*,
                pr.texto_web,                
                GROUP_CONCAT(pe.ean SEPARATOR ',') as eans,
                pr.id_cat_web as categoria_id,
                ct.nombre as categoria_nombre,
                ct.nombre as categoria_descripcion,
                CASE 
                    WHEN pp.servido = 'si' THEN 'despachado'
                    WHEN pp.servido = 'no_disponible' THEN 'no_disponible'
                    WHEN pp.servido = 'cancelado' THEN 'cancelado'
                    WHEN pp.servido = 'sustituido' THEN 'sustituido'
                    ELSE 'pendiente'
                END as estado_preparacion,
                -- Agregar campos del producto sustituto (corregidos)
                ps.id_sustituto as producto_sustituto_id,
                pr_sust.texto_web as producto_sustituto_nombre,
                pr_sust.referencia as producto_sustituto_sku
            FROM azu_pedidos_productos pp
            JOIN azu_productos pr ON pp.id_producto = pr.id_producto
            LEFT JOIN azu_productos_ean pe ON pr.id_cat_web = ct.id_tambo
            -- Agregar JOIN con tabla de sustituciones
            LEFT JOIN azu_pedidos_sustituciones ps ON pp.id_producto = ps.id_sustituido 
                AND ps.id_envio = (SELECT id_envio FROM azu_envios WHERE id_pedido = ?)
            LEFT JOIN azu_productos pr_sust ON ps.id_sustituto = pr_sust.id_producto
            WHERE pp.id_pedido = ?
            GROUP BY pp.id_producto, pp.id_pedido
        ";
    
        $stmt = $this->db->prepare($sql);
        $stmt->execute([$pedido_id, $pedido_id]); // Dos parámetros ahora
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
			//'CHARCUTERÍA AL CORTE' => 640,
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
            $sql = "SELECT id_padre FROM azu_categorias WHERE id_categoria = ?";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$current_categoria_id]);
            $parent = $stmt->fetch();

            // Si no hay padre o el padre es 0, hemos llegado a la raíz de la jerarquía para esta rama
            if (!$parent || $parent['id_padre'] == 0) {
                break;
            }

            $current_categoria_id = $parent['id_padre'];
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
	

    private function searchPedidos() {
        try {
            $query = $_GET['q'] ?? '';
            
            if (empty($query)) {
                errorResponse('Parámetro de búsqueda requerido');
            }

            $sql = "
                SELECT 
                    e.id_envio,
                    p.id_pedido,
                    CONCAT(c.nombre, ' ', c.apellidos) AS cliente,                    
                    p.fecha_entrega,
                    p.franja_entrega,
                    f.inicio AS hora_inicio,
                    f.fin AS hora_fin,
                    e.estado,
                    CASE e.estado 
                        WHEN '1' THEN 'En espera de preparación'
                        WHEN '2' THEN 'Servido'
                        WHEN '3' THEN 'Pendiente de Pago'
                        ELSE 'Otro'
                    END AS estado_desc,
                    CASE e.id_empleado 
                        WHEN 0 THEN 'Sin asignar'
                        ELSE 'Asignado'
                    END AS tipo_entrega,
                    p.total,
                    p.metodo_pago,
                    p.observaciones,
					c.id_cliente,
                    c.nombre,
                    c.apellidos,
                    c.email,
                    c.telefono                    
                FROM azu_envios AS e                    
                JOIN azu_pedidos AS p ON e.id_pedido = p.id_pedido
                JOIN azu_clientes c ON p.id_cliente = c.id_cliente
				LEFT JOIN azu_franjas AS f ON p.franja_entrega = f.id
                WHERE 
                    p.id_pedido LIKE ? OR
                    c.nombre LIKE ? OR
                    c.apellidos LIKE ? OR
                    c.email LIKE ? OR
                    c.telefono LIKE ?                               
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
            // LOG: Verificar el ID del pedido
            error_log("[DEBUG] Buscando pedido con ID: $id");
            
            $sql = "
                SELECT 
                    p.*, 
                    c.id_cliente, 
                    c.nombre, 
                    c.apellidos, 
                    c.email, 
                    c.telefono as telefono_cliente, 
                    c.direccion, 
                    c.ciudad, 
                    c.codigo_postal, 
                    c.provincia, 
                    CONCAT(c.nombre, ' ', c.apellidos) as nombre_cliente, 
                    p.observaciones_bultos, 
                    p.franja_entrega, 
                    f.inicio AS hora_inicio, 
                    f.fin AS hora_fin,
                    -- Campos de azu_direcciones
                    d.telefono as telefono_direccion,
                    d.empresa,
                    d.tipo_via,
                    d.nombre_via,
                    d.num,
                    d.piso,
                    d.puerta,
                    d.escalera,
                    d.urbanizacion,
                    d.bloque,
                    d.localidad,
                    d.codigo_postal as codigo_postal_direccion
                FROM azu_pedidos p 
                JOIN azu_clientes c ON p.id_cliente = c.id_cliente 
                LEFT JOIN azu_franjas AS f ON p.franja_entrega = f.id 
                LEFT JOIN azu_direcciones d ON c.id_cliente = d.id_cliente
                WHERE p.id_pedido = ? 
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id]);
            $pedido = $stmt->fetch(PDO::FETCH_ASSOC);
            
            // LOG: Verificar si se encontró el pedido
            error_log("[DEBUG] Pedido encontrado: " . ($pedido ? 'SÍ' : 'NO'));
            
            if (!$pedido) {
                error_log("[ERROR] Pedido $id no encontrado en la base de datos");
                errorResponse('Pedido no encontrado', 404);
            }
            
            // Formatear franja horaria (igual que en getPedidos)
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
            
            // LOG: Verificar datos específicos del cliente y dirección
            error_log("[DEBUG] ID del pedido en BD: " . ($pedido['id_pedido'] ?? 'NULL'));
            error_log("[DEBUG] ID del cliente en pedido: " . ($pedido['id_cliente'] ?? 'NULL'));
            error_log("[DEBUG] Nombre del cliente: " . ($pedido['nombre'] ?? 'NULL'));
            error_log("[DEBUG] Apellidos del cliente: " . ($pedido['apellidos'] ?? 'NULL'));
            error_log("[DEBUG] Email del cliente: " . ($pedido['email'] ?? 'NULL'));
            error_log("[DEBUG] Teléfono del cliente: " . ($pedido['telefono_cliente'] ?? 'NULL'));
            error_log("[DEBUG] Teléfono dirección: " . ($pedido['telefono_direccion'] ?? 'NULL'));
            error_log("[DEBUG] Empresa: " . ($pedido['empresa'] ?? 'NULL'));
            error_log("[DEBUG] Tipo vía: " . ($pedido['tipo_via'] ?? 'NULL'));
            error_log("[DEBUG] Nombre vía: " . ($pedido['nombre_via'] ?? 'NULL'));
            error_log("[DEBUG] Número: " . ($pedido['num'] ?? 'NULL'));
            error_log("[DEBUG] Localidad: " . ($pedido['localidad'] ?? 'NULL'));
            error_log("[DEBUG] Código postal dirección: " . ($pedido['codigo_postal_direccion'] ?? 'NULL'));
            
            // Construir dirección completa
            $direccionCompleta = '';
            $direccionPartes = [];
            
            if (!empty($pedido['tipo_via']) && !empty($pedido['nombre_via'])) {
                $direccionPartes[] = trim($pedido['tipo_via'] . ' ' . $pedido['nombre_via']);
            }
            
            if (!empty($pedido['num'])) {
                $direccionPartes[] = 'nº ' . $pedido['num'];
            }
            
            if (!empty($pedido['piso'])) {
                $direccionPartes[] = $pedido['piso'] . 'º';
            }
            
            if (!empty($pedido['puerta'])) {
                $direccionPartes[] = 'puerta ' . $pedido['puerta'];
            }
            
            if (!empty($pedido['escalera'])) {
                $direccionPartes[] = 'escalera ' . $pedido['escalera'];
            }
            
            if (!empty($pedido['bloque'])) {
                $direccionPartes[] = 'bloque ' . $pedido['bloque'];
            }
            
            if (!empty($pedido['urbanizacion'])) {
                $direccionPartes[] = $pedido['urbanizacion'];
            }
            
            $direccionCompleta = implode(', ', $direccionPartes);
            
            if (!empty($pedido['localidad'])) {
                $direccionCompleta .= (!empty($direccionCompleta) ? ', ' : '') . $pedido['localidad'];
            }
            
            if (!empty($pedido['codigo_postal_direccion'])) {
                $direccionCompleta .= (!empty($direccionCompleta) ? ', ' : '') . $pedido['codigo_postal_direccion'];
            }
            
            // LOG: Verificar dirección construida
            error_log("[DEBUG] Dirección completa construida: " . $direccionCompleta);
            
            // Estructurar el objeto clienteObj correctamente con información completa
            $pedido['clienteObj'] = [
                'id' => (string)$pedido['id_cliente'],
                'nombre' => trim(($pedido['nombre'] ?? '') . ' ' . ($pedido['apellidos'] ?? '')),
                'email' => $pedido['email'] ?? '',
                'telefono' => $pedido['telefono_direccion'] ?? $pedido['telefono_cliente'] ?? '',
                'direccionEntrega' => [
                    'calle' => $direccionCompleta,
                    'ciudad' => $pedido['localidad'] ?? $pedido['ciudad'] ?? '',
                    'codigoPostal' => $pedido['codigo_postal_direccion'] ?? $pedido['codigo_postal'] ?? '',
                    'provincia' => $pedido['provincia'] ?? '',
                    'pais' => 'España',
                    'instrucciones' => null, // Puedes agregar este campo a azu_direcciones si es necesario
                    'direccionCompleta' => $direccionCompleta
                ]
            ];
            
            // LOG: Verificar el objeto clienteObj estructurado
            error_log("[DEBUG] clienteObj estructurado: " . json_encode($pedido['clienteObj']));

            // Limpiar campos temporales y duplicados
            unset($pedido['fecha_entrega'], $pedido['franja_entrega'], $pedido['hora_inicio'], $pedido['hora_fin']);
            unset($pedido['id_cliente'], $pedido['nombre'], $pedido['apellidos'], $pedido['email']);
            unset($pedido['telefono_cliente'], $pedido['telefono_direccion'], $pedido['empresa']);
            unset($pedido['tipo_via'], $pedido['nombre_via'], $pedido['num'], $pedido['piso']);
            unset($pedido['puerta'], $pedido['escalera'], $pedido['urbanizacion'], $pedido['bloque']);
            unset($pedido['localidad'], $pedido['codigo_postal_direccion'], $pedido['direccion']);
            unset($pedido['ciudad'], $pedido['codigo_postal'], $pedido['provincia']);

            $pedido['productos'] = $this->getProductosPedido($id);
            $pedido['resumen'] = $this->getResumenPedido($id);
            
            // LOG TEMPORAL para verificar
            error_log("[DEBUG] Datos del pedido antes de enviar: " . json_encode($pedido));
            
            jsonResponse($pedido);

        } catch (Exception $e) {
            error_log("[ERROR] Error en getPedidoById: " . $e->getMessage());
            errorResponse('Error interno del servidor', 500);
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
    
            $sql = "UPDATE azu_pedidos SET id_estado = ? WHERE id_pedido = ?";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id_estado, $id]);
    
            if ($stmt->rowCount() === 0) {
                errorResponse('Pedido no encontrado', 404);
            }
            
            // ACTUALIZACIÓN ADICIONAL: sincronizar estado también en azu_envios
            // 1) Siempre actualizar estado textual
            $sqlEnvioEstado = "UPDATE azu_envios SET estado = ? WHERE id_pedido = ?";
            $stmtEnvioEstado = $this->db->prepare($sqlEnvioEstado);
            $stmtEnvioEstado->execute([$id_estado, $id]);

            // 2) Actualizar fecha_procesado SOLO para estados finales/de salida
            $estadosFinales = ['listo_recogida', 'preparado', 'en_reparto', 'entregado'];
            if (in_array($estado_recibido, $estadosFinales, true)) {
                $sqlEnvioFecha = "UPDATE azu_envios SET fecha_procesado = NOW() WHERE id_pedido = ?";
                $stmtEnvioFecha = $this->db->prepare($sqlEnvioFecha);
                $stmtEnvioFecha->execute([$id]);
            }
            $enviosActualizados = $stmtEnvioEstado->rowCount(); // Can be 0 if there's no shipping record
            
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

    

    private function getResumenPedido($pedido_id) {
        $sql = "
            SELECT 
                SUM(CASE 
                    WHEN servido IN ('cancelado', 'no_disponible') THEN 0 
                    ELSE cantidad * precio_unidad
                END) AS subtotal,
                COUNT(CASE 
                    WHEN servido NOT IN ('cancelado', 'no_disponible') THEN 1 
                END) as total_productos,
                SUM(CASE 
                    WHEN servido NOT IN ('cancelado', 'no_disponible') THEN cantidad 
                    ELSE 0 
                END) as total_items
            FROM azu_pedidos_productos pp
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
	
	
	private function addProductoPedido($idPedido) {
		try {
			$input = json_decode(file_get_contents('php://input'), true);

			// Aceptar tanto id_producto como referencia para compatibilidad
			$idProducto = isset($input['id_producto']) ? (int)$input['id_producto'] : null;
			$referencia = isset($input['referencia']) ? $input['referencia'] : null;
			$cantidad = isset($input['cantidad']) ? (float)$input['cantidad'] : 1.0;
			$precioUnitario = isset($input['precio_unitario']) ? (float)$input['precio_unitario'] : null;
			$accionCompra = 1; // Valor fijo según requerimiento

			if ((!$idProducto && !$referencia) || $cantidad <= 0) {
				errorResponse('Parámetros inválidos: (id_producto o referencia) y cantidad > 0 son requeridos', 400);
			}

			// Obtener información del producto
			if ($referencia) {
				// Buscar por referencia
				$stmtProducto = $this->db->prepare("
					SELECT id_producto, precio, texto_web as nombre, iva, referencia 
					FROM azu_productos 
					WHERE referencia = ?
				");
				$stmtProducto->execute([$referencia]);
			} else {
				// Buscar por id_producto (compatibilidad)
				$stmtProducto = $this->db->prepare("
					SELECT id_producto, precio, texto_web as nombre, iva, referencia 
					FROM azu_productos 
					WHERE id_producto = ?
				");
				$stmtProducto->execute([$idProducto]);
			}

			$producto = $stmtProducto->fetch();

			if (!$producto) {
				errorResponse('Producto no encontrado', 404);
			}

			$idProducto = $producto['id_producto'];
			$referencia = $producto['referencia'];
			$detalles = $producto['nombre']; // nombre del producto

			// Si no se proporciona precio, usar el del catálogo
			if ($precioUnitario === null) {
				$precioUnitario = (float)($producto['precio'] ?? 0);
			}

			// Calcular subtotal (cantidad × precio unitario)
			$subtotal = $cantidad * $precioUnitario;

			// Calcular IVA del subtotal
			$porcentajeIva = (float)($producto['iva'] ?? 0);
			$iva = $subtotal * ($porcentajeIva / 100);

			// Comprobar si ya existe línea del mismo producto en el pedido
			$stmtLinea = $this->db->prepare("
				SELECT cantidad, precio_unidad
				FROM azu_pedidos_productos 
				WHERE id_pedido = ? AND id_producto = ?
				LIMIT 1
			");
			$stmtLinea->execute([$idPedido, $idProducto]);
			$linea = $stmtLinea->fetch();

			if ($linea) {
				// Actualizar cantidad (sumar)
				$stmtUpd = $this->db->prepare("
					UPDATE azu_pedidos_productos
					SET cantidad = cantidad + ?
					WHERE id_pedido = ? AND id_producto = ?
				");
				$stmtUpd->execute([$cantidad, $idPedido, $idProducto]);
				$accion = 'update';
				$nuevaCantidad = (float)$linea['cantidad'] + $cantidad;
			} else {
				// Insertar nueva línea con los nuevos campos
				$stmtIns = $this->db->prepare("
					INSERT INTO azu_pedidos_productos (
						id_pedido, id_producto, cantidad, precio_unidad,
						detalles, iva, subtotal, accion_compra, referencia
					)
					VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
				");
				$stmtIns->execute([
					$idPedido, $idProducto, $cantidad, $precioUnitario,
					$detalles, $iva, $subtotal, $accionCompra, $referencia
				]);
				$accion = 'insert';
				$nuevaCantidad = $cantidad;
			}

			// Recalcular totales del pedido
			$stmtSum = $this->db->prepare("
				SELECT SUM(cantidad * precio_unidad) AS subtotal
				FROM azu_pedidos_productos
				WHERE id_pedido = ?
			");
			$stmtSum->execute([$idPedido]);
			$sumRow = $stmtSum->fetch();
			$nuevoSubtotal = (float)($sumRow['subtotal'] ?? 0);
			$nuevoTotal = $nuevoSubtotal; // IVA y otros conceptos no aplicados de momento

			$stmtUpdPedido = $this->db->prepare("
				UPDATE azu_pedidos SET subtotal = ?, total = ?
				WHERE id_pedido = ?
			");
			$stmtUpdPedido->execute([$nuevoSubtotal, $nuevoTotal, $idPedido]);

			// Devolver productos y resumen actualizados
			$productosActualizados = $this->getProductosPedido($idPedido);
			$resumenActualizado = $this->getResumenPedido($idPedido);

			jsonResponse([
				'success' => true,
				'message' => 'Producto añadido al pedido correctamente',
				'accion' => $accion,
				'id_pedido' => (int)$idPedido,
				'id_producto' => (int)$idProducto,
				'referencia' => $referencia,
				'detalles' => $detalles,
				'nueva_cantidad' => $nuevaCantidad,
				'subtotal_producto' => $subtotal,
				'iva_producto' => $iva,
				'subtotal_pedido' => $nuevoSubtotal,
				'total_pedido' => $nuevoTotal,
				'productos' => $productosActualizados,
				'resumen' => $resumenActualizado,
			]);

		} catch (Exception $e) {
			errorResponse('Error al añadir producto al pedido: ' . $e->getMessage(), 500);
		}
	}
	
	private function recalcularTotalesPedido($pedidoId) {
		// Calcular totales basados en el campo 'servido'
		$stmtSum = $this->db->prepare("
			SELECT 
				SUM(CASE 
					WHEN servido IN ('cancelado', 'no_disponible') THEN 0 
					ELSE cantidad * precio_unidad 
				END) AS subtotal_activo,
				SUM(CASE 
					WHEN servido IN ('cancelado', 'no_disponible') THEN cantidad * precio_unidad 
					ELSE 0 
				END) AS importe_cancelado,
				SUM(CASE 
					WHEN servido = 'si' THEN cantidad * precio_unidad 
					ELSE 0 
				END) AS importe_servido,
				COUNT(CASE WHEN servido = 'si' THEN 1 END) AS productos_servidos,
				COUNT(CASE WHEN servido IN ('cancelado', 'no_disponible') THEN 1 END) AS productos_cancelados,
				COUNT(*) AS total_productos
			FROM azu_pedidos_productos 
			WHERE id_pedido = ?
		");
		$stmtSum->execute([$pedidoId]);
		$sumRow = $stmtSum->fetch();

		$subtotalActivo = (float)($sumRow['subtotal_activo'] ?? 0);
		$importeCancelado = (float)($sumRow['importe_cancelado'] ?? 0);
		$importeServido = (float)($sumRow['importe_servido'] ?? 0);
		$productosServidos = (int)($sumRow['productos_servidos'] ?? 0);
		$productosCancelados = (int)($sumRow['productos_cancelados'] ?? 0);
		$totalProductos = (int)($sumRow['total_productos'] ?? 0);

		$nuevoTotal = $subtotalActivo; // IVA y otros conceptos no aplicados de momento

		// Actualizar totales en la tabla de pedidos
		$stmtUpdPedido = $this->db->prepare("
			UPDATE azu_pedidos 
			SET subtotal = ?, total = ?
			WHERE id_pedido = ?
		");
		$stmtUpdPedido->execute([$subtotalActivo, $nuevoTotal, $pedidoId]);

		return [
			'subtotal' => $subtotalActivo,
			'total' => $nuevoTotal,
			'importe_cancelado' => $importeCancelado,
			'importe_servido' => $importeServido,
			'productos_servidos' => $productosServidos,
			'productos_cancelados' => $productosCancelados,
			'total_productos' => $totalProductos,
			'progreso_servido' => $totalProductos > 0 ? ($productosServidos / $totalProductos) * 100 : 0
		];
	}
	private function updateEstadoProducto($pedidoId, $productoId) {
		try {
			$input = json_decode(file_get_contents('php://input'), true);

			if (!isset($input['estado'])) {
				errorResponse('Estado es requerido');
			}

			$estado = $input['estado'];

			// Mapear estados del frontend al campo 'servido'
			$mapeoEstados = [
				'pendiente' => '',
				'despachado' => 'si',
				'no_disponible' => 'no_disponible',
				'cancelado' => 'cancelado',
				'sustituido' => 'sustituido'
			];

			if (!isset($mapeoEstados[$estado])) {
				errorResponse('Estado inválido. Estados permitidos: ' . implode(', ', array_keys($mapeoEstados)));
			}

			$valorServido = $mapeoEstados[$estado];

			// Verificar que el producto existe en el pedido
			$stmtCheck = $this->db->prepare("
				SELECT pp.*
				FROM azu_pedidos_productos pp				
				WHERE pp.id_pedido = ? AND pp.id_producto = ?
			");
			
			//echo "Pedido Id: ".$pedidoId. " Producto Id: ".$productoId;
			//echo $stmtCheck;
			$stmtCheck->execute([$pedidoId, $productoId]);
			$producto = $stmtCheck->fetch();
			

			if (!$producto) {
				errorResponse('Producto no encontrado en el pedido', 404);
			}

			// Actualizar campo 'servido' del producto
			$sqlUpdate = "UPDATE azu_pedidos_productos SET servido = ? WHERE id_pedido = ? AND id_producto = ?";
			$stmtUpdate = $this->db->prepare($sqlUpdate);
			$stmtUpdate->execute([$valorServido, $pedidoId, $productoId]);

			// Recalcular totales del pedido
			$totalesActualizados = $this->recalcularTotalesPedido($pedidoId);
			
			// NUEVO: Actualizar automáticamente el estado del pedido
            $this->actualizarEstadoPedidoAutomatico($pedidoId, $totalesActualizados);

			// Devolver productos y resumen actualizados
			$productosActualizados = $this->getProductosPedido($pedidoId);
			$resumenActualizado = $this->getResumenPedido($pedidoId);

			jsonResponse([
				'success' => true,
				'message' => 'Estado del producto actualizado correctamente',
				'estado_anterior' => $estado,
				'valor_servido' => $valorServido,
				'totales' => $totalesActualizados,
				'productos' => $productosActualizados,
				'resumen' => $resumenActualizado,
			]);

		} catch (Exception $e) {
			errorResponse('Error al actualizar estado del producto: ' . $e->getMessage(), 500);
		}
	}
	
	// NUEVO: Método para actualizar automáticamente el estado del pedido
    private function actualizarEstadoPedidoAutomatico($pedidoId, $totales) {
        $productosServidos = $totales['productos_servidos'];
        $productosCancelados = $totales['productos_cancelados']; // Incluye 'cancelado' y 'no_disponible'
        $totalProductos = $totales['total_productos'];
        
        // Calcular productos procesados (servidos + cancelados/no_disponible)
        $productosProc = $productosServidos + $productosCancelados;
        
        // Obtener estado actual del pedido
        $stmtEstado = $this->db->prepare("SELECT id_estado FROM azu_pedidos WHERE id_pedido = ?");
        $stmtEstado->execute([$pedidoId]);
        $estadoActual = $stmtEstado->fetchColumn();
        
        $nuevoEstado = null;
        
        // Lógica para determinar el nuevo estado
        if ($productosProc == $totalProductos && $totalProductos > 0) {
            // Todos los productos están procesados (servidos, cancelados o no disponibles)
            $nuevoEstado = 2; // 'Servido'
        } else if ($productosProc > 0) {
            // Al menos un producto ha sido procesado
            if ($estadoActual == 1) { // Si estaba 'En espera de preparación'
                $nuevoEstado = 7; // 'Preparando'
            }
            // Si ya está en estado 7 (Preparando), mantenerlo hasta que todos estén procesados
        }
        
        // Actualizar estado si es necesario
        if ($nuevoEstado !== null && $nuevoEstado != $estadoActual) {
            $stmtUpdate = $this->db->prepare("UPDATE azu_pedidos SET id_estado = ? WHERE id_pedido = ?");
            $stmtUpdate->execute([$nuevoEstado, $pedidoId]);
            
            // También actualizar en azu_envios si existe
            $stmtEnvio = $this->db->prepare("UPDATE azu_envios SET estado = ? WHERE id_pedido = ?");
            $stmtEnvio->execute([$nuevoEstado, $pedidoId]);
            
            // Log para debugging
            error_log("Estado pedido $pedidoId actualizado: $estadoActual -> $nuevoEstado (Servidos: $productosServidos, Cancelados: $productosCancelados, Total: $totalProductos)");
        }
    }
	
	
	private function sustituirProducto($pedidoId, $productoId) {
	    try {
	        $input = json_decode(file_get_contents('php://input'), true);
	        
	        // Validar campos requeridos
	        $required_fields = ['id_producto_sustituto', 'cantidad'];
	        foreach ($required_fields as $field) {
	            if (!isset($input[$field])) {
	                errorResponse("Campo requerido: $field", 400);
	            }
	        }
	
	        $idProductoSustituto = $input['id_producto_sustituto'];
	        $cantidad = $input['cantidad'];
	        $observaciones = $input['observaciones'] ?? null;
	
	        // Iniciar transacción
	        $this->db->beginTransaction();
	
	        try {
	            // 1. Verificar que el registro existe en azu_pedido_productos
	            $stmtCheck = $this->db->prepare("
	                SELECT pp.*, pr.precio as precio_catalogo 
	                FROM azu_pedidos_productos pp
	                JOIN azu_productos pr ON pp.id_producto = pr.id_producto
	                WHERE pp.id = ?
	            ");
	            $stmtCheck->execute([$productoId]);
	            $productoOriginal = $stmtCheck->fetch();
	
	            if (!$productoOriginal) {
	                throw new Exception('Producto original no encontrado en el pedido');
	            }
	
	            // Verificar que el producto pertenece al pedido correcto
	            if ($productoOriginal['id_pedido'] != $pedidoId) {
	                throw new Exception('El producto no pertenece a este pedido');
	            }
	                
	            // 2. Verificar que el producto sustituto existe
	            $stmtSustituto = $this->db->prepare("
	                SELECT id_producto, texto_web, precio, iva, activo, referencia 
	                FROM azu_productos 
	                WHERE id_producto = ?
	            ");
	            $stmtSustituto->execute([$idProductoSustituto]);
	            $productoSustituto = $stmtSustituto->fetch();
	                
	            if (!$productoSustituto || $productoSustituto['activo'] != 1) {
	                throw new Exception('Producto sustituto no encontrado o no activo');
	            }
	
	            // 3. Actualizar el producto original con información del sustituto
	            $precioSustituto = $productoSustituto['precio'];
	            $subtotal = $cantidad * $precioSustituto;
	            $porcentajeIva = (float)($productoSustituto['iva'] ?? 0);
	            $iva = $subtotal * ($porcentajeIva / 100);
	            
	            // ACTUALIZAR el producto original en lugar de crear uno nuevo
	            $stmtUpdate = $this->db->prepare("
	                UPDATE azu_pedidos_productos 
	                SET 
	                    servido = 'sustituido',
	                    cantidad = ?,
	                    precio_unidad = ?,
	                    iva = ?,
	                    subtotal = ?
	                WHERE id = ?
	            ");
	            $stmtUpdate->execute([$cantidad, $precioSustituto, $iva, $subtotal, $productoId]);
	
	            // 4. Registrar la sustitución en azu_pedidos_sustituciones
	            $stmtEnvio = $this->db->prepare("SELECT id_envio FROM azu_envios WHERE id_pedido = ?");
	            $stmtEnvio->execute([$pedidoId]);
	            $envio = $stmtEnvio->fetch();
	            $idEnvio = $envio ? $envio['id_envio'] : null;
	
	            if ($idEnvio) {
	                $stmtSustitucion = $this->db->prepare("
	                    INSERT INTO azu_pedidos_sustituciones 
	                    (id_sustituido, id_sustituto, id_envio, cantidad, precio, iva, subtotal) 
	                    VALUES (?, ?, ?, ?, ?, ?, ?)
	                ");
	                $stmtSustitucion->execute([
	                    $productoOriginal['id_producto'],
	                    $idProductoSustituto,
	                    $idEnvio,
	                    $cantidad,
	                    $precioSustituto,
	                    $porcentajeIva,
	                    $subtotal
	                ]);
	            }
	
	            // 5. Recalcular totales del pedido
	            $totalesActualizados = $this->recalcularTotalesPedido($pedidoId);
	                
	            // 6. Actualizar estado del pedido automáticamente
	            $this->actualizarEstadoPedidoAutomatico($pedidoId, $totalesActualizados);
	
	            // Confirmar transacción
	            $this->db->commit();
	
	            // Devolver productos y resumen actualizados
	            $productosActualizados = $this->getProductosPedido($pedidoId);
	            $resumenActualizado = $this->getResumenPedido($pedidoId);
	
	            jsonResponse([
	                'success' => true,
	                'message' => 'Producto sustituido exitosamente',
	                'producto_original' => $productoOriginal['id_producto'],
	                'producto_sustituto' => $idProductoSustituto,
	                'cantidad' => $cantidad,
	                'totales' => $totalesActualizados,
	                'productos' => $productosActualizados,
	                'resumen' => $resumenActualizado,
	            ]);
	
	        } catch (Exception $e) {
	            $this->db->rollback();
	            throw $e;
	        }
	
	    } catch (Exception $e) {
	        errorResponse('Error al sustituir producto: ' . $e->getMessage(), 500);
	    }
	}

    // NUEVO: Método para actualizar observaciones de bultos
    private function updateObservacionesBultos($pedidoId) {
        try {
            // Validar que el pedido existe
            $stmtPedido = $this->db->prepare("SELECT id_pedido FROM azu_pedidos WHERE id_pedido = ?");
            $stmtPedido->execute([$pedidoId]);
            if (!$stmtPedido->fetch()) {
                errorResponse('Pedido no encontrado', 404);
            }

            // Obtener datos del request
            $input = json_decode(file_get_contents('php://input'), true);
            
            if (!isset($input['observaciones_bultos'])) {
                errorResponse('Campo observaciones_bultos requerido', 400);
            }

            $observacionesBultos = $input['observaciones_bultos'];
            
            // Validar que sea un JSON válido
            $bultosData = json_decode($observacionesBultos, true);
            if (json_last_error() !== JSON_ERROR_NONE) {
                errorResponse('Formato de observaciones_bultos inválido', 400);
            }

            // Validar estructura de datos de bultos
            $camposRequeridos = ['seco', 'refrigerado', 'congelado', 'otro'];
            foreach ($camposRequeridos as $campo) {
                if (!isset($bultosData[$campo]) || !is_numeric($bultosData[$campo])) {
                    errorResponse("Campo '$campo' requerido y debe ser numérico", 400);
                }
            }

            // Actualizar observaciones_bultos en la base de datos
            $stmt = $this->db->prepare("
                UPDATE azu_pedidos 
                SET observaciones_bultos = ?, 
                    fecha_modificacion = NOW() 
                WHERE id_pedido = ?
            ");
            
            $stmt->execute([$observacionesBultos, $pedidoId]);
            
            if ($stmt->rowCount() === 0) {
                errorResponse('No se pudo actualizar el pedido', 500);
            }

            // Calcular total de bultos
            $totalBultos = array_sum($bultosData);

            // Respuesta exitosa
            jsonResponse([
                'success' => true,
                'message' => 'Observaciones de bultos actualizadas correctamente',
                'pedido_id' => (int)$pedidoId,
                'observaciones_bultos' => $bultosData,
                'total_bultos' => $totalBultos,
                'timestamp' => date('Y-m-d H:i:s')
            ]);

        } catch (Exception $e) {
            errorResponse('Error al actualizar observaciones de bultos: ' . $e->getMessage(), 500);
        }
    }
}
?>


