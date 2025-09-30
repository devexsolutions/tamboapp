#!/bin/bash

# =============================================================================
# CONFIGURACIÓN PARA TESTS DE DEVOLUCIONES - API INTEGRADA
# =============================================================================

# URLs de la API
export API_BASE_URL="https://joseantoniocampos.pro/api"
export DEVOLUCIONES_ENDPOINT="${API_BASE_URL}/devoluciones"

# URLs de desarrollo local (comentar/descomentar según necesidad)
# export API_BASE_URL="http://localhost/tamboapp/api"
# export DEVOLUCIONES_ENDPOINT="${API_BASE_URL}/devoluciones"

# Autenticación
export AUTH_TOKEN="eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9..."  # Reemplazar con token real
export TEST_EMAIL="admin@tamboapp.com"
export TEST_PASSWORD="admin123"

# IDs de prueba
export TEST_PEDIDO_ID="123"
export TEST_CLIENTE_ID="456"
export TEST_DEVOLUCION_ID="1"

# Configuración TPV Redsys (para tests)
export REDSYS_MERCHANT_CODE="123456789"
export REDSYS_TERMINAL="001"
export REDSYS_SECRET_KEY="sq7HjrUOBfKmC576ILgskD5srU870gJ7"  # Clave de pruebas

# Configuración de tests
export MAX_CONCURRENT_REQUESTS="5"
export REQUEST_TIMEOUT="30"
export VERBOSE_OUTPUT="true"

# Colores para output
export COLOR_SUCCESS="\033[0;32m"
export COLOR_ERROR="\033[0;31m"
export COLOR_WARNING="\033[0;33m"
export COLOR_INFO="\033[0;34m"
export COLOR_RESET="\033[0m"

# Funciones auxiliares
function log_success() {
    echo -e "${COLOR_SUCCESS}✅ $1${COLOR_RESET}"
}

function log_error() {
    echo -e "${COLOR_ERROR}❌ $1${COLOR_RESET}"
}

function log_warning() {
    echo -e "${COLOR_WARNING}⚠️  $1${COLOR_RESET}"
}

function log_info() {
    echo -e "${COLOR_INFO}ℹ️  $1${COLOR_RESET}"
}

# Función para generar token de autenticación
function get_auth_token() {
    local response=$(curl -s -X POST "${API_BASE_URL}/auth/login" \
        -H "Content-Type: application/json" \
        -d "{\"email\":\"${TEST_EMAIL}\",\"password\":\"${TEST_PASSWORD}\"}")
    
    echo $response | grep -o '"token":"[^"]*' | cut -d'"' -f4
}

# Función para validar configuración
function validate_config() {
    log_info "Validando configuración..."
    
    
    
    # Verificar conectividad
    if curl -s --head "$API_BASE_URL" | head -n 1 | grep -q "200 OK"; then
        log_success "Conectividad con API verificada"
    else
        log_error "No se puede conectar con la API en $API_BASE_URL"
        return 1
    fi
    
    log_success "Configuración validada correctamente"
    return 0
}

# Función para mostrar configuración actual
function show_config() {
    echo "📋 CONFIGURACIÓN ACTUAL:"
    echo "========================"
    echo "API Base URL: $API_BASE_URL"
    echo "Endpoint Devoluciones: $DEVOLUCIONES_ENDPOINT"
    echo "Test Pedido ID: $TEST_PEDIDO_ID"
    echo "Test Cliente ID: $TEST_CLIENTE_ID"
    echo "Auth Token: ${AUTH_TOKEN:0:20}..."
    echo "========================"
}

# Exportar funciones para uso en otros scripts
export -f log_success log_error log_warning log_info get_auth_token validate_config show_config