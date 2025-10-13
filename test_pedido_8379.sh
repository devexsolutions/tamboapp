#!/bin/bash

# Script para probar el endpoint /pedidos/8379 de la API
# Basado en test_api.sh

API_BASE="https://joseantoniocampos.pro/api"
EMAIL="marketing@azuanet.es"
PASSWORD="admin123"

echo "🔍 Probando endpoint /pedidos/8379..."
echo "API Base: $API_BASE"
echo

# Paso 1: Login para obtener el token
echo "📝 Realizando login..."
LOGIN_RESPONSE=$(curl -s -X POST "$API_BASE/login" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}")

echo "Respuesta del login:"
echo "$LOGIN_RESPONSE" | jq '.' 2>/dev/null || echo "$LOGIN_RESPONSE"
echo

# Extraer el token
TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.token' 2>/dev/null)

if [ "$TOKEN" = "null" ] || [ -z "$TOKEN" ]; then
    echo "❌ Error: No se pudo obtener el token de autenticación"
    echo "Respuesta completa del login: $LOGIN_RESPONSE"
    exit 1
fi

echo "✅ Token obtenido: ${TOKEN:0:20}..."
echo

# Paso 2: Probar el endpoint /pedidos/8379
echo "🔍 Probando endpoint /pedidos/8379..."
PEDIDO_RESPONSE=$(curl -s -X GET "$API_BASE/pedidos/8379" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json")

echo "Respuesta del endpoint /pedidos/8379:"
echo "$PEDIDO_RESPONSE" | jq '.' 2>/dev/null || echo "$PEDIDO_RESPONSE"
echo

# Guardar la respuesta en un archivo temporal
echo "$PEDIDO_RESPONSE" > /tmp/pedido_8379_response.json
echo "💾 Respuesta guardada en /tmp/pedido_8379_response.json"

# Verificar si la respuesta contiene clienteObj
if echo "$PEDIDO_RESPONSE" | jq -e '.clienteObj' >/dev/null 2>&1; then
    echo "✅ clienteObj encontrado en la respuesta"
    echo "📧 Email del cliente: $(echo "$PEDIDO_RESPONSE" | jq -r '.clienteObj.email // "N/A"')"
    echo "📞 Teléfono del cliente: $(echo "$PEDIDO_RESPONSE" | jq -r '.clienteObj.telefono // "N/A"')"
    echo "🏠 Dirección de entrega: $(echo "$PEDIDO_RESPONSE" | jq -r '.clienteObj.direccionEntrega.direccion // "N/A"' | head -c 50)..."
else
    echo "❌ clienteObj no encontrado en la respuesta"
fi

echo
echo "🏁 Prueba completada"