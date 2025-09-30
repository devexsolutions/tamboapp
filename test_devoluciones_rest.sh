#!/bin/bash

# =============================================================================
# TESTS CURL PARA SERVICIO WEB DE DEVOLUCIONES - API REST REDSYS
# =============================================================================

# Cargar configuración
source ./config_test_devoluciones.sh

echo "🧪 INICIANDO TESTS CURL PARA SERVICIO DE DEVOLUCIONES (API REST REDSYS)"
echo "======================================================================"
echo ""

# =============================================================================
# 1. TEST: PROCESAR DEVOLUCIÓN (POST /api/devoluciones/procesar)
# =============================================================================
echo "📋 TEST 1: Procesar Devolución con API REST"
echo "------------------------------------------"

curl -X POST "${DEVOLUCIONES_ENDPOINT}/procesar" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -d '{
    "pedido_id": '"${TEST_PEDIDO_ID}"',
    "importe_devolucion": "24,25",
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


# Generar firma (simplificada para pruebas)
RESULT_SIGNATURE="simulated_signature_for_testing"

curl -X GET "${DEVOLUCIONES_ENDPOINT}/resultado?Ds_SignatureVersion=HMAC_SHA256_V1&Ds_MerchantParameters=${RESULT_MERCHANT_PARAMS}&Ds_Signature=${RESULT_SIGNATURE}" \
  -H "Authorization: Bearer ${AUTH_TOKEN}" \
  -w "\n\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -s -L

echo ""
echo "=================================================="
echo ""

echo "✅ TESTS COMPLETADOS"
echo "Revisa los resultados para verificar el correcto funcionamiento."