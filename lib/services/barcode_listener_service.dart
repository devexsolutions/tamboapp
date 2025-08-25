import 'package:flutter/material.dart';
import 'package:flutter_barcode_listener/flutter_barcode_listener.dart';

class BarcodeListenerService {
  static BarcodeListenerService? _instance;
  static BarcodeListenerService get instance => _instance ??= BarcodeListenerService._();
  
  BarcodeListenerService._();
  
  Function(String)? _onBarcodeScanned;
  bool _isListening = false;
  
  void startListening(Function(String) onBarcodeScanned) {
    if (_isListening) return;
    
    _onBarcodeScanned = onBarcodeScanned;
    _isListening = true;
    
    debugPrint('🔵 Servicio de pistola Bluetooth iniciado');
  }
  
  void stopListening() {
    if (!_isListening) return;
    
    _isListening = false;
    _onBarcodeScanned = null;
    debugPrint('🔴 Servicio de pistola Bluetooth detenido');
  }
  
  bool get isListening => _isListening;
  
  Function(String)? get onBarcodeScanned => _onBarcodeScanned;
  
  // Widget que debe envolver la pantalla para escuchar códigos
  Widget createListener({required Widget child}) {
    return BarcodeKeyboardListener(
      bufferDuration: const Duration(milliseconds: 200),
      onBarcodeScanned: (barcode) {
        debugPrint('📱 Código escaneado desde pistola Bluetooth: $barcode');
        _onBarcodeScanned?.call(barcode);
      },
      useKeyDownEvent: false,
      child: child,
    );
  }
}