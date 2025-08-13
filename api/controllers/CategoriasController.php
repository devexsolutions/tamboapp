<?php

class CategoriasController {
    private $db;
    
    public function __construct($database) {
        $this->db = $database;
    }
    
    /**
     * Manejar requests HTTP
     */
    public function handleRequest($method, $path_parts) {
        switch ($method) {
            case 'GET':
                if (empty($path_parts[0])) {
                    // GET /api/categorias
                    $this->getCategorias();
                } else {
                    // GET /api/categorias/{id_tambo}
                    $this->getCategoriaById($path_parts[0]);
                }
                break;
                
            case 'POST':
                if (isset($path_parts[0]) && $path_parts[0] === 'mapeo') {
                    // POST /api/categorias/mapeo
                    $this->getMapeoCategoriasById();
                } else {
                    http_response_code(404);
                    echo json_encode(['error' => 'Endpoint no encontrado']);
                }
                break;
                
            default:
                http_response_code(405);
                echo json_encode(['error' => 'Método no permitido']);
                break;
        }
    }
    
    /**
     * Obtener todas las categorías activas
     * GET /api/categorias
     */
    public function getCategorias() {
        try {
            $query = "SELECT id_tambo, seccion, grupo, familia, nombre, activo 
                     FROM azu_categorias_tambo 
                     WHERE activo = 1 
                     ORDER BY nombre ASC";
            
            $stmt = $this->db->prepare($query);
            $stmt->execute();
            $categorias = $stmt->fetchAll(PDO::FETCH_ASSOC);
            
            // Formatear respuesta
            $response = [
                'success' => true,
                'data' => $categorias,
                'total' => count($categorias),
                'timestamp' => date('Y-m-d H:i:s')
            ];
            
            header('Content-Type: application/json');
            echo json_encode($response);
            
        } catch (Exception $e) {
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'error' => 'Error al obtener categorías: ' . $e->getMessage(),
                'timestamp' => date('Y-m-d H:i:s')
            ]);
        }
    }
    
    /**
     * Obtener categoría por ID de tambo
     * GET /api/categorias/{id_tambo}
     */
    public function getCategoriaById($id_tambo) {
        try {
            $query = "SELECT id_tambo, seccion, grupo, familia, nombre, activo 
                     FROM azu_categorias_tambo 
                     WHERE id_tambo = :id_tambo AND activo = 1";
            
            $stmt = $this->db->prepare($query);
            $stmt->bindParam(':id_tambo', $id_tambo, PDO::PARAM_INT);
            $stmt->execute();
            $categoria = $stmt->fetch(PDO::FETCH_ASSOC);
            
            if ($categoria) {
                $response = [
                    'success' => true,
                    'data' => $categoria,
                    'timestamp' => date('Y-m-d H:i:s')
                ];
            } else {
                http_response_code(404);
                $response = [
                    'success' => false,
                    'error' => 'Categoría no encontrada',
                    'timestamp' => date('Y-m-d H:i:s')
                ];
            }
            
            header('Content-Type: application/json');
            echo json_encode($response);
            
        } catch (Exception $e) {
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'error' => 'Error al obtener categoría: ' . $e->getMessage(),
                'timestamp' => date('Y-m-d H:i:s')
            ]);
        }
    }
    
    /**
     * Obtener mapeo de categorías para múltiples IDs de tambo
     * POST /api/categorias/mapeo
     * Body: {"ids_tambo": [1, 2, 3, ...]}
     */
    public function getMapeoCategoriasById() {
        try {
            $input = json_decode(file_get_contents('php://input'), true);
            
            if (!isset($input['ids_tambo']) || !is_array($input['ids_tambo'])) {
                http_response_code(400);
                echo json_encode([
                    'success' => false,
                    'error' => 'Se requiere un array de ids_tambo',
                    'timestamp' => date('Y-m-d H:i:s')
                ]);
                return;
            }
            
            $ids_tambo = array_map('intval', $input['ids_tambo']);
            $placeholders = str_repeat('?,', count($ids_tambo) - 1) . '?';
            
            $query = "SELECT id_tambo, nombre 
                     FROM azu_categorias_tambo 
                     WHERE id_tambo IN ($placeholders) AND activo = 1";
            
            $stmt = $this->db->prepare($query);
            $stmt->execute($ids_tambo);
            $categorias = $stmt->fetchAll(PDO::FETCH_ASSOC);
            
            // Crear mapeo id_tambo => nombre
            $mapeo = [];
            foreach ($categorias as $categoria) {
                $mapeo[$categoria['id_tambo']] = $categoria['nombre'];
            }
            
            $response = [
                'success' => true,
                'data' => $mapeo,
                'total' => count($mapeo),
                'timestamp' => date('Y-m-d H:i:s')
            ];
            
            header('Content-Type: application/json');
            echo json_encode($response);
            
        } catch (Exception $e) {
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'error' => 'Error al obtener mapeo de categorías: ' . $e->getMessage(),
                'timestamp' => date('Y-m-d H:i:s')
            ]);
        }
    }
}

?>