# 📱 Solución de Problemas - Cámara iOS

## 🚨 Problema: "La app no aparece en Configuración > Cámara"

### ✅ Solución Paso a Paso:

## 1️⃣ **DESINSTALAR Completamente la App**

```bash
# En el iPhone:
1. Mantén presionado el icono de "Tambo Admin"
2. Selecciona "Eliminar App"
3. Confirma "Eliminar"
4. Reinicia el iPhone (opcional pero recomendado)
```

## 2️⃣ **LIMPIAR el Proyecto Flutter**

```bash
# En tu Mac:
./fix_ios_permissions.sh
```

O manualmente:
```bash
flutter clean
rm -rf ios/build ios/Pods ios/Podfile.lock
cd ios && pod install && cd ..
```

## 3️⃣ **REINSTALAR la App**

```bash
# Verificar dispositivos conectados
flutter devices

# Instalar en iPhone específico
flutter run -d ios --verbose
```

## 4️⃣ **PRIMERA EJECUCIÓN (Crítico)**

1. **Abre la app recién instalada**
2. **Ve a "Preparar pedido"** (PED-2025-001)
3. **Toca el botón de cámara** 📷
4. **iOS DEBE mostrar el diálogo de permisos**
5. **Toca "Permitir"** ✅

## 5️⃣ **Verificar en Configuración**

```
iPhone > Configuración > Privacidad y Seguridad > Cámara
```
- **Debe aparecer "Tambo Admin"** en la lista
- **El interruptor debe estar activado** 🟢

## 🔧 **Herramientas de Diagnóstico**

### **Pantalla de Diagnóstico Integrada:**
1. En la app, ve a "Preparar pedido"
2. Toca el icono **"?"** en la esquina superior
3. Revisa el estado de todos los permisos
4. Usa los botones de "Solicitar" y "Probar Cámara"

### **Verificación Manual:**
```bash
# Ver logs en tiempo real
flutter logs

# Instalar con logs detallados
flutter run -d ios --verbose
```

## 🐛 **Problemas Comunes y Soluciones**

### **Problema 1: App no solicita permisos**
**Causa:** La app se instaló sobre una versión anterior
**Solución:** Desinstalar completamente y reinstalar

### **Problema 2: "Permiso denegado permanentemente"**
**Causa:** Se tocó "No permitir" anteriormente
**Solución:** 
1. Configuración > Privacidad > Cámara > Tambo Admin > Activar
2. O desinstalar/reinstalar

### **Problema 3: App se cierra al usar cámara**
**Causa:** Configuración incorrecta o conflicto de permisos
**Solución:**
1. Verificar Info.plist tiene NSCameraUsageDescription
2. Reinstalar la app
3. Verificar que no hay otras apps usando la cámara

### **Problema 4: Cámara negra o no funciona**
**Causa:** Problema con mobile_scanner
**Solución:**
1. Usar el simulador de códigos (botones verdes)
2. Reiniciar la app
3. Verificar que la cámara funciona en otras apps

## 📋 **Checklist de Verificación**

### **Antes de Instalar:**
- [ ] Proyecto limpio (`flutter clean`)
- [ ] CocoaPods actualizado (`pod install`)
- [ ] Info.plist contiene NSCameraUsageDescription
- [ ] iPhone desbloqueado y conectado

### **Durante la Instalación:**
- [ ] No hay errores en `flutter run`
- [ ] App aparece en el iPhone
- [ ] App se abre sin crashes

### **Primera Ejecución:**
- [ ] Navegar a "Preparar pedido"
- [ ] Tocar botón de cámara
- [ ] Aparece diálogo de permisos de iOS
- [ ] Tocar "Permitir"

### **Verificación Final:**
- [ ] App aparece en Configuración > Cámara
- [ ] Interruptor de cámara activado
- [ ] Escáner funciona correctamente
- [ ] Códigos de barras se detectan

## 🔍 **Códigos de Prueba**

Una vez que la cámara funcione, prueba estos códigos:

| Código | Producto | Resultado Esperado |
|--------|----------|-------------------|
| `8411700026139` | Leche Central Lechera | ✅ Éxito |
| `2303800001368` | Plátanos de Canarias | ✅ Éxito |
| `9999999999999` | Código inexistente | ❌ Error controlado |

## 🆘 **Si Nada Funciona**

### **Opción 1: Usar Simulador**
- En la pantalla de preparación
- Usa los **botones verdes** del "Simulador de Códigos"
- Funciona sin cámara para testing

### **Opción 2: Verificar Configuración**
```bash
# Verificar Info.plist
cat ios/Runner/Info.plist | grep -A1 NSCameraUsageDescription

# Verificar dependencias
flutter pub deps
```

### **Opción 3: Crear Nuevo Proyecto**
Si el problema persiste, puede ser un problema de configuración profundo:
```bash
flutter create --platforms=ios nuevo_proyecto
# Copiar código y configuración
```

## 📞 **Información de Debug**

### **Logs Importantes:**
```
[VERBOSE-2:ui_dart_state.cc(209)] Unhandled Exception: PlatformException(camera_access_denied)
```
= Permisos de cámara denegados

```
[ERROR:flutter/runtime/dart_vm_initializer.cc(41)] Unhandled Exception: MissingPluginException
```
= Plugin mobile_scanner no configurado correctamente

### **Comandos de Debug:**
```bash
# Ver estado de permisos (en la app)
Pantalla de Diagnóstico > Estado de Permisos

# Ver logs del sistema
flutter logs | grep -i camera

# Verificar instalación
flutter doctor -v
```

## ✅ **Resultado Esperado**

Después de seguir estos pasos:
1. ✅ La app aparece en Configuración > Cámara
2. ✅ El permiso está activado
3. ✅ El escáner funciona correctamente
4. ✅ Los códigos de barras se detectan
5. ✅ Los productos se marcan como despachados

¡Una vez que funcione, el sistema de escaneo es muy fluido y preciso! 🎉