#!/bin/bash

# =============================================================================
# TESTS RÁPIDOS PARA DEVOLUCIONES - API INTEGRADA
# =============================================================================

# Cargar configuración
source ./config_test_devoluciones.sh

echo "🚀 TESTS RÁPIDOS DE DEVOLUCIONES"
echo "================================"
echo ""

# Validar configuración
if ! validate_config; then
    log_error "Error en la configuración. Abortando tests."
    exit 1
fi

show_config
echo ""

# =============================================================================
# TEST 1: Verificar que el endpoint de devoluciones responde
# =============================================================================
log_info "TEST 1: Verificando endpoint de devoluciones..."

response=$(curl -s -w "%{http_code}" -X GET "${DEVOLUCIONES_ENDPOINT}/999" \
    -H "Authorization: Bearer ${AUTH_TOKEN}")

http_code="${response: -3}"
if [[ "$http_code" == "404" || "$http_code" == "200" ]]; then
    log_success "Endpoint de devoluciones responde correctamente (${http_code})"
else
    log_error "Endpoint de devoluciones no responde correctamente (${http_code})"
fi

echo ""

# =============================================================================
# TEST 2: Procesar devolución básica
# =============================================================================
log_info "TEST 2: Procesando devolución de prueba..."

response=$(curl -s -w "%{http_code}" -X POST "${DEVOLUCIONES_ENDPOINT}" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer ${AUTH_TOKEN}" \
    -d '{
        "pedido_id": '${TEST_PEDIDO_ID}',
        "productos_no_disponibles": [
            {
                "id": 1,
                "nombre": "Producto Test",
                "precio": 10.00,
                "cantidad": 1
            }
        ],
        "motivo": "Test automatizado"
    }')

http_code="${response: -3}"
response_body="${response%???}"

if [[ "$http_code" == "200" || "$http_code" == "201" ]]; then
    log_success "Devolución procesada correctamente (${http_code})"
    if [[ "$VERBOSE_OUTPUT" == "true" ]]; then
        echo "Respuesta: $response_body"
    fi
else
    log_error "Error al procesar devolución (${http_code})"
    echo "Respuesta: $response_body"
fi

echo ""

# =============================================================================
# TEST 3: Consultar devolución
# =============================================================================
log_info "TEST 3: Consultando devolución..."

response=$(curl -s -w "%{http_code}" -X GET "${DEVOLUCIONES_ENDPOINT}/${TEST_PEDIDO_ID}" \
    -H "Authorization: Bearer ${AUTH_TOKEN}")

http_code="${response: -3}"
response_body="${response%???}"

if [[ "$http_code" == "200" ]]; then
    log_success "Consulta de devolución exitosa (${http_code})"
    if [[ "$VERBOSE_OUTPUT" == "true" ]]; then
        echo "Respuesta: $response_body"
    fi
else
    log_warning "No se encontró devolución o error en consulta (${http_code})"
fi

echo ""

# =============================================================================
# TEST 4: Historial de devoluciones
# =============================================================================
log_info "TEST 4: Consultando historial de devoluciones..."

response=$(curl -s -w "%{http_code}" -X GET "${DEVOLUCIONES_ENDPOINT}/historial/${TEST_CLIENTE_ID}" \
    -H "Authorization: Bearer ${AUTH_TOKEN}")

http_code="${response: -3}"
response_body="${response%???}"

if [[ "$http_code" == "200" ]]; then
    log_success "Consulta de historial exitosa (${http_code})"
    if [[ "$VERBOSE_OUTPUT" == "true" ]]; then
        echo "Respuesta: $response_body"
    fi
else
    log_warning "Error en consulta de historial (${http_code})"
fi

echo ""

# =============================================================================
# TEST 5: Verificar integración con API principal
# =============================================================================
log_info "TEST 5: Verificando integración con API principal..."

response=$(curl -s -w "%{http_code}" -X GET "${API_BASE_URL}/pedidos" \
    -H "Authorization: Bearer ${AUTH_TOKEN}")

http_code="${response: -3}"

if [[ "$http_code" == "200" ]]; then
    log_success "API principal funciona correctamente (${http_code})"
else
    log_error "Problema con API principal (${http_code})"
fi

echo ""

# =============================================================================
# RESUMEN
# =============================================================================
echo "📊 RESUMEN DE TESTS RÁPIDOS"
echo "==========================="
echo ""
log_info "Tests completados. Revisa los resultados arriba."
echo ""
echo "💡 PRÓXIMOS PASOS:"
echo "- Si todos los tests pasan: ✅ La integración funciona correctamente"
echo "- Si hay errores: ❌ Revisar configuración y logs del servidor"
echo "- Para tests completos: ejecutar ./test_devoluciones_curl.sh"
echo ""
echo "🔧 CONFIGURACIÓN:"
echo "- Base URL: $API_BASE_URL"
echo "- Endpoint: $DEVOLUCIONES_ENDPOINT"
echo "- Token configurado: $([ -n "$AUTH_TOKEN" ] && echo "✅ Sí" || echo "❌ No")"
echo ""