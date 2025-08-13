#!/bin/bash

echo "🍎 Solucionando Permisos de iOS - Tambo Admin"
echo "============================================="

# Verificar que estamos en el directorio correcto
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: Ejecuta este script desde la raíz del proyecto Flutter"
    exit 1
fi

echo "🧹 Limpiando proyecto iOS..."
flutter clean

echo "📦 Obteniendo dependencias..."
flutter pub get

echo "🔧 Limpiando build de iOS..."
rm -rf ios/build
rm -rf ios/Pods
rm -rf ios/Podfile.lock

echo "📱 Instalando CocoaPods..."
cd ios
pod deintegrate 2>/dev/null || true
pod install --repo-update
cd ..

echo "🏗️ Construyendo para iOS..."
flutter build ios --debug --no-codesign

echo ""
echo "✅ ¡Configuración completada!"
echo ""
echo "📋 Pasos para solucionar permisos de cámara:"
echo ""
echo "1️⃣ DESINSTALAR la app del iPhone:"
echo "   - Mantén presionado el icono de la app"
echo "   - Selecciona 'Eliminar App'"
echo "   - Confirma 'Eliminar'"
echo ""
echo "2️⃣ REINSTALAR la app:"
echo "   flutter run -d ios"
echo ""
echo "3️⃣ Al abrir la app por PRIMERA VEZ:"
echo "   - Ve a Preparar pedido"
echo "   - Toca el botón de escanear"
echo "   - iOS te preguntará por permisos de cámara"
echo "   - Toca 'Permitir'"
echo ""
echo "4️⃣ Si NO aparece el diálogo de permisos:"
echo "   - Ve a Configuración > Privacidad y Seguridad > Cámara"
echo "   - Busca 'Tambo Admin' en la lista"
echo "   - Activa el interruptor"
echo ""
echo "5️⃣ Si la app NO aparece en Configuración:"
echo "   - La app no se instaló correctamente"
echo "   - Repite los pasos 1-2"
echo ""
echo "🔧 Comandos útiles:"
echo "   flutter devices                    # Ver dispositivos"
echo "   flutter run -d ios --verbose       # Instalar con logs"
echo "   flutter logs                       # Ver logs en tiempo real"