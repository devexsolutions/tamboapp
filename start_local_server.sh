#!/bin/bash

# =============================================================================
# INICIAR SERVIDOR LOCAL PARA DESARROLLO
# =============================================================================

echo "🚀 Iniciando servidor local para TamboApp API"
echo "============================================="
echo ""

# Verificar que estamos en el directorio correcto
if [[ ! -d "api" ]]; then
    echo "❌ Error: No se encuentra el directorio 'api'"
    echo "   Ejecuta este script desde el directorio raíz del proyecto"
    exit 1
fi

# Cambiar al directorio de la API
cd api

# Verificar que existe index.php
if [[ ! -f "index.php" ]]; then
    echo "❌ Error: No se encuentra index.php en el directorio api"
    exit 1
fi

echo "📁 Directorio: $(pwd)"
echo "🌐 URL: http://localhost:8000"
echo "🔗 Endpoint devoluciones: http://localhost:8000/devoluciones"
echo ""
echo "💡 Para probar:"
echo "   curl http://localhost:8000/devoluciones/123"
echo ""
echo "⏹️  Para detener: Ctrl+C"
echo ""
echo "🚀 Iniciando servidor..."

# Iniciar servidor PHP integrado
php -S localhost:8000