<?php
// API REST para Tambo Admin

// LOGGING INICIAL - Capturar cualquier output previo
ob_start();
$initial_output = ob_get_contents();
if (!empty($initial_output)) {
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Output inicial detectado: " . json_encode($initial_output));
}

// Configurar manejo de errores
ini_set('display_errors', 0);
ini_set('log_errors', 1);
error_reporting(E_ALL);

// Capturar errores PHP
set_error_handler(function($severity, $message, $file, $line) {
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - PHP Error: $message en $file:$line");
    return false;
});

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

// Log headers enviados
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Headers enviados: " . json_encode(headers_list()));

// Manejar preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Incluir archivos necesarios
require_once 'config/database.php';
require_once 'middleware/AuthMiddleware.php';
require_once 'utils/Logger.php';
require_once 'controllers/AuthController.php';
require_once 'controllers/PedidosController.php';
require_once 'controllers/ClientesController.php';
require_once 'controllers/ProductosController.php';
require_once 'controllers/EstadisticasController.php';
require_once 'controllers/CategoriasController.php';
require_once 'controllers/SustitucionesController.php';
require_once 'controllers/DevolucionPedidoController.php';

// Inicializar conexión a la base de datos
$database = getDB();

// Inicializar logger
Logger::init();

// Obtener la ruta de la URL
$request_uri = $_SERVER['REQUEST_URI'];
$path = parse_url($request_uri, PHP_URL_PATH);
$path = str_replace('/api', '', $path);
$method = $_SERVER['REQUEST_METHOD'];

// LOGGING DETALLADO DE LA PETICIÓN
$startTime = microtime(true);
$raw_input = file_get_contents('php://input');
$all_headers = getallheaders();

error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - === INICIO PETICIÓN ===");
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Método: $method");
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - URI: $request_uri");
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Path: $path");
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Headers recibidos: " . json_encode($all_headers));
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - GET: " . json_encode($_GET));
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - POST: " . json_encode($_POST));
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Raw input: " . $raw_input);
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer output antes de controlador: '" . ob_get_contents() . "'");

// Log del request
Logger::logRequest($method, $path, $_REQUEST);

$path_parts = explode('/', trim($path, '/'));
$endpoint = $path_parts[0] ?? '';

try {
    switch ($endpoint) {
        case 'auth':
            $controller = new AuthController();
            break;
        case 'pedidos':
            $controller = new PedidosController();
            break;
        case 'clientes':
            $controller = new ClientesController();
            break;
        case 'productos':
            $controller = new ProductosController();
            break;
        case 'estadisticas':
            $controller = new EstadisticasController();
            break;
        case 'categorias':
            $controller = new CategoriasController($database);
            break;
        case 'sustituciones':
            $controller = new SustitucionesController();
            break;
        case 'devoluciones':
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Creando DevolucionPedidoController");
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer output antes de crear controlador: '" . ob_get_contents() . "'");
            $controller = new DevolucionPedidoController();
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - DevolucionPedidoController creado exitosamente");
            error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer output después de crear controlador: '" . ob_get_contents() . "'");
            break;
        default:
            http_response_code(404);
            echo json_encode(['error' => 'Endpoint no encontrado']);
            Logger::logResponse(404, round((microtime(true) - $startTime) * 1000));
            exit();
    }

    // Llamar al método correspondiente del controlador
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Llamando handleRequest con método: $method y path_parts: " . json_encode(array_slice($path_parts, 1)));
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer output antes de handleRequest: '" . ob_get_contents() . "'");
    
    $controller->handleRequest($method, array_slice($path_parts, 1));
    
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - handleRequest completado");
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer output después de handleRequest: '" . ob_get_contents() . "'");
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Headers enviados después de handleRequest: " . json_encode(headers_list()));
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - HTTP response code: " . http_response_code());
    
    // Log de respuesta exitosa
    Logger::logResponse(http_response_code(), round((microtime(true) - $startTime) * 1000));

} catch (Exception $e) {
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - === EXCEPCIÓN CAPTURADA ===");
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Mensaje: " . $e->getMessage());
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Archivo: " . $e->getFile());
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Línea: " . $e->getLine());
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Trace: " . $e->getTraceAsString());
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer output en excepción: '" . ob_get_contents() . "'");
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Headers antes de error response: " . json_encode(headers_list()));
    
    // Limpiar cualquier output previo que pueda estar causando el HTML
    ob_clean();
    
    Logger::logError($e);
    http_response_code(500);
    
    $error_response = [
        'error' => 'Error interno del servidor',
        'message' => $e->getMessage()
    ];
    
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Enviando error response: " . json_encode($error_response));
    echo json_encode($error_response);
    
    error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer output después de error response: '" . ob_get_contents() . "'");
     Logger::logResponse(500, round((microtime(true) - $startTime) * 1000));
}

// Log final del estado de la respuesta
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - === FIN PETICIÓN ===");
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Buffer output final: '" . ob_get_contents() . "'");
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - Headers finales: " . json_encode(headers_list()));
error_log("[DEVOLUCION_DEBUG] " . date('Y-m-d H:i:s') . " - HTTP response code final: " . http_response_code());

// Enviar el buffer de salida
ob_end_flush();
?>