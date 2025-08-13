#!/bin/bash

# Configuración del VPS - MODIFICA ESTOS VALORES
VPS_USER="root"                    # Usuario del VPS
VPS_HOST="158.179.220.115"
VPS_PATH="/www/wwwroot/joseantoniocampos.pro"    # Ruta donde se instalará la app
DOMAIN="joseantoniocampos.pro"            # Tu dominio
SERVER_TYPE="apache"                # nginx o apache

echo "🚀 Desplegando Tambo Admin en VPS"
echo "=================================="
echo "Servidor: $VPS_HOST"
echo "Dominio: $DOMAIN"
echo "Servidor Web: $SERVER_TYPE"
echo ""

# Verificar conexión SSH
echo "🔐 Verificando conexión SSH..."
if ! ssh -o ConnectTimeout=10 $VPS_USER@$VPS_HOST "echo 'Conexión exitosa'"; then
    echo "❌ Error: No se puede conectar al VPS. Verifica:"
    echo "   - La IP/dominio del servidor"
    echo "   - El usuario SSH"
    echo "   - Las claves SSH"
    exit 1
fi

# Construir aplicación
echo "🏗️ Construyendo aplicación..."
if ! ./build_web.sh; then
    echo "❌ Error en la construcción de la aplicación"
    exit 1
fi

# Comprimir archivos
echo "📦 Comprimiendo archivos..."
cd build/web
tar -czf ../../tambo-admin-$(date +%Y%m%d-%H%M%S).tar.gz .
ARCHIVE_NAME="tambo-admin-$(date +%Y%m%d-%H%M%S).tar.gz"
cd ../..

# Subir archivos al servidor
echo "⬆️ Subiendo archivos al servidor..."
scp $ARCHIVE_NAME $VPS_USER@$VPS_HOST:/tmp/

# Configurar servidor
echo "🔧 Configurando servidor..."
ssh $VPS_USER@$VPS_HOST << ENDSSH
    set -e
    
    echo "📁 Preparando directorios..."
    
    # Hacer backup de la versión anterior
    if [ -d "$VPS_PATH" ]; then
        sudo mv $VPS_PATH ${VPS_PATH}-backup-\$(date +%Y%m%d-%H%M%S)
    fi
    
    # Crear directorio
    sudo mkdir -p $VPS_PATH
    
    # Extraer archivos
    echo "📂 Extrayendo archivos..."
    cd $VPS_PATH
    sudo tar -xzf /tmp/$ARCHIVE_NAME
    
    # Configurar permisos
    echo "🔒 Configurando permisos..."
    sudo chown -R www-data:www-data $VPS_PATH
    sudo chmod -R 755 $VPS_PATH
    
    # Instalar y configurar servidor web
    if [ "$SERVER_TYPE" = "nginx" ]; then
        echo "🌐 Configurando Nginx..."
        
        # Instalar Nginx si no está instalado
        if ! command -v nginx &> /dev/null; then
            sudo apt update
            sudo apt install -y nginx
        fi
        
        # Crear configuración del sitio
        sudo tee /etc/nginx/sites-available/tambo-admin > /dev/null << 'EOF'
server {
    listen 80;
    server_name $DOMAIN www.$DOMAIN;
    root $VPS_PATH;
    index index.html;
    
    location / {
        try_files \$uri \$uri/ /index.html;
        add_header X-Frame-Options DENY always;
        add_header X-Content-Type-Options nosniff always;
    }
    
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
    
    gzip on;
    gzip_types text/plain text/css application/javascript application/json;
}
EOF
        
        # Habilitar sitio
        sudo ln -sf /etc/nginx/sites-available/tambo-admin /etc/nginx/sites-enabled/
        sudo nginx -t && sudo systemctl reload nginx
        
    elif [ "$SERVER_TYPE" = "apache" ]; then
        echo "🌐 Configurando Apache..."
        
        # Instalar Apache si no está instalado
        if ! command -v apache2 &> /dev/null; then
            sudo apt update
            sudo apt install -y apache2
        fi
        
        # Habilitar módulos necesarios
        sudo a2enmod rewrite
        sudo a2enmod headers
        sudo a2enmod expires
        sudo a2enmod deflate
        
        # Crear configuración del sitio
        sudo tee /etc/apache2/sites-available/tambo-admin.conf > /dev/null << 'EOF'
<VirtualHost *:80>
    ServerName $DOMAIN
    ServerAlias www.$DOMAIN
    DocumentRoot $VPS_PATH
    
    <Directory $VPS_PATH>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
        
        RewriteEngine On
        RewriteCond %{REQUEST_FILENAME} !-f
        RewriteCond %{REQUEST_FILENAME} !-d
        RewriteRule ^(.*)$ /index.html [QSA,L]
    </Directory>
    
    Header always set X-Frame-Options DENY
    Header always set X-Content-Type-Options nosniff
    
    <LocationMatch "\.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$">
        ExpiresActive On
        ExpiresDefault "access plus 1 year"
    </LocationMatch>
</VirtualHost>
EOF
        
        # Habilitar sitio
        sudo a2ensite tambo-admin.conf
        sudo systemctl reload apache2
    fi
    
    # Configurar firewall básico
    echo "🔥 Configurando firewall..."
    if command -v ufw &> /dev/null; then
        sudo ufw allow 22/tcp
        sudo ufw allow 80/tcp
        sudo ufw allow 443/tcp
        sudo ufw --force enable
    fi
    
    # Limpiar archivos temporales
    rm /tmp/$ARCHIVE_NAME
    
    echo "✅ Configuración del servidor completada!"
ENDSSH

# Limpiar archivo local
rm $ARCHIVE_NAME

echo ""
echo "🎉 ¡Despliegue completado exitosamente!"
echo ""
echo "📋 Información del despliegue:"
echo "   🌐 URL: http://$DOMAIN"
echo "   📁 Ruta: $VPS_PATH"
echo "   🖥️ Servidor: $SERVER_TYPE"
echo ""
echo "🔧 Próximos pasos opcionales:"
echo "   1. Configurar SSL con Let's Encrypt:"
echo "      sudo apt install certbot python3-certbot-$SERVER_TYPE"
echo "      sudo certbot --$SERVER_TYPE -d $DOMAIN"
echo ""
echo "   2. Configurar dominio DNS apuntando a: $VPS_HOST"
echo ""
echo "   3. Monitorear logs:"
if [ "$SERVER_TYPE" = "nginx" ]; then
    echo "      sudo tail -f /var/log/nginx/access.log"
else
    echo "      sudo tail -f /var/log/apache2/access.log"
fi