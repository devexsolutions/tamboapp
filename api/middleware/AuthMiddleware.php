<?php

class AuthMiddleware {
    
    public static function authenticate() {
        $headers = getallheaders();
        $authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? null;
        
        if (!$authHeader) {
            http_response_code(401);
            echo json_encode(['error' => 'Token de autorización requerido']);
            exit;
        }
        
        // Extraer token del header "Bearer token"
        if (!preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
            http_response_code(401);
            echo json_encode(['error' => 'Formato de token inválido']);
            exit;
        }
        
        $token = $matches[1];
        
        // Validar token (implementación simplificada)
        if (!self::validateToken($token)) {
            http_response_code(401);
            echo json_encode(['error' => 'Token inválido o expirado']);
            exit;
        }
        
        return self::getUserFromToken($token);
    }
    
    private static function validateToken($token) {
        // Implementación simplificada - en producción usar JWT
        return !empty($token) && strlen($token) > 10;
    }
    
    private static function getUserFromToken($token) {
        // Implementación simplificada - en producción decodificar JWT
        // Por ahora retornamos un usuario de ejemplo
        return [
            'id' => 1,
            'email' => 'admin@tambo.com',
            'role' => 'admin'
        ];
    }
    
    public static function requireRole($requiredRole) {
        $user = self::authenticate();
        
        if ($user['role'] !== $requiredRole && $user['role'] !== 'admin') {
            http_response_code(403);
            echo json_encode(['error' => 'Permisos insuficientes']);
            exit;
        }
        
        return $user;
    }
    
    public static function optionalAuth() {
        $headers = getallheaders();
        $authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? null;
        
        if (!$authHeader) {
            return null;
        }
        
        if (!preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
            return null;
        }
        
        $token = $matches[1];
        
        if (!self::validateToken($token)) {
            return null;
        }
        
        return self::getUserFromToken($token);
    }
}

?>