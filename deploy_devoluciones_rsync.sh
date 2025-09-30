#!/bin/bash

echo "🚀 Deploy de devoluciones con rsync"
echo "=================================="

# Configuración
SERVER_HOST="joseantoniocampos.pro"
SERVER_USER="tu_usuario"  # Reemplazar
SERVER_PATH="/var/www/html/api"

# Archivos específicos a sincronizar
FILES_TO_SYNC=(
    "index.php"
    "controllers/DevolucionPedidoController.php"
)

echo "📋 Sincronizando archivos:"
for file in "${FILES_TO_SYNC[@]}"; do
    echo "  - api/$file"
done
echo ""

# Verificar archivos localmente
for file in "${FILES_TO_SYNC[@]}"; do
    if [[ ! -f "api/$file" ]]; then
        echo "❌ Error: api/$file no encontrado"
        exit 1
    fi
done

# Sincronizar archivos
echo "📤 Sincronizando con servidor..."
for file in "${FILES_TO_SYNC[@]}"; do
    echo "Subiendo $file..."
    rsync -avz --progress "api/$file" "${SERVER_USER}@${SERVER_HOST}:${SERVER_PATH}/$file"
done

echo ""
echo "🎉 Sincronización completada!"
echo ""
echo "🧪 Probar:"
echo "curl https://joseantoniocampos.pro/api/devoluciones/123"