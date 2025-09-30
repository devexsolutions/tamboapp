#!/bin/bash

echo "🚀 Desplegando cambios de devoluciones"
echo "====================================="

# Configuración del servidor
SERVER_HOST="joseantoniocampos.pro"
SERVER_USER="joseantoniocampos"  # Usuario típico para hosting compartido
SERVER_PATH="/home/joseantoniocampos/public_html/api"  # Ruta típica para hosting compartido

echo "📋 Archivos a desplegar:"
echo "- api/index.php (con endpoint devoluciones)"
echo "- api/controllers/DevolucionPedidoController.php"
echo ""

# Verificar que los archivos existen localmente
if [[ ! -f "api/index.php" ]]; then
    echo "❌ Error: api/index.php no encontrado"
    exit 1
fi

if [[ ! -f "api/controllers/DevolucionPedidoController.php" ]]; then
    echo "❌ Error: DevolucionPedidoController.php no encontrado"
    exit 1
fi

# Verificar que los cambios están en los archivos
if ! grep -q "case 'devoluciones'" api/index.php; then
    echo "❌ Error: endpoint 'devoluciones' no encontrado en index.php"
    exit 1
fi

if ! grep -q "DevolucionPedidoController" api/index.php; then
    echo "❌ Error: DevolucionPedidoController no está incluido en index.php"
    exit 1
fi

echo "✅ Verificación local completada"
echo ""

# Crear backup en el servidor (opcional)
echo "📦 Creando backup en servidor..."
ssh ${SERVER_USER}@${SERVER_HOST} "
    cd ${SERVER_PATH} && 
    cp index.php index.php.backup.$(date +%Y%m%d_%H%M%S) 2>/dev/null || true
"

# Subir index.php actualizado
echo "📤 Subiendo index.php..."
scp api/index.php ${SERVER_USER}@${SERVER_HOST}:${SERVER_PATH}/

# Crear directorio controllers si no existe
echo "📁 Verificando directorio controllers..."
ssh ${SERVER_USER}@${SERVER_HOST} "mkdir -p ${SERVER_PATH}/controllers"

# Subir controlador de devoluciones
echo "📤 Subiendo DevolucionPedidoController.php..."
scp api/controllers/DevolucionPedidoController.php ${SERVER_USER}@${SERVER_HOST}:${SERVER_PATH}/controllers/

# Verificar que los archivos se subieron correctamente
echo "🔍 Verificando deploy..."
ssh ${SERVER_USER}@${SERVER_HOST} "
    cd ${SERVER_PATH} && 
    if grep -q 'case.*devoluciones' index.php; then
        echo '✅ Endpoint devoluciones encontrado en servidor'
    else
        echo '❌ Endpoint devoluciones NO encontrado en servidor'
        exit 1
    fi
    
    if [[ -f 'controllers/DevolucionPedidoController.php' ]]; then
        echo '✅ DevolucionPedidoController.php existe en servidor'
    else
        echo '❌ DevolucionPedidoController.php NO existe en servidor'
        exit 1
    fi
    
    # Verificar sintaxis PHP
    if php -l index.php > /dev/null 2>&1; then
        echo '✅ Sintaxis de index.php válida'
    else
        echo '❌ Error de sintaxis en index.php'
        php -l index.php
        exit 1
    fi
    
    if php -l controllers/DevolucionPedidoController.php > /dev/null 2>&1; then
        echo '✅ Sintaxis de DevolucionPedidoController.php válida'
    else
        echo '❌ Error de sintaxis en DevolucionPedidoController.php'
        php -l controllers/DevolucionPedidoController.php
        exit 1
    fi
"

if [[ $? -eq 0 ]]; then
    echo ""
    echo "🎉 Deploy completado exitosamente!"
    echo ""
    echo "🧪 Probar endpoint:"
    echo "curl https://joseantoniocampos.pro/api/devoluciones/123"
    echo ""
else
    echo ""
    echo "❌ Error en el deploy. Revisa los logs arriba."
    exit 1
fi