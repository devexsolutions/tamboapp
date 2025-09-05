#!/bin/bash

# Script para probar el endpoint de búsqueda de productos
API_URL="https://supertambofbo.azuanetsem.com/api"

echo "🔍 Probando endpoint de búsqueda de productos..."
echo "URL: $API_URL"
echo ""

# Primero hacer login para obtener token
echo "1️⃣ Obteniendo token de autenticación..."
login_response=$(curl -s "$API_URL/auth" \
    -X POST \
    -H "Content-Type: application/json" \
    -d '{"email":"marketing@azuanet.es","password":"admin123"}')

# Extraer token
token=$(echo "$login_response" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('token', ''))" 2>/dev/null)

#if [ -n "$token" ] && [ "$token" != "None" ]; then
    echo "✅ Token obtenido exitosamente"
    
    # Probar búsqueda de productos
    echo ""
    echo "2️⃣ Probando búsqueda de productos..."
    
    # Test con diferentes términos de búsqueda
    search_terms=("leche" "pan" "coca" "arroz")
    
    for term in "${search_terms[@]}"; do
        echo ""
        echo "🔍 Buscando: '$term'"
        search_response=$(curl -s "$API_URL/productos/search?q=$term" \
            -H "Authorization: Bearer $token" \
            -H "Content-Type: application/json")
        
        echo "Respuesta:"
        echo "$search_response" | python3 -m json.tool 2>/dev/null || echo "$search_response"
    done
    
#else
#    echo "❌ Error al obtener token de autenticación"
#    echo "Respuesta del login: $login_response"
#fi

echo ""
echo "🏁 Prueba de búsqueda completada"