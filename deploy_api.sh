#!/bin/bash

echo "🚀 Desplegando API Tambo Admin"
echo "=============================="

# Configuración
SERVER_HOST="supertambofbo.azuanetsem.com"
SERVER_USER="tu_usuario"
SERVER_PATH="/var/www/html/tambo-api"
LOCAL_API_PATH="./api"

# Verificar que existe la carpeta api
if [ ! -d "$LOCAL_API_PATH" ]; then
    echo "❌ Error: No se encuentra la carpeta api"
    exit 1
fi

echo "📁 Preparando archivos para despliegue..."

# Crear archivo de configuración temporal
cat > api/config/production.php << 'EOF'
<?php
// Configuración de producción
define('DB_HOST', 'supertambofbo.azuanetsem.com');
define('DB_PORT', 3306);
define('DB_NAME', 'supertambo');
define('DB_USER', 'stambo');
define('DB_PASS', 'Z2SjhQj9ej4_*jmg');

// Configuración de seguridad
define('JWT_SECRET', 'tu_clave_secreta_jwt_aqui');
define('API_VERSION', '1.0.0');
define('DEBUG_MODE', false);

// CORS
define('CORS_ORIGIN', '*'); // En producción, especificar dominios exactos
?>
EOF

echo "📦 Creando archivo comprimido..."
tar -czf tambo-api.tar.gz -C . api/

echo "📤 Subiendo archivos al servidor..."
# Descomenta y configura según tu método de despliegue preferido

# Opción 1: SCP (requiere acceso SSH)
# scp tambo-api.tar.gz $SERVER_USER@$SERVER_HOST:/tmp/
# ssh $SERVER_USER@$SERVER_HOST "cd /tmp && tar -xzf tambo-api.tar.gz && sudo mv api $SERVER_PATH && sudo chown -R www-data:www-data $SERVER_PATH"

# Opción 2: FTP (usando lftp)
# lftp -c "open ftp://$SERVER_USER@$SERVER_HOST; put tambo-api.tar.gz; quit"

# Opción 3: Manual
echo "📋 Instrucciones de despliegue manual:"
echo "1. Subir el archivo tambo-api.tar.gz a tu servidor"
echo "2. Extraer en el directorio web: tar -xzf tambo-api.tar.gz"
echo "3. Configurar permisos: chown -R www-data:www-data api/"
echo "4. Configurar Apache/Nginx para servir desde /api/"

echo ""
echo "🔧 Configuración del servidor web:"
echo ""
echo "Apache Virtual Host:"
echo "==================="
cat << 'EOF'
<VirtualHost *:80>
    ServerName tu-dominio.com
    DocumentRoot /var/www/html
    
    Alias /api /var/www/html/tambo-api
    
    <Directory /var/www/html/tambo-api>
        AllowOverride All
        Require all granted
        
        # Habilitar mod_rewrite
        RewriteEngine On
        
        # Manejar CORS
        Header always set Access-Control-Allow-Origin "*"
        Header always set Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS"
        Header always set Access-Control-Allow-Headers "Content-Type, Authorization"
    </Directory>
</VirtualHost>
EOF

echo ""
echo "Nginx Configuration:"
echo "==================="
cat << 'EOF'
server {
    listen 80;
    server_name tu-dominio.com;
    root /var/www/html;
    index index.php index.html;

    location /api {
        alias /var/www/html/tambo-api;
        try_files $uri $uri/ @api;
        
        location ~ \.php$ {
            include fastcgi_params;
            fastcgi_pass unix:/var/run/php/php7.4-fpm.sock;
            fastcgi_param SCRIPT_FILENAME $request_filename;
        }
    }
    
    location @api {
        rewrite ^/api/(.*)$ /api/index.php last;
    }
    
    # CORS headers
    add_header Access-Control-Allow-Origin "*" always;
    add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS" always;
    add_header Access-Control-Allow-Headers "Content-Type, Authorization" always;
}
EOF

echo ""
echo "🔐 Configuración de seguridad recomendada:"
echo "=========================================="
echo "1. Cambiar la clave JWT_SECRET en config/production.php"
echo "2. Configurar HTTPS en producción"
echo "3. Restringir CORS_ORIGIN a dominios específicos"
echo "4. Configurar rate limiting"
echo "5. Habilitar logs de errores PHP"

echo ""
echo "🧪 Pruebas de la API:"
echo "===================="
echo "# Probar conexión básica"
echo "curl -X GET http://tu-dominio.com/api/auth/me"
echo ""
echo "# Probar login"
echo "curl -X POST http://tu-dominio.com/api/auth \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -d '{\"email\":\"admin@tambo.com\",\"password\":\"admin123\"}'"

echo ""
echo "✅ Preparación completada!"
echo "📁 Archivo generado: tambo-api.tar.gz"

# Limpiar archivos temporales
rm -f api/config/production.php

echo "🎯 Siguiente paso: Subir y configurar en el servidor"