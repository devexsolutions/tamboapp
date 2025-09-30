#!/bin/bash

echo "🔍 Probando devolución con logging completo"
echo "==========================================="

# Configuración
API_URL="http://localhost/tamboapp/api"
PEDIDO_ID="123"
IMPORTE="25.50"

# Limpiar logs anteriores
echo "🧹 Limpiando logs anteriores..."
sudo truncate -s 0 /var/log/apache2/error.log 2>/dev/null || echo "No se pudo limpiar log de Apache"
sudo truncate -s 0 /usr/local/var/log/php-fpm.log 2>/dev/null || echo "No se pudo limpiar log de PHP-FPM"

echo "📡 Enviando petición de devolución..."
echo "URL: $API_URL/devoluciones/$PEDIDO_ID"
echo "Datos: {\"importe_devolucion\": $IMPORTE, \"motivo\": \"Producto no disponible\"}"
echo ""

# Hacer la petición y capturar la respuesta completa
echo "=== RESPUESTA COMPLETA ==="
curl -v -X POST \
  "$API_URL/devoluciones/$PEDIDO_ID" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer valid_token_123" \
  -d '{
    "importe_devolucion": '$IMPORTE',
    "motivo": "Producto no disponible"
  }' 2>&1

echo ""
echo ""
echo "=== LOGS DEL SERVIDOR ==="
echo "📋 Buscando logs de DEVOLUCION_DEBUG..."

# Buscar logs en diferentes ubicaciones
LOG_LOCATIONS=(
  "/var/log/apache2/error.log"
  "/usr/local/var/log/php-fpm.log"
  "/var/log/php_errors.log"
  "/tmp/php_errors.log"
  "/Applications/XAMPP/logs/php_error_log"
  "/Applications/MAMP/logs/php_error.log"
)

for log_file in "${LOG_LOCATIONS[@]}"; do
  if [ -f "$log_file" ]; then
    echo "📄 Revisando $log_file..."
    grep "DEVOLUCION_DEBUG" "$log_file" | tail -50
    echo ""
  fi
done

# También revisar el log de errores de PHP en el directorio del proyecto
if [ -f "api/error.log" ]; then
  echo "📄 Revisando api/error.log..."
  grep "DEVOLUCION_DEBUG" "api/error.log" | tail -50
fi

echo "✅ Prueba completada. Revisa los logs arriba para ver la tr