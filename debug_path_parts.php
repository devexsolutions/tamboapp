<?php

// Simular diferentes URLs para ver cómo se procesan
$test_urls = [
    '/api/devoluciones/procesar',
    '/api/devoluciones/consultar/123',
    '/api/devoluciones/historial/456',
    '/api/devoluciones',
    '/devoluciones/procesar'
];

foreach ($test_urls as $test_url) {
    echo "🔍 Testing URL: $test_url\n";
    echo "=====================================\n";
    
    // Simular el procesamiento del index.php
    $path = parse_url($test_url, PHP_URL_PATH);
    echo "1. Path original: $path\n";
    
    $path = str_replace('/api', '', $path);
    echo "2. Path sin /api: $path\n";
    
    $path_parts = explode('/', trim($path, '/'));
    echo "3. Path parts: " . print_r($path_parts, true);
    
    $endpoint = $path_parts[0] ?? '';
    echo "4. Endpoint: '$endpoint'\n";
    
    $controller_parts = array_slice($path_parts, 1);
    echo "5. Parts para controller: " . print_r($controller_parts, true);
    
    echo "\n";
}
?>