<?php
// API REST para Tambo Admin
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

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

// Inicializar logger
Logger::init();

// Obtener la ruta de la URL
$request_uri = $_SERVER['REQUEST_URI'];
$path = parse_url($request_uri, PHP_URL_PATH);
$path = str_replace('/api', '', $path);
$method = $_SERVER['REQUEST_METHOD'];

// Log del request
$startTime = microtime(true);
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
        default:
            http_response_code(404);
            echo json_encode(['error' => 'Endpoint no encontrado']);
            Logger::logResponse(404, round((microtime(true) - $startTime) * 1000));
            exit();
    }

    // Llamar al método correspondiente del controlador
    $controller->handleRequest($method, array_slice($path_parts, 1));
    
    // Log de respuesta exitosa
    Logger::logResponse(http_response_code(), round((microtime(true) - $startTime) * 1000));

} catch (Exception $e) {
    Logger::logError($e);
    http_response_code(500);
    echo json_encode([
        'error' => 'Error interno del servidor',
        'message' => $e->getMessage()
    ]);
    Logger::logResponse(500, round((microtime(true) - $startTime) * 1000));
}
?>