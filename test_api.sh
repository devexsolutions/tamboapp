#!/bin/bash

# Script para probar la API de Tambo Admin
API_URL="https://supertambofbo.azuanetsem.com/api"

echo "🧪 Probando API de Tambo Admin..."
echo "URL: $API_URL"
echo ""

# Test 1: Verificar que la API responda
echo "1️⃣ Verificando conectividad..."
response=$(curl -s -o /dev/null -w "%{http_code}" "$API_URL/auth" -X POST -H "Content-Type: application/json" -d '{}')
if [ "$response" = "000" ]; then
    echo "❌ Error: No se puede conectar a la API"
    echo "   Verifica que el servidor esté funcionando y la URL sea correcta"
    exit 1
else
    echo "✅ API responde (código: $response)"
fi

# Test 2: Probar login
echo ""
echo "2️⃣ Probando login..."
login_response=$(curl -s "$API_URL/auth" \
    -X POST \
    -H "Content-Type: application/json" \
    -d '{"email":"marketing@azuanet.es","password":"admin123"}')

echo "Respuesta del login:"
echo "$login_response" | python3 -m json.tool 2>/dev/null || echo "$login_response"

# Extraer token si existe
token=$(echo "$login_response" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('token', ''))" 2>/dev/null)

if [ -n "$token" ] && [ "$token" != "None" ]; then
    echo "✅ Login exitoso, token obtenido"
    
    # Test 3: Probar endpoint de pedidos
    echo ""
    echo "3️⃣ Probando endpoint de pedidos..."
    pedidos_response=$(curl -s "$API_URL/pedidos" \
        -H "Authorization: Bearer $token" \
        -H "Content-Type: application/json")
    
    echo "Respuesta de pedidos:"
    echo "$pedidos_response" | python3 -m json.tool 2>/dev/null || echo "$pedidos_response"
    
    # Test 4: Probar estadísticas
    echo ""
    echo "4️⃣ Probando endpoint de estadísticas..."
    stats_response=$(curl -s "$API_URL/estadisticas" \
        -H "Authorization: Bearer $token" \
        -H "Content-Type: application/json")
    
    echo "Respuesta de estadísticas:"
    echo "$stats_response" | python3 -m json.tool 2>/dev/null || echo "$stats_response"
    
else
    echo "❌ Login falló o no se obtuvo token"
    echo "   Verifica las credenciales y la configuración de la base de datos"
fi

echo ""
echo "🏁 Prueba completada"
echo ""
echo "📱 Para probar en Flutter, ejecuta:"
echo "   flutter run -t lib/main_api.dart"