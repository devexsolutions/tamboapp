#!/bin/bash

echo "🌐 Construyendo Tambo Admin para Web"
echo "===================================="

# Verificar que estamos en el directorio correcto
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: Ejecuta este script desde la raíz del proyecto Flutter"
    exit 1
fi

# Limpiar proyecto
echo "🧹 Limpiando proyecto..."
flutter clean

# Obtener dependencias
echo "📦 Obteniendo dependencias..."
flutter pub get

# Generar código
echo "⚙️ Generando código..."
dart run build_runner build --delete-conflicting-outputs

# Construir para web con optimizaciones
echo "🏗️ Construyendo aplicación web..."
flutter build web --release \
    --web-renderer canvaskit \
    --base-href "/" \
    --dart-define=FLUTTER_WEB_USE_SKIA=true \
    --dart-define=FLUTTER_WEB_AUTO_DETECT=true

# Crear archivo de configuración para servidor web
echo "📝 Creando configuración del servidor..."

# Crear .htaccess para Apache
cat > build/web/.htaccess << 'EOF'
# Configuración para Flutter Web
RewriteEngine On

# Manejar rutas de Flutter
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule ^(.*)$ /index.html [QSA,L]

# Configurar headers de cache
<IfModule mod_expires.c>
    ExpiresActive on
    ExpiresByType text/css "access plus 1 year"
    ExpiresByType application/javascript "access plus 1 year"
    ExpiresByType image/png "access plus 1 year"
    ExpiresByType image/jpg "access plus 1 year"
    ExpiresByType image/jpeg "access plus 1 year"
    ExpiresByType image/gif "access plus 1 year"
    ExpiresByType image/svg+xml "access plus 1 year"
    ExpiresByType application/woff "access plus 1 year"
    ExpiresByType application/woff2 "access plus 1 year"
</IfModule>

# Comprimir archivos
<IfModule mod_deflate.c>
    AddOutputFilterByType DEFLATE text/plain
    AddOutputFilterByType DEFLATE text/html
    AddOutputFilterByType DEFLATE text/xml
    AddOutputFilterByType DEFLATE text/css
    AddOutputFilterByType DEFLATE application/xml
    AddOutputFilterByType DEFLATE application/xhtml+xml
    AddOutputFilterByType DEFLATE application/rss+xml
    AddOutputFilterByType DEFLATE application/javascript
    AddOutputFilterByType DEFLATE application/x-javascript
</IfModule>

# Headers de seguridad
Header always set X-Frame-Options DENY
Header always set X-Content-Type-Options nosniff
Header always set Referrer-Policy "strict-origin-when-cross-origin"
EOF

# Crear configuración para Nginx
cat > build/web/nginx.conf << 'EOF'
server {
    listen 80;
    server_name tu-dominio.com;
    root /var/www/tambo-admin;
    index index.html;

    # Configuración para Flutter Web
    location / {
        try_files $uri $uri/ /index.html;
        
        # Headers de seguridad
        add_header X-Frame-Options DENY;
        add_header X-Content-Type-Options nosniff;
        add_header Referrer-Policy "strict-origin-when-cross-origin";
    }

    # Cache para assets estáticos
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # Comprimir archivos
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/xml+rss application/json;
}
EOF

# Crear script de despliegue
cat > deploy.sh << 'EOF'
#!/bin/bash

echo "🚀 Desplegando Tambo Admin en VPS"
echo "================================="

# Configuración (modifica estos valores)
VPS_USER="tu-usuario"
VPS_HOST="tu-servidor.com"
VPS_PATH="/var/www/tambo-admin"

# Comprimir archivos
echo "📦 Comprimiendo archivos..."
cd build/web
tar -czf ../../tambo-admin-web.tar.gz .
cd ../..

# Subir al servidor
echo "⬆️ Subiendo archivos al servidor..."
scp tambo-admin-web.tar.gz $VPS_USER@$VPS_HOST:/tmp/

# Desplegar en el servidor
echo "🔧 Desplegando en el servidor..."
ssh $VPS_USER@$VPS_HOST << 'ENDSSH'
    # Crear directorio si no existe
    sudo mkdir -p /var/www/tambo-admin
    
    # Hacer backup de la versión anterior
    if [ -d "/var/www/tambo-admin/index.html" ]; then
        sudo mv /var/www/tambo-admin /var/www/tambo-admin-backup-$(date +%Y%m%d-%H%M%S)
        sudo mkdir -p /var/www/tambo-admin
    fi
    
    # Extraer nuevos archivos
    cd /var/www/tambo-admin
    sudo tar -xzf /tmp/tambo-admin-web.tar.gz
    
    # Configurar permisos
    sudo chown -R www-data:www-data /var/www/tambo-admin
    sudo chmod -R 755 /var/www/tambo-admin
    
    # Limpiar archivo temporal
    rm /tmp/tambo-admin-web.tar.gz
    
    # Reiniciar servidor web (descomenta según tu servidor)
    # sudo systemctl reload nginx
    # sudo systemctl reload apache2
    
    echo "✅ Despliegue completado!"
ENDSSH

# Limpiar archivo local
rm tambo-admin-web.tar.gz

echo "🎉 ¡Aplicación desplegada exitosamente!"
echo "🌐 Visita: http://tu-servidor.com"
EOF

chmod +x deploy.sh

echo ""
echo "✅ ¡Construcción completada!"
echo "📁 Archivos generados en: build/web/"
echo "🚀 Para desplegar, edita deploy.sh con tus datos del VPS y ejecuta: ./deploy.sh"
echo ""
echo "📋 Próximos pasos:"
echo "1. Edita deploy.sh con los datos de tu VPS"
echo "2. Configura tu servidor web (Apache/Nginx)"
echo "3. Ejecuta ./deploy.sh para desplegar"