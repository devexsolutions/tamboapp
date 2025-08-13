<?php

class Logger {
    private static $logFile = null;
    private static $enabled = true;
    
    public static function init($logFile = null, $enabled = true) {
        self::$logFile = $logFile ?: __DIR__ . '/../logs/api.log';
        self::$enabled = $enabled;
        
        // Crear directorio de logs si no existe
        $logDir = dirname(self::$logFile);
        if (!is_dir($logDir)) {
            mkdir($logDir, 0755, true);
        }
    }
    
    public static function info($message, $context = []) {
        self::log('INFO', $message, $context);
    }
    
    public static function warning($message, $context = []) {
        self::log('WARNING', $message, $context);
    }
    
    public static function error($message, $context = []) {
        self::log('ERROR', $message, $context);
    }
    
    public static function debug($message, $context = []) {
        self::log('DEBUG', $message, $context);
    }
    
    private static function log($level, $message, $context = []) {
        if (!self::$enabled) {
            return;
        }
        
        $timestamp = date('Y-m-d H:i:s');
        $contextStr = !empty($context) ? ' ' . json_encode($context) : '';
        $logEntry = "[{$timestamp}] {$level}: {$message}{$contextStr}" . PHP_EOL;
        
        // Escribir al archivo de log
        if (self::$logFile) {
            file_put_contents(self::$logFile, $logEntry, FILE_APPEND | LOCK_EX);
        }
        
        // También escribir a error_log en caso de errores
        if ($level === 'ERROR') {
            error_log($logEntry);
        }
    }
    
    public static function logRequest($method, $uri, $params = [], $user = null) {
        $userInfo = $user ? "User: {$user['id']} ({$user['email']})" : 'Anonymous';
        $paramsStr = !empty($params) ? json_encode($params) : 'No params';
        
        self::info("API Request: {$method} {$uri}", [
            'user' => $userInfo,
            'params' => $paramsStr,
            'ip' => $_SERVER['REMOTE_ADDR'] ?? 'Unknown',
            'user_agent' => $_SERVER['HTTP_USER_AGENT'] ?? 'Unknown'
        ]);
    }
    
    public static function logResponse($statusCode, $responseTime = null) {
        $timeStr = $responseTime ? " ({$responseTime}ms)" : '';
        self::info("API Response: {$statusCode}{$timeStr}");
    }
    
    public static function logError($error, $context = []) {
        $errorMessage = is_string($error) ? $error : $error->getMessage();
        $errorContext = $context;
        
        if ($error instanceof Exception) {
            $errorContext['file'] = $error->getFile();
            $errorContext['line'] = $error->getLine();
            $errorContext['trace'] = $error->getTraceAsString();
        }
        
        self::error($errorMessage, $errorContext);
    }
}

?>