#!/bin/bash

echo "🍎 Instalador iOS - Tambo Admin"
echo "================================"

# Verificar que estamos en el directorio correcto
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: Ejecuta este script desde la raíz del proyecto Flutter"
    exit 1
fi

# Verificar dispositivos conectados
echo "📱 Verificando dispositivos iOS conectados..."
flutter devices | grep ios

# Limpiar proyecto
echo "🧹 Limpiando proyecto..."
flutter clean

# Obtener dependencias
echo "📦 Obteniendo dependencias..."
flutter pub get

# Generar código
echo "⚙️ Generando código..."
dart run build_runner build --delete-conflicting-outputs

# Instalar pods de iOS
echo "🔧 Instalando CocoaPods..."
cd ios
pod install
cd ..

# Ejecutar en iOS
echo "🚀 Ejecutando en iOS..."
flutter run -d ios --debug

echo "✅ ¡Instalación completada!"
echo "💡 Si hay errores de permisos, ve a Configuración > General > Gestión de dispositivos en tu iPhone"