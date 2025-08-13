# 🤖 Guía de Testing Android - Tambo Admin

## ✅ Compilación Exitosa

La aplicación se compiló correctamente para Android. El APK está listo en:
```
build/app/outputs/flutter-apk/app-debug.apk
```

## 📱 Instalación en Dispositivo Android

### **Opción 1: Instalación Directa**
```bash
flutter run -d android
```

### **Opción 2: Instalar APK**
```bash
flutter install
```

### **Opción 3: ADB Manual**
```bash
adb install build/app/outputs/flutter-apk/app-debug.apk
```

## 🔧 Verificar Dispositivos Conectados

```bash
flutter devices
# O
adb devices
```

## 🎯 Plan de Testing para Android

### **1. Verificar Permisos Automáticos**
Android maneja los permisos de forma más directa que iOS:

1. **Instalar la app**
2. **Abrir la app**
3. **Navegar a:** Pedido PED-2025-001 → "Preparar pedido"
4. **Tocar botón de cámara** 📷
5. **Android mostrará diálogo automáticamente:** "¿Permitir acceso a la cámara?"
6. **Tocar "Permitir"** ✅

### **2. Usar Herramienta de Diagnóstico**
- **Botón "?"** en la pantalla de preparación
- **Ver estado de permisos** en tiempo real
- **Botones de "Solicitar"** y "Probar Cámara"

### **3. Probar Escaneo Real**
Códigos de barras para probar:

| Código | Producto | Resultado Esperado |
|--------|----------|-------------------|
| `8411700026139` | Leche Central Lechera | ✅ Éxito + Notificación verde |
| `2303800001368` | Plátanos de Canarias | ✅ Éxito + Notificación verde |
| `1234567890123` | Pechuga de Pollo | ✅ Éxito + Notificación verde |
| `9999999999999` | Código inexistente | ❌ Error controlado |

### **4. Probar Simulador (Sin Cámara)**
- **Botones verdes** en la pantalla de preparación
- **Simulan escaneo** sin necesidad de cámara física
- **Perfecto para testing** rápido

## 🔍 Funcionalidades a Verificar

### **✅ Escaneo de Códigos:**
- [ ] Cámara se abre correctamente
- [ ] Detecta códigos de barras reales
- [ ] Muestra notificación de éxito
- [ ] Actualiza estado del producto
- [ ] Actualiza contadores de categorías

### **✅ Estados Visuales:**
- [ ] Progreso general se actualiza
- [ ] Botones de categorías cambian color
- [ ] Contadores muestran X/Y correctamente
- [ ] Productos "no disponibles" cuentan como procesados

### **✅ Filtrado por Categorías:**
- [ ] Tocar categoría filtra productos
- [ ] Banner informativo aparece
- [ ] "Mostrar todos" limpia filtro
- [ ] Navegación fluida

### **✅ Simulador de Códigos:**
- [ ] Botones verdes funcionan
- [ ] Simulan escaneo real
- [ ] Actualizan estado correctamente
- [ ] Muestran notificaciones

## 🚨 Problemas Comunes en Android

### **Problema 1: "Permiso de cámara denegado"**
**Solución:**
```
Configuración > Apps > Tambo Admin > Permisos > Cámara > Permitir
```

### **Problema 2: Cámara negra**
**Solución:**
1. Cerrar otras apps que usen cámara
2. Reiniciar la app
3. Usar simulador de códigos

### **Problema 3: No detecta códigos**
**Solución:**
1. Mejor iluminación
2. Enfocar bien el código
3. Probar con simulador primero

### **Problema 4: App se cierra**
**Solución:**
```bash
flutter logs  # Ver errores en tiempo real
```

## 📊 Ventajas de Android vs iOS

### **✅ Android:**
- ✅ **Permisos más directos** - Se solicitan automáticamente
- ✅ **Configuración accesible** - Fácil acceso a permisos de apps
- ✅ **Debugging más fácil** - Logs más accesibles
- ✅ **Instalación directa** - No necesita certificados

### **⚠️ iOS:**
- ⚠️ **Permisos más complejos** - Requiere configuración específica
- ⚠️ **Certificados necesarios** - Para instalación en dispositivo
- ⚠️ **Debugging limitado** - Menos acceso a logs del sistema

## 🎯 Flujo de Testing Recomendado

### **Paso 1: Instalación**
```bash
flutter run -d android
```

### **Paso 2: Navegación**
```
App → Pedido PED-2025-001 → "Preparar pedido"
```

### **Paso 3: Diagnóstico**
```
Botón "?" → Revisar permisos → "Probar Cámara"
```

### **Paso 4: Escaneo Real**
```
Botón cámara → Permitir permisos → Escanear código real
```

### **Paso 5: Simulador**
```
Botones verdes → Probar todos los códigos
```

### **Paso 6: Categorías**
```
Tocar categorías → Verificar filtrado → Verificar contadores
```

## 📱 Comandos Útiles

### **Ver Logs en Tiempo Real:**
```bash
flutter logs
```

### **Reinstalar App:**
```bash
flutter clean && flutter run -d android
```

### **Ver Información del Dispositivo:**
```bash
flutter devices -v
```

### **Desinstalar App:**
```bash
adb uninstall com.tambo.admin
```

## 🎉 Resultado Esperado

Después del testing en Android deberías tener:

1. ✅ **Permisos funcionando** automáticamente
2. ✅ **Cámara detectando** códigos reales
3. ✅ **Simulador funcionando** sin cámara
4. ✅ **Estados visuales** actualizándose correctamente
5. ✅ **Categorías filtrando** productos
6. ✅ **Contadores mostrando** progreso real

¡Android suele ser más directo con los permisos, así que debería funcionar sin problemas! 🚀

## 📞 Si Necesitas Ayuda

Si encuentras algún problema:
1. **Usa el diagnóstico integrado** (botón "?")
2. **Revisa los logs:** `flutter logs`
3. **Prueba el simulador** como alternativa
4. **Verifica permisos** en Configuración de Android