#!/bin/bash

# =============================================================================
# TESTS CURL PARA SERVICIO WEB DE DEVOLUCIONES - API INTEGRADA
# =============================================================================

# Configuración
BASE_URL="https://joseantoniocampos.pro/api/devoluciones"
AUTH_TOKEN="tu_token_jwt_aqui"  # Reemplazar con token válido
PEDIDO_ID="123"  # ID de pedido de prueba
CLIENTE_ID="456"  # ID de cliente de prueba

echo "🧪 INICIANDO TESTS CURL PARA SERVICIO DE DEVOLUCIONES (API INTEGRADA)"
echo "====================================================================="
echo ""

# =============================================================================
# 1. TEST: PROCESAR DEVOLUCIÓN (POST /api/devoluciones)
# =============================================================================
echo "📋 TEST 1: Procesar Devolución"
echo "------------------------------"

curl -X POST "${BASE_URL}" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -d '{
    "pedido_id": 123,
    "productos_no_disponibles": [
      {
        "id": 1,
        "nombre": "Producto Test 1",
        "precio": 15.50,
        "cantidad": 2
      },
      {
        "id": 2,
        "nombre": "Producto Test 2", 
        "precio": 8.75,
        "cantidad": 1
      }
    ],
    "motivo": "Productos no disponibles en almacén"
  }' \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -s

echo ""
echo "=================================================="
echo ""

# =============================================================================
# 2. TEST: CONSULTAR DEVOLUCIÓN (GET /api/devoluciones/{id_pedido})
# =============================================================================
echo "🔍 TEST 2: Consultar Devolución por Pedido"
echo "------------------------------------------"

curl -X GET "${BASE_URL}/${PEDIDO_ID}" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -s

echo ""
echo "=================================================="
echo ""

# =============================================================================
# 3. TEST: HISTORIAL DE DEVOLUCIONES (GET /api/devoluciones/historial/{id_cliente})
# =============================================================================
echo "📊 TEST 3: Historial de Devoluciones por Cliente"
echo "------------------------------------------------"

curl -X GET "${BASE_URL}/historial/${CLIENTE_ID}" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -s

echo ""
echo "=================================================="
echo ""

# =============================================================================
# 4. TEST: NOTIFICACIÓN TPV (POST /api/devoluciones/notificacion)
# =============================================================================
echo "🔔 TEST 4: Notificación TPV (Webhook Redsys)"
echo "--------------------------------------------"

# Datos simulados de notificación Redsys
MERCHANT_PARAMS=$(echo '{
  "Ds_Order": "DEV123456",
  "Ds_Response": "0000",
  "Ds_AuthorisationCode": "123456",
  "Ds_ResponseDescription": "Operacion realizada con exito",
  "Ds_Amount": "2475",
  "Ds_Currency": "978"
}' | base64 -w 0)

curl -X POST "${BASE_URL}/notificacion" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "Ds_SignatureVersion=HMAC_SHA256_V1" \
  -d "Ds_MerchantParameters=${MERCHANT_PARAMS}" \
  -d "Ds_Signature=firma_simulada_redsys_webhook" \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -s

echo ""
echo "=================================================="
echo ""

# =============================================================================
# 5. TEST: RESULTADO TPV (GET /api/devoluciones/resultado)
# =============================================================================
echo "↩️  TEST 5: Resultado TPV (Página de Retorno)"
echo "--------------------------------------------"

# Datos simulados de retorno Redsys
RETURN_PARAMS=$(echo '{
  "Ds_Order": "DEV123456",
  "Ds_Response": "0000",
  "Ds_ResponseDescription": "Operacion realizada con exito",
  "Ds_Amount": "2475",
  "Ds_Currency": "978"
}' | base64 -w 0)

curl -X GET "${BASE_URL}/resultado?Ds_SignatureVersion=HMAC_SHA256_V1&Ds_MerchantParameters=${RETURN_PARAMS}&Ds_Signature=firma_simulada_retorno" \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -L \
  -s

echo ""
echo "=================================================="
echo ""

# =============================================================================
# 6. TESTS DE ERROR - Casos límite y validaciones
# =============================================================================
echo "❌ TESTS DE ERROR Y VALIDACIONES"
echo "--------------------------------"

echo "6.1 - Endpoint inexistente:"
curl -X GET "${BASE_URL}/inexistente" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -w "\nStatus: %{http_code}\n" \
  -s

echo ""

echo "6.2 - Sin autenticación:"
curl -X POST "${BASE_URL}" \
  -H "Content-Type: application/json" \
  -d '{"pedido_id": 123}' \
  -w "\nStatus: %{http_code}\n" \
  -s

echo ""

echo "6.3 - Datos inválidos (pedido_id faltante):"
curl -X POST "${BASE_URL}" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -d '{
    "productos_no_disponibles": [],
    "motivo": "Test sin pedido_id"
  }' \
  -w "\nStatus: %{http_code}\n" \
  -s

echo ""

echo "6.4 - Método no permitido:"
curl -X DELETE "${BASE_URL}" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -w "\nStatus: %{http_code}\n" \
  -s

echo ""

echo "6.5 - Consulta de pedido inexistente:"
curl -X GET "${BASE_URL}/99999" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -w "\nStatus: %{http_code}\n" \
  -s

echo ""
echo "=================================================="
echo ""

# =============================================================================
# 7. TESTS DE RENDIMIENTO
# =============================================================================
echo "⚡ TESTS DE RENDIMIENTO"
echo "----------------------"

echo "7.1 - Test de carga (5 peticiones concurrentes):"
for i in {1..5}; do
  curl -X GET "${BASE_URL}/${PEDIDO_ID}" \
    -H "Authorization: Bearer ${AUTH_TOKEN}" \
    -w "Petición $i - Status: %{http_code} - Tiempo: %{time_total}s\n" \
    -s &
done
wait

echo ""
echo "=================================================="
echo ""

# =============================================================================
# 8. TESTS DE INTEGRACIÓN CON OTROS ENDPOINTS
# =============================================================================
echo "🔗 TESTS DE INTEGRACIÓN"
echo "-----------------------"

echo "8.1 - Verificar que la API principal sigue funcionando:"
curl -X GET "https://joseantoniocampos.pro/api/pedidos" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -w "\nAPI Principal - Status: %{http_code}\n" \
  -s

echo ""

echo "8.2 - Verificar endpoint de autenticación:"
curl -X POST "https://joseantoniocampos.pro/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "test123"
  }' \
  -w "\nAuth - Status: %{http_code}\n" \
  -s

echo ""
echo "=================================================="
echo ""

echo "✅ TESTS COMPLETADOS"
echo "==================="
echo ""
echo "📝 RESUMEN:"
echo "- Tests funcionales: Procesar, consultar, historial"
echo "- Tests TPV: Notificaciones y resultados Redsys"
echo "- Tests de error: Validaciones y casos límite"
echo "- Tests de rendimiento: Carga concurrente"
echo "- Tests de integración: Compatibilidad con API existente"
echo ""
echo "🔧 CONFIGURACIÓN NECESARIA:"
echo "- Actualizar AUTH_TOKEN con un token JWT válido"
echo "- Verificar que la base de datos tenga la tabla azu_devoluciones"
echo "- Configurar las credenciales de Redsys en el controlador"
echo ""