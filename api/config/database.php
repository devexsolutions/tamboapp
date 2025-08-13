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
            $dsn = "mysql:host=" . $this->host . ";port=" . $this->port . ";dbname=" . $this->db_name . ";charset=utf8mb4";
            $this->conn = new PDO($dsn, $this->username, $this->password);
            $this->conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
            $this->conn->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
        } catch(PDOException $exception) {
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
    http_response_code($status_code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit();
}

// Función helper para errores
function errorResponse($message, $status_code = 400) {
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