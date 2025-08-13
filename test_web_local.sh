#!/bin/bash

echo "🌐 Probando Tambo Admin Web Localmente"
echo "======================================"

# Verificar que estamos en el directorio correcto
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: Ejecuta este script desde la raíz del proyecto Flutter"
    exit 1
fi

# Limpiar y construir
echo "🧹 Limpiando proyecto..."
flutter clean

echo "📦 Obteniendo dependencias..."
flutter pub get

echo "⚙️ Generando código..."
dart run build_runner build --delete-conflicting-outputs

echo "🏗️ Construyendo aplicación web..."
flutter build web --release --web-renderer canvaskit

# Verificar que la construcción fue exitosa
if [ ! -d "build/web" ]; then
    echo "❌ Error: La construcción web falló"
    exit 1
fi

echo "✅ Construcción completada!"
echo ""
echo "🚀 Iniciando servidor local..."
echo "📱 La aplicación estará disponible en: http://localhost:8000"
echo "🛑 Presiona Ctrl+C para detener el servidor"
echo ""

# Iniciar servidor local
cd build/web

# Intentar usar diferentes servidores según lo que esté disponible
if command -v python3 &> /dev/null; then
    echo "🐍 Usando Python 3..."
    python3 -m http.server 8000
elif command -v python &> /dev/null; then
    echo "🐍 Usando Python 2..."
    python -m SimpleHTTPServer 8000
elif command -v php &> /dev/null; then
    echo "🐘 Usando PHP..."
    php -S localhost:8000
elif command -v node &> /dev/null && command -v npx &> /dev/null; then
    echo "📦 Usando Node.js..."
    npx http-server -p 8000
else
    echo "❌ Error: No se encontró un servidor web disponible"
    echo "💡 Instala uno de los siguientes:"
    echo "   - Python: python3 -m http.server 8000"
    echo "   - PHP: php -S localhost:8000"
    echo "   - Node.js: npx http-server -p 8000"
    echo ""
    echo "📁 Los archivos están en: build/web/"
    exit 1
fi