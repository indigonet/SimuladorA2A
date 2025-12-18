// features/simulator/sale/sale_service.dart
import 'dart:async';
import 'package:flutter/services.dart';
import '../../../core/models/sale_request.dart';

class SaleService {
  static const MethodChannel _channel = MethodChannel('app2app_channel');
  static const int REQUEST_CODE = 3443;

  Future<Map<String, dynamic>> sendSale(SaleRequest request) async {
    try {
      print('🔧 SaleService - Iniciando...');
      
      // 1. Validar
      request.validate();
      
      // 2. Generar JSON EXACTO como Java
      final saleRequestJson = request.toJavaStyleJsonString();
      
      print('📤 JSON generado (${saleRequestJson.length} caracteres):');
      print(saleRequestJson);
      
      // 3. Verificar si coincide con ejemplo Java
      if (request.matchesJavaExample()) {
        print('✅ JSON IDÉNTICO al ejemplo Java ✓');
      }
      
      // 4. Preparar parámetros
      final channelParams = {
        'saleRequest': saleRequestJson,
        'requestCode': REQUEST_CODE,
      };
      
      print('📞 Llamando a Kotlin: sendSale');
      
      // 5. Invocar método nativo
      final result = await _channel.invokeMethod('sendSale', channelParams);
      
      print('✅ Respuesta de Kotlin: $result');
      
      // 6. Procesar respuesta
      return _processResponse(result);
      
    } on PlatformException catch (e) {
      print('❌ PlatformException:');
      print('   Código: ${e.code}');
      print('   Mensaje: ${e.message}');
      
      return {
        'success': false,
        'error': 'PlatformException',
        'code': e.code,
        'message': e.message,
      };
      
    } catch (e) {
      print('💥 Error: $e');
      return {
        'success': false,
        'error': 'UnknownError',
        'message': e.toString(),
      };
    }
  }

  Map<String, dynamic> _processResponse(dynamic result) {
    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }
    return {'success': true, 'response': result?.toString()};
  }

  Future<Map<String, dynamic>> checkTransactionStatus(String transactionId) async {
    try {
      print('🔍 SaleService - Verificando estado: $transactionId');
      
      final result = await _channel.invokeMethod('checkStatus', {
        'transactionId': transactionId,
      });
      
      return _processResponse(result);
      
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': 'PlatformException',
        'code': e.code,
        'message': e.message,
      };
    }
  }

  // Quitar 'static' y hacerlo método de instancia
  String testJsonGeneration() {
    final testRequest = SaleRequest(
      amount: 1200,
      ticketNumber: '12345',
      restrictedCards: ['12345678', '12345679', '12345670'],
      allowedCards: ['87654321', '87654322', '87654323'],
    );
    
    print('🧪 TEST JSON GENERATION');
    print('1. Java Style: ${testRequest.toJavaStyleJsonString()}');
    print('2. Formatted: ${testRequest.toJsonString()}');
    print('3. Map: ${testRequest.toMap()}');
    
    return testRequest.toJavaStyleJsonString();
  }
}