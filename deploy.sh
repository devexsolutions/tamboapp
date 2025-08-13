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
