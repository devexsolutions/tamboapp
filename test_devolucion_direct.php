<?php
// Script para probar la API de devoluciones directamente

echo "=== PRUEBA DIRECTA DE DEVOLUCIÓN ===\n";
echo "Fecha: " . date('Y-m-d H:i:s') . "\n\n";

// Simular variables de entorno como si fuera una petición real
$_SERVER['REQUEST_METHOD'] = 'POST';
$_SERVER['REQUEST_URI'] = '/api/devoluciones/123';
$_SERVER['HTTP_CONTENT_TYPE'] = 'application/json';
$_SERVER['HTTP_AUTHORIZATION'] = 'Bearer valid_token_123';

// Simular input JSON
$input_data = [
    'importe_devolucion' => 25.50,
    'motivo' => 'Producto no disponible'
];

// Crear un archivo temporal con el input JSON
file_put_contents('php://input', json_encode($input_data));

echo "Datos de entrada simulados:\n";
echo "Método: " . $_SERVER['REQUEST_METHOD'] . "\n";
echo "URI: " . $_SERVER['REQUEST_URI'] . "\n";
echo "Input: " . json_encode($input_data) . "\n\n";

echo "=== INICIANDO PROCESAMIENTO ===\n";

// Capturar toda la salida
ob_start();

try {
    // Incluir el archivo principal de la API
    include 'api/index.php';
} catch (Exception $e) {
    echo "EXCEPCIÓN CAPTURADA: " . $e->getMessage() . "\n";
    echo "Archivo: " . $e->getFile() . "\n";
    echo "Línea: " . $e->getLine() . "\n";
    echo "Trace: " . $e->getTraceAsString() . "\n";
}

$output = ob_get_contents();
ob_end_clean();

echo "\n=== SALIDA CAPTURADA ===\n";
echo "Longitud: " . strlen($output) . " caracteres\n";
echo "Contenido:\n";
echo $output;
echo "\n\n=== FIN SALIDA ===\n";

// Mostrar los primeros caracteres en hexadecimal para detectar HTML
echo "\n=== ANÁLISIS HEXADECIMAL (primeros 100 caracteres) ===\n";
for ($i = 0; $i < min(100, strlen($output)); $i++) {
    $char = $output[$i];
    $hex = sprintf('%02X', ord($char));
    $printable = (ord($char) >= 32 && ord($char) <= 126) ? $char : '.';
    echo sprintf('%02d: %s (%s) %s\n', $i, $hex, $printable, $char === '<' ? '← HTML START' : '');
}

echo "\n=== PRUEBA COMPLETADA ===\n";