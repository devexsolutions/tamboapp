# Configuración de Plataformas - Tambo Admin

## ✅ Soporte Agregado

### Android
- **Permisos configurados:**
  - `CAMERA` - Para escaneo de códigos de barras
  - `INTERNET` - Para conexiones de red
  - `ACCESS_NETWORK_STATE` - Para verificar estado de red
  - `CALL_PHONE` - Para realizar llamadas a clientes
  - `VIBRATE` - Para feedback háptico

- **Características:**
  - Cámara (opcional)
  - Autofocus (opcional)
  - Flash (opcional)

- **Configuración:**
  - SDK mínimo: 21 (Android 5.0)
  - SDK objetivo: 34 (Android 14)
  - Orientación: Portrait
  - MultiDex habilitado
  - R8 optimización habilitada

### iOS
- **Permisos configurados:**
  - `NSCameraUsageDescription` - Para escaneo de códigos
  - `NSPhotoLibraryUsageDescription` - Para acceso a galería
  - `NSMicrophoneUsageDescription` - Para comunicación

- **Configuración:**
  - Orientación: Solo Portrait
  - Transporte de red: Permitido (para desarrollo)
  - Bundle ID: com.tambo.admin

## 🛠️ Archivos Modificados

### Android
- `android/app/src/main/AndroidManifest.xml` - Permisos y configuración
- `android/app/build.gradle` - Configuración de compilación
- `android/gradle.properties` - Optimizaciones de Gradle
- `android/app/src/main/res/xml/network_security_config.xml` - Seguridad de red

### iOS
- `ios/Runner/Info.plist` - Permisos y configuración
- Bundle ID actualizado

### Flutter
- `lib/utils/permissions_helper.dart` - Helper para manejo de permisos
- `lib/screens/preparacion_pedido_screen.dart` - Integración de permisos

## 🚀 Comandos para Ejecutar

### Android
```bash
flutter run -d android
flutter build apk --release
```

### iOS
```bash
flutter run -d ios
flutter build ios --release
```

### Desarrollo
```bash
flutter run  # Detecta automáticamente el dispositivo conectado
```

## 📱 Funcionalidades Soportadas

1. **Escaneo de códigos de barras** - Funciona en ambas plataformas
2. **Gestión de pedidos** - Interfaz nativa optimizada
3. **Llamadas telefónicas** - Integración con apps nativas
4. **Navegación** - Optimizada para móviles
5. **Notificaciones** - Preparado para implementar

## 🔧 Próximos Pasos

1. **Iconos de aplicación:** Crear y configurar iconos personalizados
2. **Splash screen:** Personalizar pantalla de carga
3. **Notificaciones push:** Implementar Firebase
4. **Distribución:** Configurar para App Store y Google Play

## 📋 Requisitos del Sistema

### Para Desarrollo Android
- Android Studio
- Android SDK 21+
- Java 8+

### Para Desarrollo iOS
- Xcode 12+
- iOS 11+
- macOS para compilación

## 🐛 Solución de Problemas

### Error de permisos de cámara
- Verificar que los permisos están en AndroidManifest.xml e Info.plist
- Usar `PermissionsHelper.handleCameraPermission()` antes de usar la cámara

### Error de compilación Android
- Ejecutar `flutter clean && flutter pub get`
- Verificar que Android SDK esté actualizado

### Error de compilación iOS
- Ejecutar `cd ios && pod install`
- Verificar certificados de desarrollo en Xcode