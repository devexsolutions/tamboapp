#!/bin/bash

echo "🧪 Testing Categorías de Productos - Tambo Admin"
echo "==============================================="

# Verificar que estamos en el directorio correcto
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: Ejecuta este script desde la raíz del proyecto Flutter"
    exit 1
fi

echo "📦 Obteniendo dependencias..."
flutter pub get

echo "⚙️ Generando código..."
dart run build_runner build --delete-conflicting-outputs

echo "🏗️ Construyendo aplicación..."
flutter build apk --debug

echo ""
echo "✅ ¡Aplicación construida exitosamente!"
echo ""
echo "📱 Para probar las categorías:"
echo "1. Ejecuta: flutter run"
echo "2. Ve al pedido PED-2025-001 (estado: preparando)"
echo "3. Toca 'Preparar pedido'"
echo "4. Verás botones de categorías con iconos y contadores"
echo ""
echo "🎯 Categorías disponibles en el pedido:"
echo "   🥛 Lácteos y Huevos (2 productos)"
echo "   🍎 Frutas y Verduras (1 producto)"
echo "   🥩 Carnes y Pescados (1 producto)"
echo "   🍞 Panadería y Bollería (1 producto)"
echo ""
echo "✨ Funcionalidades a probar:"
echo "   • Toca una categoría para filtrar productos"
echo "   • Los contadores muestran progreso (ej: 0/2, 1/1)"
echo "   • Los botones cambian de color al seleccionar"
echo "   • Toca 'Mostrar todos' para quitar filtro"
echo "   • Escanea códigos para ver actualización en tiempo real"