#!/bin/bash

echo "🤖 Compilando Tambo Admin para Android"
echo "======================================"

# Verificar que estamos en el directorio correcto
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: Ejecuta este script desde la raíz del proyecto Flutter"
    exit 1
fi

echo "🧹 Limpiando proyecto..."
flutter clean

echo "📦 Obteniendo dependencias..."
flutter pub get

echo "⚙️ Generando código..."
dart run build_runner build --delete-conflicting-outputs

echo "🔍 Verificando dispositivos Android..."
flutter devices | grep android

echo ""
echo "🏗️ Compilando APK de debug..."
flutter build apk --debug

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ ¡Compilación exitosa!"
    echo ""
    echo "📱 Para instalar en dispositivo Android:"
    echo "   flutter install"
    echo "   # O específicamente:"
    echo "   flutter run -d android"
    echo ""
    echo "📋 Funcionalidades a probar:"
    echo "   1. Ve a pedido PED-2025-001 (preparando)"
    echo "   2. Toca 'Preparar pedido'"
    echo "   3. Toca el botón '?' para diagnóstico de permisos"
    echo "   4. Toca el botón de cámara para escanear"
    echo "   5. Android debería solicitar permisos automáticamente"
    echo ""
    echo "🎯 Códigos de barras para probar:"
    echo "   📱 Leche: 8411700026139"
    echo "   📱 Plátanos: 2303800001368"
    echo "   🧪 O usa los botones verdes del simulador"
    echo ""
    echo "📁 APK generado en:"
    echo "   build/app/outputs/flutter-apk/app-debug.apk"
else
    echo ""
    echo "❌ Error en la compilación"
    echo "🔧 Intenta:"
    echo "   flutter doctor"
    echo "   flutter clean && flutter pub get"
fi