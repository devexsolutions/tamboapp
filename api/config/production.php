<?php
// Configuración de producción para la API de Tambo

return [
    'database' => [
        'host' => 'localhost',
        'port' => 3306,
        'database' => 'tambo_db',
        'username' => 'stambo',
        'password' => 'Z2SjhQj9ej4_*jmg',
        'charset' => 'utf8mb4',
        'options' => [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    ],
    
    'jwt' => [
        'secret' => 'your_jwt_secret_key_here_change_this_in_production',
        'algorithm' => 'HS256',
        'expiration' => 86400, // 24 horas
    ],
    
    'cors' => [
        'allowed_origins' => [
            'http://localhost:3000',
            'https://your-flutter-app-domain.com',
            'https://your-admin-panel-domain.com'
        ],
        'allowed_methods' => ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
        'allowed_headers' => ['Content-Type', 'Authorization', 'X-Requested-With'],
        'max_age' => 86400,
    ],
    
    'security' => [
        'rate_limit' => [
            'enabled' => true,
            'requests_per_minute' => 60,
            'requests_per_hour' => 1000,
        ],
        'password_hash' => [
            'algorithm' => PASSWORD_ARGON2ID,
            'options' => [
                'memory_cost' => 65536,
                'time_cost' => 4,
                'threads' => 3,
            ]
        ]
    ],
    
    'logging' => [
        'enabled' => true,
        'level' => 'ERROR', // DEBUG, INFO, WARNING, ERROR
        'file' => '/var/log/tambo-api/api.log',
        'max_files' => 30,
    ],
    
    'cache' => [
        'enabled' => true,
        'ttl' => 300, // 5 minutos
        'prefix' => 'tambo_api_',
    ],
    
    'pagination' => [
        'default_limit' => 20,
        'max_limit' => 100,
    ],
    
    'uploads' => [
        'max_file_size' => 5242880, // 5MB
        'allowed_types' => ['jpg', 'jpeg', 'png', 'gif', 'pdf'],
        'upload_path' => '/var/www/uploads/tambo/',
    ]
];
?>