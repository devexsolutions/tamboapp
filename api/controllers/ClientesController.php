<?php
require_once 'config/database.php';

class ClientesController {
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
                    $this->getAllClientes();
                } elseif ($path_parts[0] === 'search') {
                    $this->searchClientes();
                } else {
                    $this->getClienteById($path_parts[0]);
                }
                break;
            case 'POST':
                $this->createCliente();
                break;
            case 'PUT':
                if (!empty($path_parts[0])) {
                    $this->updateCliente($path_parts[0]);
                }
                break;
            case 'DELETE':
                if (!empty($path_parts[0])) {
                    $this->deleteCliente($path_parts[0]);
                }
                break;
            default:
                errorResponse('Método no permitido', 405);
        }
    }

    private function getAllClientes() {
        try {
            $page = $_GET['page'] ?? 1;
            $limit = $_GET['limit'] ?? 20;
            $activo = $_GET['activo'] ?? null;

            $offset = ($page - 1) * $limit;

            $where_conditions = [];
            $params = [];

            if ($activo !== null) {
                $where_conditions[] = "activo = ?";
                $params[] = $activo;
            }

            $where_clause = !empty($where_conditions) ? 'WHERE ' . implode(' AND ', $where_conditions) : '';

            // Consulta principal
            $sql = "
                SELECT 
                    id_cliente,
                    nombre,
                    apellidos,
                    email,
                    telefono,
                    direccion,
                    ciudad,
                    codigo_postal,
                    provincia,
                    activo,
                    fecha_registro,
                    fecha_ultima_compra
                FROM azu_clientes
                $where_clause
                ORDER BY fecha_registro DESC
                LIMIT ? OFFSET ?
            ";

            $params[] = $limit;
            $params[] = $offset;

            $stmt = $this->db->prepare($sql);
            $stmt->execute($params);
            $clientes = $stmt->fetchAll();

            // Obtener estadísticas de cada cliente
            foreach ($clientes as &$cliente) {
                $cliente['estadisticas'] = $this->getEstadisticasCliente($cliente['id_cliente']);
            }

            // Contar total de clientes
            $count_sql = "SELECT COUNT(*) as total FROM azu_clientes $where_clause";
            $count_params = array_slice($params, 0, -2); // Remover limit y offset
            $count_stmt = $this->db->prepare($count_sql);
            $count_stmt->execute($count_params);
            $total = $count_stmt->fetch()['total'];

            jsonResponse([
                'clientes' => $clientes,
                'pagination' => [
                    'current_page' => (int)$page,
                    'per_page' => (int)$limit,
                    'total' => (int)$total,
                    'total_pages' => ceil($total / $limit)
                ]
            ]);

        } catch (Exception $e) {
            errorResponse('Error al obtener clientes: ' . $e->getMessage(), 500);
        }
    }

    private function searchClientes() {
        try {
            $query = $_GET['q'] ?? '';
            
            if (empty($query)) {
                errorResponse('Parámetro de búsqueda requerido');
            }

            $sql = "
                SELECT 
                    id_cliente,
                    nombre,
                    apellidos,
                    email,
                    telefono,
                    direccion,
                    ciudad,
                    codigo_postal,
                    provincia,
                    activo,
                    fecha_registro,
                    fecha_ultima_compra
                FROM azu_clientes
                WHERE 
                    nombre LIKE ? OR
                    apellidos LIKE ? OR
                    email LIKE ? OR
                    telefono LIKE ?
                ORDER BY fecha_registro DESC
                LIMIT 50
            ";

            $search_term = "%$query%";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$search_term, $search_term, $search_term, $search_term]);
            $clientes = $stmt->fetchAll();

            // Obtener estadísticas de cada cliente
            foreach ($clientes as &$cliente) {
                $cliente['estadisticas'] = $this->getEstadisticasCliente($cliente['id_cliente']);
            }

            jsonResponse(['clientes' => $clientes]);

        } catch (Exception $e) {
            errorResponse('Error en la búsqueda de clientes: ' . $e->getMessage(), 500);
        }
    }

    private function getClienteById($id) {
        try {
            $sql = "
                SELECT 
                    id_cliente,
                    nombre,
                    apellidos,
                    email,
                    telefono,
                    direccion,
                    ciudad,
                    codigo_postal,
                    provincia,
                    activo,
                    fecha_registro,
                    fecha_ultima_compra
                FROM azu_clientes
                WHERE id_cliente = ?
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id]);
            $cliente = $stmt->fetch();

            if (!$cliente) {
                errorResponse('Cliente no encontrado', 404);
            }

            // Obtener estadísticas del cliente
            $cliente['estadisticas'] = $this->getEstadisticasCliente($id);

            // Obtener últimos pedidos
            $cliente['ultimos_pedidos'] = $this->getUltimosPedidosCliente($id);

            jsonResponse($cliente);

        } catch (Exception $e) {
            errorResponse('Error al obtener cliente: ' . $e->getMessage(), 500);
        }
    }

    private function createCliente() {
        try {
            $input = json_decode(file_get_contents('php://input'), true);
            
            $required_fields = ['nombre', 'apellidos', 'email', 'telefono'];
            foreach ($required_fields as $field) {
                if (!isset($input[$field]) || empty($input[$field])) {
                    errorResponse("El campo $field es requerido");
                }
            }

            // Verificar que el email no exista
            $stmt = $this->db->prepare("SELECT id_cliente FROM azu_clientes WHERE email = ?");
            $stmt->execute([$input['email']]);
            if ($stmt->fetch()) {
                errorResponse('El email ya está registrado');
            }

            $sql = "
                INSERT INTO azu_clientes (
                    nombre, apellidos, email, telefono, direccion, 
                    ciudad, codigo_postal, provincia, activo, fecha_registro
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, NOW())
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([
                $input['nombre'],
                $input['apellidos'],
                $input['email'],
                $input['telefono'],
                $input['direccion'] ?? null,
                $input['ciudad'] ?? null,
                $input['codigo_postal'] ?? null,
                $input['provincia'] ?? null
            ]);

            $cliente_id = $this->db->lastInsertId();

            jsonResponse([
                'success' => true,
                'message' => 'Cliente creado correctamente',
                'cliente_id' => $cliente_id
            ], 201);

        } catch (Exception $e) {
            errorResponse('Error al crear cliente: ' . $e->getMessage(), 500);
        }
    }

    private function updateCliente($id) {
        try {
            $input = json_decode(file_get_contents('php://input'), true);
            
            // Verificar que el cliente existe
            $stmt = $this->db->prepare("SELECT id_cliente FROM azu_clientes WHERE id_cliente = ?");
            $stmt->execute([$id]);
            if (!$stmt->fetch()) {
                errorResponse('Cliente no encontrado', 404);
            }

            $update_fields = [];
            $params = [];

            $allowed_fields = ['nombre', 'apellidos', 'email', 'telefono', 'direccion', 'ciudad', 'codigo_postal', 'provincia', 'activo'];
            
            foreach ($allowed_fields as $field) {
                if (isset($input[$field])) {
                    $update_fields[] = "$field = ?";
                    $params[] = $input[$field];
                }
            }

            if (empty($update_fields)) {
                errorResponse('No hay campos para actualizar');
            }

            $params[] = $id;
            $sql = "UPDATE azu_clientes SET " . implode(', ', $update_fields) . " WHERE id_cliente = ?";
            
            $stmt = $this->db->prepare($sql);
            $stmt->execute($params);

            jsonResponse(['success' => true, 'message' => 'Cliente actualizado correctamente']);

        } catch (Exception $e) {
            errorResponse('Error al actualizar cliente: ' . $e->getMessage(), 500);
        }
    }

    private function deleteCliente($id) {
        try {
            // En lugar de eliminar, desactivar el cliente
            $stmt = $this->db->prepare("UPDATE azu_clientes SET activo = 0 WHERE id_cliente = ?");
            $stmt->execute([$id]);

            if ($stmt->rowCount() === 0) {
                errorResponse('Cliente no encontrado', 404);
            }

            jsonResponse(['success' => true, 'message' => 'Cliente desactivado correctamente']);

        } catch (Exception $e) {
            errorResponse('Error al desactivar cliente: ' . $e->getMessage(), 500);
        }
    }

    private function getEstadisticasCliente($cliente_id) {
        try {
            $sql = "
                SELECT 
                    COUNT(*) as total_pedidos,
                    SUM(CASE WHEN estado != 'cancelado' THEN total ELSE 0 END) as total_gastado,
                    AVG(CASE WHEN estado != 'cancelado' THEN total END) as ticket_promedio,
                    MAX(fecha_pedido) as ultima_compra
                FROM azu_pedidos
                WHERE id_cliente = ?
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$cliente_id]);
            $stats = $stmt->fetch();

            return [
                'total_pedidos' => (int)($stats['total_pedidos'] ?? 0),
                'total_gastado' => (float)($stats['total_gastado'] ?? 0),
                'ticket_promedio' => (float)($stats['ticket_promedio'] ?? 0),
                'ultima_compra' => $stats['ultima_compra']
            ];

        } catch (Exception $e) {
            return [
                'total_pedidos' => 0,
                'total_gastado' => 0.0,
                'ticket_promedio' => 0.0,
                'ultima_compra' => null
            ];
        }
    }

    private function getUltimosPedidosCliente($cliente_id) {
        try {
            $sql = "
                SELECT 
                    id_pedido,
                    fecha_pedido,
                    estado,
                    total,
                    tipo_entrega
                FROM azu_pedidos
                WHERE id_cliente = ?
                ORDER BY fecha_pedido DESC
                LIMIT 5
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$cliente_id]);
            return $stmt->fetchAll();

        } catch (Exception $e) {
            return [];
        }
    }
}
?>