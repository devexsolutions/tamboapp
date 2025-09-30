#!/bin/bash

# =============================================================================
# TESTS OFFLINE PARA DEVOLUCIONES - VALIDACIÓN DE ARCHIVOS
# =============================================================================

echo "🧪 TESTS OFFLINE DE DEVOLUCIONES"
echo "================================"
echo ""

# Colores para output
COLOR_SUCCESS="\033[0;32m"
COLOR_ERROR="\033[0;31m"
COLOR_WARNING="\033[0;33m"
COLOR_INFO="\033[0;34m"
COLOR_RESET="\033[0m"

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

# =============================================================================
# TEST 1: Verificar estructura de archivos
# =============================================================================
log_info "TEST 1: Verificando estructura de archivos..."

# Verificar que existe el controlador
if [[ -f "api/controllers/DevolucionPedidoController.php" ]]; then
    log_success "DevolucionPedidoController.php existe"
else
    log_error "DevolucionPedidoController.php no encontrado"
fi

# Verificar que existe el index.php
if [[ -f "api/index.php" ]]; then
    log_success "api/index.php existe"
else
    log_error "api/index.php no encontrado"
fi

# Verificar que el controlador está incluido en index.php
if grep -q "DevolucionPedidoController" api/index.php; then
    log_success "DevolucionPedidoController está incluido en index.php"
else
    log_warning "DevolucionPedidoController no está incluido en index.php"
fi

# Verificar que el endpoint está en el switch
if grep -q "case 'devoluciones'" api/index.php; then
    log_success "Endpoint 'devoluciones' está configurado en index.php"
else
    log_warning "Endpoint 'devoluciones' no está configurado en index.php"
fi

echo ""

# =============================================================================
# TEST 2: Verificar sintaxis PHP
# =============================================================================
log_info "TEST 2: Verificando sintaxis PHP..."

# Verificar sintaxis del controlador
if php -l api/controllers/DevolucionPedidoController.php > /dev/null 2>&1; then
    log_success "Sintaxis de DevolucionPedidoController.php es válida"
else
    log_error "Error de sintaxis en DevolucionPedidoController.php"
    php -l api/controllers/DevolucionPedidoController.php
fi

# Verificar sintaxis del index.php
if php -l api/index.php > /dev/null 2>&1; then
    log_success "Sintaxis de index.php es válida"
else
    log_error "Error de sintaxis en index.php"
    php -l api/index.php
fi

echo ""

# =============================================================================
# TEST 3: Verificar métodos del controlador
# =============================================================================
log_info "TEST 3: Verificando métodos del controlador..."

# Verificar que existen los métodos principales
if grep -q "function handleRequest" api/controllers/DevolucionPedidoController.php; then
    log_success "Método handleRequest existe"
else
    log_error "Método handleRequest no encontrado"
fi

if grep -q "function procesarDevolucion" api/controllers/DevolucionPedidoController.php; then
    log_success "Método procesarDevolucion existe"
else
    log_error "Método procesarDevolucion no encontrado"
fi

if grep -q "function manejarNotificacionTPV" api/controllers/DevolucionPedidoController.php; then
    log_success "Método manejarNotificacionTPV existe"
else
    log_error "Método manejarNotificacionTPV no encontrado"
fi

if grep -q "function manejarResultadoTPV" api/controllers/DevolucionPedidoController.php; then
    log_success "Método manejarResultadoTPV existe"
else
    log_error "Método manejarResultadoTPV no encontrado"
fi

echo ""

# =============================================================================
# TEST 4: Verificar configuración de base de datos
# =============================================================================
log_info "TEST 4: Verificando configuración de base de datos..."

if [[ -f "api/config/database.php" ]]; then
    log_success "Archivo de configuración de base de datos existe"
    
    # Verificar sintaxis
    if php -l api/config/database.php > /dev/null 2>&1; then
        log_success "Sintaxis de database.php es válida"
    else
        log_error "Error de sintaxis en database.php"
    fi
else
    log_error "Archivo de configuración de base de datos no encontrado"
fi

echo ""

# =============================================================================
# TEST 5: Verificar archivos de test
# =============================================================================
log_info "TEST 5: Verificando archivos de test..."

test_files=("test_devoluciones_curl.sh" "config_test_devoluciones.sh" "quick_test_devoluciones.sh")

for file in "${test_files[@]}"; do
    if [[ -f "$file" ]]; then
        log_success "$file existe"
        
        # Verificar permisos de ejecución
        if [[ -x "$file" ]]; then
            log_success "$file tiene permisos de ejecución"
        else
            log_warning "$file no tiene permisos de ejecución"
            echo "  Ejecuta: chmod +x $file"
        fi
    else
        log_error "$file no encontrado"
    fi
done

echo ""

# =============================================================================
# RESUMEN
# =============================================================================
echo "📊 RESUMEN DE TESTS OFFLINE"
echo "=========================="
echo ""
log_info "Tests de estructura y sintaxis completados."
echo ""
echo "💡 PRÓXIMOS PASOS:"
echo "1. Si todos los tests pasan: ✅ La estructura está correcta"
echo "2. Para tests con servidor: configura un servidor web local (XAMPP/MAMP)"
echo "3. Actualiza config_test_devoluciones.sh con la URL correcta"
echo "4. Crea la tabla de devoluciones en la base de datos"
echo ""
echo "🔧 CONFIGURACIÓN RECOMENDADA:"
echo "- Servidor local: http://localhost/tamboapp/api"
echo "- O usar: http://localhost:8000 con servidor PHP integrado"
echo ""
echo "🚀 SERVIDOR PHP RÁPIDO:"
echo "cd api && php -S localhost:8000"
echo ""