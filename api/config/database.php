<?php
class Database {
    private $host = '127.0.0.1';
    private $port = 3306;
    private $db_name = 'supertambo';
    private $username = 'stambo';
    private $password = 'Z2SjhQj9ej4_*jmg';
    private $conn;

    public function getConnection() {
        $this->conn = null;

        try {
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Intentando conectar a la base de datos");
            $dsn = "mysql:host=" . $this->host . ";port=" . $this->port . ";dbname=" . $this->db_name . ";charset=utf8mb4";
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - DSN: $dsn");
            
            $this->conn = new PDO($dsn, $this->username, $this->password);
            $this->conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
            $this->conn->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
            
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Conexión a base de datos exitosa");
        } catch(PDOException $exception) {
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Error de conexión PDO: " . $exception->getMessage());
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer en error de conexión: '" . ob_get_contents() . "'");
            throw new Exception("Error de conexión: " . $exception->getMessage());
        }

        return $this->conn;
    }
}

// Función helper para obtener conexión
function getDB() {
    $database = new Database();
    return $database->getConnection();
}

// Función helper para respuestas JSON
function jsonResponse($data, $status_code = 200) {
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - jsonResponse llamada desde database.php con status: $status_code");
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - jsonResponse data: " . json_encode($data));
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer antes de jsonResponse: '" . ob_get_contents() . "'");
    
    http_response_code($status_code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - jsonResponse enviada, terminando ejecución");
    exit();
}

// Función helper para errores
function errorResponse($message, $status_code = 400) {
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - errorResponse llamada desde database.php con mensaje: $message y status: $status_code");
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer antes de errorResponse: '" . ob_get_contents() . "'");
    
    jsonResponse(['error' => $message], $status_code);
}

// Función helper para validar token JWT (simplificado)
function validateToken($token) {
    // Por ahora, validación simple - en producción usar JWT real
    if (empty($token) || $token !== 'valid_token_123') {
        return false;
    }
    return true;
}

// Función helper para obtener token del header
function getAuthToken() {
    $headers = getallheaders();
    if (isset($headers['Authorization'])) {
        return str_replace('Bearer ', '', $headers['Authorization']);
    }
    return null;
}
?>