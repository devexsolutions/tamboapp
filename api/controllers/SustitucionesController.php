<?php
require_once 'config/database.php';

class SustitucionesController {
    private $db;

    public function __construct() {
        $this->db = getDB();
    }

    public function handleRequest($method, $path_parts) {
        switch ($method) {
            case 'GET':
                if (empty($path_parts[0])) {
                    $this->getAllSustituciones();
                } elseif ($path_parts[0] === 'envio') {
                    $this->getSustitucionesByEnvio($path_parts[1] ?? null);
                } else {
                    $this->getSustitucionById($path_parts[0]);
                }
                break;
            case 'POST':
                $this->createSustitucion();
                break;
            case 'PUT':
                if (!empty($path_parts[0])) {
                    $this->updateSustitucion($path_parts[0]);
                }
                break;
            case 'DELETE':
                if (!empty($path_parts[0])) {
                    $this->deleteSustitucion($path_parts[0]);
                }
                break;
            default:
                errorResponse('Método no permitido', 405);
        }
    }

    private function createSustitucion() {
        try {
            $input = json_decode(file_get_contents('php://input'), true);
            
            // Validar campos requeridos
            $required_fields = ['id_sustituido', 'id_sustituto', 'id_envio', 'cantidad', 'precio', 'iva'];
            foreach ($required_fields as $field) {
                if (!isset($input[$field])) {
                    errorResponse("Campo requerido: $field", 400);
                }
            }
    
            // Validar que el producto sustituido existe
            $stmt_sustituido = $this->db->prepare("SELECT id_producto, nombre, activo FROM azu_productos WHERE id_producto = ?");
            $stmt_sustituido->execute([$input['id_sustituido']]);
            $producto_sustituido = $stmt_sustituido->fetch();
            
            if (!$producto_sustituido) {
                errorResponse('El producto a sustituir no existe en la base de datos', 404);
            }
            
            if ($producto_sustituido['activo'] != 1) {
                errorResponse('El producto a sustituir no está activo', 400);
            }
    
            // Validar que el producto sustituto existe y está activo
            $stmt_sustituto = $this->db->prepare("SELECT id_producto, nombre, precio, stock, activo FROM azu_productos WHERE id_producto = ?");
            $stmt_sustituto->execute([$input['id_sustituto']]);
            $producto_sustituto = $stmt_sustituto->fetch();
            
            if (!$producto_sustituto) {
                errorResponse('El producto sustituto no existe en la base de datos', 404);
            }
            
            if ($producto_sustituto['activo'] != 1) {
                errorResponse('El producto sustituto no está activo', 400);
            }
    
            // Validar que hay suficiente stock (opcional)
            if ($producto_sustituto['stock'] < $input['cantidad']) {
                // Solo advertencia, no bloquear la sustitución
                error_log("Advertencia: Stock insuficiente para producto sustituto ID {$input['id_sustituto']}. Stock: {$producto_sustituto['stock']}, Solicitado: {$input['cantidad']}");
            }
    
            // Validar que la cantidad es positiva
            if ($input['cantidad'] <= 0) {
                errorResponse('La cantidad debe ser mayor a 0', 400);
            }
    
            // Calcular subtotal
            $subtotal = $input['cantidad'] * $input['precio'] * (1 + $input['iva'] / 100);
    
            $sql = "INSERT INTO azu_pedidos_sustituciones 
                    (id_sustituido, id_sustituto, id_envio, cantidad, precio, iva, subtotal, fecha_creacion) 
                    VALUES (?, ?, ?, ?, ?, ?, ?, NOW())";
            
            $stmt = $this->db->prepare($sql);
            $result = $stmt->execute([
                $input['id_sustituido'],
                $input['id_sustituto'], 
                $input['id_envio'],
                $input['cantidad'],
                $input['precio'],
                $input['iva'],
                $subtotal
            ]);
    
            if ($result) {
                $id = $this->db->lastInsertId();
                jsonResponse([
                    'success' => true,
                    'message' => 'Sustitución creada exitosamente',
                    'id' => $id,
                    'subtotal' => $subtotal,
                    'producto_sustituido' => $producto_sustituido['nombre'],
                    'producto_sustituto' => $producto_sustituto['nombre']
                ], 201);
            } else {
                errorResponse('Error al crear la sustitución', 500);
            }
    
        } catch (Exception $e) {
            errorResponse('Error al crear sustitución: ' . $e->getMessage(), 500);
        }
    }

    private function getAllSustituciones() {
        try {
            $sql = "SELECT s.*, 
                           p1.nombre as producto_sustituido,
                           p2.nombre as producto_sustituto,
                           e.id_pedido
                    FROM azu_pedidos_sustituciones s
                    LEFT JOIN azu_productos p1 ON s.id_sustituido = p1.id_producto
                    LEFT JOIN azu_productos p2 ON s.id_sustituto = p2.id_producto  
                    LEFT JOIN azu_envios e ON s.id_envio = e.id_envio
                    ORDER BY s.id DESC";
            
            $stmt = $this->db->prepare($sql);
            $stmt->execute();
            $sustituciones = $stmt->fetchAll();

            jsonResponse(['sustituciones' => $sustituciones]);

        } catch (Exception $e) {
            errorResponse('Error al obtener sustituciones: ' . $e->getMessage(), 500);
        }
    }

    private function getSustitucionesByEnvio($id_envio) {
        try {
            if (!$id_envio) {
                errorResponse('ID de envío requerido', 400);
            }

            $sql = "SELECT s.*, 
                           p1.nombre as producto_sustituido,
                           p1.sku as sku_sustituido,
                           p2.nombre as producto_sustituto,
                           p2.sku as sku_sustituto
                    FROM azu_pedidos_sustituciones s
                    LEFT JOIN azu_productos p1 ON s.id_sustituido = p1.id_producto
                    LEFT JOIN azu_productos p2 ON s.id_sustituto = p2.id_producto
                    WHERE s.id_envio = ?
                    ORDER BY s.id DESC";
            
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id_envio]);
            $sustituciones = $stmt->fetchAll();

            jsonResponse(['sustituciones' => $sustituciones]);

        } catch (Exception $e) {
            errorResponse('Error al obtener sustituciones del envío: ' . $e->getMessage(), 500);
        }
    }

    private function getSustitucionById($id) {
        try {
            $sql = "SELECT s.*, 
                           p1.nombre as producto_sustituido,
                           p1.sku as sku_sustituido,
                           p2.nombre as producto_sustituto,
                           p2.sku as sku_sustituto,
                           e.id_pedido
                    FROM azu_pedidos_sustituciones s
                    LEFT JOIN azu_productos p1 ON s.id_sustituido = p1.id_producto
                    LEFT JOIN azu_productos p2 ON s.id_sustituto = p2.id_producto
                    LEFT JOIN azu_envios e ON s.id_envio = e.id_envio
                    WHERE s.id = ?";
            
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id]);
            $sustitucion = $stmt->fetch();

            if ($sustitucion) {
                jsonResponse(['sustitucion' => $sustitucion]);
            } else {
                errorResponse('Sustitución no encontrada', 404);
            }

        } catch (Exception $e) {
            errorResponse('Error al obtener sustitución: ' . $e->getMessage(), 500);
        }
    }

    private function updateSustitucion($id) {
        try {
            $input = json_decode(file_get_contents('php://input'), true);
            
            // Recalcular subtotal si se modifican cantidad, precio o iva
            if (isset($input['cantidad']) || isset($input['precio']) || isset($input['iva'])) {
                // Obtener valores actuales
                $current_sql = "SELECT cantidad, precio, iva FROM azu_pedidos_sustituciones WHERE id = ?";
                $current_stmt = $this->db->prepare($current_sql);
                $current_stmt->execute([$id]);
                $current = $current_stmt->fetch();
                
                if (!$current) {
                    errorResponse('Sustitución no encontrada', 404);
                }
                
                $cantidad = $input['cantidad'] ?? $current['cantidad'];
                $precio = $input['precio'] ?? $current['precio'];
                $iva = $input['iva'] ?? $current['iva'];
                
                $input['subtotal'] = $cantidad * $precio * (1 + $iva / 100);
            }

            $fields = [];
            $values = [];
            
            foreach ($input as $key => $value) {
                if (in_array($key, ['id_sustituido', 'id_sustituto', 'id_envio', 'cantidad', 'precio', 'iva', 'subtotal'])) {
                    $fields[] = "$key = ?";
                    $values[] = $value;
                }
            }
            
            if (empty($fields)) {
                errorResponse('No hay campos para actualizar', 400);
            }
            
            $values[] = $id;
            $sql = "UPDATE azu_pedidos_sustituciones SET " . implode(', ', $fields) . " WHERE id = ?";
            
            $stmt = $this->db->prepare($sql);
            $result = $stmt->execute($values);

            if ($result) {
                jsonResponse(['success' => true, 'message' => 'Sustitución actualizada exitosamente']);
            } else {
                errorResponse('Error al actualizar la sustitución', 500);
            }

        } catch (Exception $e) {
            errorResponse('Error al actualizar sustitución: ' . $e->getMessage(), 500);
        }
    }

    private function deleteSustitucion($id) {
        try {
            $sql = "DELETE FROM azu_pedidos_sustituciones WHERE id = ?";
            $stmt = $this->db->prepare($sql);
            $result = $stmt->execute([$id]);

            if ($result) {
                jsonResponse(['success' => true, 'message' => 'Sustitución eliminada exitosamente']);
            } else {
                errorResponse('Error al eliminar la sustitución', 500);
            }

        } catch (Exception $e) {
            errorResponse('Error al eliminar sustitución: ' . $e->getMessage(), 500);
        }
    }
}

// Funciones auxiliares (si no están definidas en otro lugar)
function jsonResponse($data, $status = 200) {
    http_response_code($status);
    echo json_encode($data);
    exit;
}

function errorResponse($message, $status = 400) {
    http_response_code($status);
    echo json_encode(['error' => $message]);
    exit;
}
?>