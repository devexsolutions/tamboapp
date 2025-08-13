<?php
require_once 'config/database.php';

class AuthController {
    private $db;

    public function __construct() {
        $this->db = getDB();
    }

    public function handleRequest($method, $path_parts) {
        switch ($method) {
            case 'POST':
                if (empty($path_parts[0])) {
                    $this->login();
                } elseif ($path_parts[0] === 'logout') {
                    $this->logout();
                }
                break;
            case 'GET':
                if ($path_parts[0] === 'me') {
                    $this->getCurrentUser();
                }
                break;
            default:
                errorResponse('Método no permitido', 405);
        }
    }

    private function login() {
        $input = json_decode(file_get_contents('php://input'), true);
        
        if (!isset($input['email']) || !isset($input['password'])) {
            errorResponse('Email y contraseña son requeridos');
        }

        $email = $input['email'];
        $password = $input['password'];

        try {
            $stmt = $this->db->prepare("
                SELECT id_cliente, nombre, apellidos, email, telefono, activo 
                FROM azu_clientes 
                WHERE email = ? AND activo = 1
            ");
            
            $stmt->execute([$email]);
            $user = $stmt->fetch();

            if (!$user) {
                errorResponse('Credenciales inválidas', 401);
            }

            // Por simplicidad, validamos con una contraseña fija
            // En producción, usar password_verify() con hash
            if ($password !== 'admin123') {
                errorResponse('Credenciales inválidas', 401);
            }

            // Generar token simple (en producción usar JWT)
            $token = 'valid_token_123';

            jsonResponse([
                'success' => true,
                'token' => $token,
                'user' => [
                    'id' => $user['id_cliente'],
                    'nombre' => $user['nombre'],
                    'apellidos' => $user['apellidos'],
                    'email' => $user['email'],
                    'telefono' => $user['telefono'],
                    'activo' => (bool)$user['activo']
                ]
            ]);

        } catch (Exception $e) {
            errorResponse('Error en el servidor: ' . $e->getMessage(), 500);
        }
    }

    private function logout() {
        // En una implementación real, invalidaríamos el token
        jsonResponse(['success' => true, 'message' => 'Sesión cerrada correctamente']);
    }

    private function getCurrentUser() {
        $token = getAuthToken();
        
        if (!validateToken($token)) {
            errorResponse('Token inválido', 401);
        }

        // Por simplicidad, devolvemos un usuario fijo
        // En producción, extraer el ID del token JWT
        try {
            $stmt = $this->db->prepare("
                SELECT id_cliente, nombre, apellidos, email, telefono, activo 
                FROM azu_clientes 
                WHERE id_cliente = 1 AND activo = 1
            ");
            $stmt->execute();
            $user = $stmt->fetch();

            if (!$user) {
                errorResponse('Usuario no encontrado', 404);
            }

            jsonResponse([
                'id' => $user['id_cliente'],
                'nombre' => $user['nombre'],
                'apellidos' => $user['apellidos'],
                'email' => $user['email'],
                'telefono' => $user['telefono'],
                'activo' => (bool)$user['activo']
            ]);

        } catch (Exception $e) {
            errorResponse('Error en el servidor: ' . $e->getMessage(), 500);
        }
    }
}
?>