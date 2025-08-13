# 📷 Guía de Testing - Códigos de Barras

## 🎯 Códigos de Barras Configurados

### ✅ Códigos Reales en el Pedido PED-2025-001:

| Código | Producto | Estado |
|--------|----------|--------|
| `8411700026139` | Leche Entera Central Lechera 1L | ✅ Funcional |
| `2303800001368` | Plátanos de Canarias 1kg | ✅ Funcional |
| `1234567890123` | Pechuga de Pollo Fileteada | ✅ Funcional |
| `7501000123456` | Pan de Molde Integral Bimbo | ✅ Funcional |
| `3033710065967` | Yogur Natural Danone Pack 8 | ✅ Funcional |

### ❌ Código de Prueba (No existe):
| Código | Resultado |
|--------|-----------|
| `9999999999999` | Error: Producto no encontrado |

## 🧪 Métodos de Testing

### 1. **Testing con Dispositivo Móvil Real:**
```bash
# Ejecutar en dispositivo
flutter run -d [DEVICE_ID]

# Navegar a:
# 1. Pantalla principal
# 2. Pedido PED-2025-001 (estado: preparando)
# 3. Botón "Preparar pedido"
# 4. Usar cámara para escanear códigos reales
```

### 2. **Testing con Simulador (Sin Cámara):**
- En la pantalla de preparación, usar los botones verdes del "Simulador de Códigos"
- Cada botón simula el escaneo de un código específico
- Perfecto para testing en emulador o sin productos físicos

### 3. **Testing Web (Limitado):**
- La cámara puede no funcionar en todos los navegadores web
- Usar el simulador de códigos para testing web

## 📱 Flujos de Testing

### Flujo 1: Escaneo Directo
1. Abrir pantalla de preparación
2. Activar escáner (botón cámara)
3. Escanear cualquier código del pedido
4. ✅ Producto se marca como despachado automáticamente

### Flujo 2: Escaneo Dirigido
1. Seleccionar producto específico (botón "Escanear")
2. Escanear el código correcto del producto
3. ✅ Producto se marca como despachado
4. ❌ Si escaneas código incorrecto → Error con detalles

### Flujo 3: Casos de Error
1. **Código inexistente**: Escanear `9999999999999`
   - Resultado: Dialog "Producto No Encontrado"
2. **Código incorrecto**: Seleccionar leche, escanear plátanos
   - Resultado: Dialog "Código Incorrecto" con detalles
3. **Producto ya procesado**: Escanear código ya despachado
   - Resultado: Notificación "Producto ya procesado"

## 🔍 Verificaciones de Testing

### ✅ Checklist de Funcionalidades:

- [ ] **Permisos de cámara**: Se solicitan correctamente
- [ ] **Escaneo directo**: Funciona con códigos reales
- [ ] **Escaneo dirigido**: Valida código correcto
- [ ] **Feedback visual**: SnackBar de éxito/error
- [ ] **Feedback de error**: Dialogs informativos
- [ ] **Estado del producto**: Se actualiza correctamente
- [ ] **Progreso del pedido**: Se actualiza en tiempo real
- [ ] **Simulador**: Funciona sin cámara
- [ ] **Logging**: Se muestran códigos en consola

### 🐛 Casos de Error a Probar:

1. **Sin permisos de cámara**
2. **Cámara no disponible**
3. **Código ilegible/dañado**
4. **Código de otro pedido**
5. **Producto ya procesado**
6. **Conexión de red perdida**

## 📊 Logs de Debug

### Consola de Flutter:
```
📷 Código escaneado: 8411700026139
✅ Producto encontrado: Leche Entera Central Lechera
🔄 Estado actualizado: pendiente → despachado
```

### Verificar en DevTools:
- Estado del provider
- Cambios en el modelo de datos
- Errores de red o permisos

## 🚀 Comandos de Testing

### Ejecutar en Android:
```bash
flutter run -d android
# O específico:
flutter run -d emulator-5554
```

### Ejecutar en iOS:
```bash
flutter run -d ios
# O específico:
flutter run -d "iPhone 15 Pro"
```

### Testing con Hot Reload:
```bash
# Cambios en tiempo real
flutter run --hot
```

### Logs detallados:
```bash
flutter run --verbose
```

## 📋 Escenarios de Testing Recomendados

### Escenario 1: Usuario Nuevo
1. Primera vez usando la app
2. Permisos de cámara
3. Tutorial de escaneo
4. Primer código exitoso

### Escenario 2: Usuario Experimentado
1. Escaneo rápido múltiples productos
2. Manejo de errores
3. Sustituciones y productos no disponibles

### Escenario 3: Condiciones Adversas
1. Poca luz
2. Códigos dañados
3. Cámara sucia
4. Conexión lenta

## 🔧 Troubleshooting

### Problema: Cámara no funciona
**Solución:**
1. Verificar permisos en configuración del dispositivo
2. Reiniciar la aplicación
3. Usar simulador de códigos

### Problema: Código no se reconoce
**Solución:**
1. Verificar que el código está en el JSON
2. Limpiar lente de la cámara
3. Mejor iluminación
4. Probar con simulador

### Problema: App se cierra al escanear
**Solución:**
1. Verificar logs de error
2. Actualizar dependencias
3. Probar en dispositivo diferente

## 📈 Métricas de Testing

### Tiempo de Respuesta:
- Escaneo exitoso: < 2 segundos
- Detección de error: < 1 segundo
- Actualización UI: Inmediata

### Precisión:
- Códigos correctos: 100% reconocimiento
- Códigos incorrectos: 100% detección de error
- Falsos positivos: 0%

## 🎉 Testing Completado

Una vez probados todos los escenarios:
1. ✅ Funcionalidad básica
2. ✅ Manejo de errores
3. ✅ UX/UI responsive
4. ✅ Rendimiento aceptable

¡La funcionalidad de códigos de barras está lista para producción! 🚀