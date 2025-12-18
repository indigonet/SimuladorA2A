// main.dart CORREGIDO
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart'; // ← IMPORTANTE: Agregar este import
import 'core/models/sale_request.dart';
import 'features/simulator/sale/sale_service.dart';

void main() {
  print('🚀 INICIANDO SIMULADOR GETNET');
  
  // Test CRÍTICO: Comparar con Java
  print('\n🧪 COMPARACIÓN CON EJEMPLO JAVA:');
  
  final javaExample = '''
{"Amount":1200,"TicketNumber":"12345","PrintOnPos":true,"SaleType":1,"EmployeeId":1,"TypeApp":0,"RestrictedCards":["12345678","12345679","12345670"],"AllowedCards":["87654321","87654322","87654323"],"PlaceCardToPayTimeout":20,"PaymentResultTimeout":2}
'''.trim();
  
  print('Java Example (${javaExample.length} chars):');
  print(javaExample);
  
  final testRequest = SaleRequest(
    amount: 1200,
    ticketNumber: '12345',
    restrictedCards: ['12345678', '12345679', '12345670'],
    allowedCards: ['87654321', '87654322', '87654323'],
  );
  
  final myJson = testRequest.toJavaStyleJsonString();
  print('\nFlutter Generated (${myJson.length} chars):');
  print(myJson);
  
  if (myJson == javaExample) {
    print('\n✅ ¡PERFECTO! JSON IDÉNTICO al Java ✓');
  } else {
    print('\n❌ ¡PROBLEMA! JSON DIFERENTE al Java');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Getnet Simulator',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TestPage(),
    );
  }
}

class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  _TestPageState createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  final SaleService _service = SaleService();
  bool _isLoading = false;
  String _log = '';

  void _addLog(String message) {
    print(message);
    setState(() {
      _log += '$message\n';
    });
  }

  void _clearLog() {
    setState(() {
      _log = '';
    });
  }

  Future<void> _testExactJavaExample() async {
    _addLog('\n=== TEST: Ejemplo EXACTO Java ===');
    
    setState(() => _isLoading = true);
    
    try {
      final request = SaleRequest(
        amount: 1200,
        ticketNumber: '12345',
        printOnPos: true,
        saleType: 1,
        employeeId: 1,
        typeApp: 0,
        restrictedCards: ['12345678', '12345679', '12345670'],
        allowedCards: ['87654321', '87654322', '87654323'],
        placeCardToPayTimeout: 20,
        paymentResultTimeout: 2,
      );
      
      _addLog('✅ Request creado (idéntico a Java)');
      
      if (request.matchesJavaExample()) {
        _addLog('✅ JSON 100% idéntico al ejemplo Java');
      }
      
      _addLog('📤 Enviando a Kotlin...');
      final response = await _service.sendSale(request);
      
      _addLog('✅ Respuesta recibida:');
      _addLog(jsonEncode(response));
      
    } catch (e) {
      _addLog('❌ Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testCustomSale() async {
    _addLog('\n=== TEST: Venta Personalizada ===');
    
    setState(() => _isLoading = true);
    
    try {
      final request = SaleRequest(
        amount: 5000,
        ticketNumber: 'VENTA${DateTime.now().millisecond}',
        printOnPos: true,
        saleType: 2,
        employeeId: 5,
        typeApp: 1,
        placeCardToPayTimeout: 30,
        paymentResultTimeout: 5,
      );
      
      _addLog('✅ Request personalizado creado');
      _addLog('JSON: ${request.toJavaStyleJsonString()}');
      
      final response = await _service.sendSale(request);
      
      _addLog('✅ Respuesta: ${jsonEncode(response)}');
      
    } catch (e) {
      _addLog('❌ Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testChannelDirect() async {
    _addLog('\n=== TEST: Canal Directo ===');
    
    try {
      // CORRECCIÓN: No usar 'const' con MethodChannel
      final channel = MethodChannel('app2app_channel');
      
      final javaJson = '''
{"Amount":1200,"TicketNumber":"12345","PrintOnPos":true,"SaleType":1,"EmployeeId":1,"TypeApp":0,"RestrictedCards":["12345678","12345679","12345670"],"AllowedCards":["87654321","87654322","87654323"],"PlaceCardToPayTimeout":20,"PaymentResultTimeout":2}
'''.trim();
      
      _addLog('📤 Enviando JSON Java puro...');
      
      final result = await channel.invokeMethod('sendSale', {
        'saleRequest': javaJson,
        'requestCode': 3443,
      });
      
      _addLog('✅ Respuesta: $result');
      
    } on PlatformException catch (e) {
      _addLog('❌ PlatformException:');
      _addLog('   Código: ${e.code}');
      _addLog('   Mensaje: ${e.message}');
    } catch (e) {
      _addLog('💥 Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Getnet - Test Java Puro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _clearLog,
            tooltip: 'Limpiar logs',
          ),
        ],
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Pruebas de Integración',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Objetivo: Replicar EXACTAMENTE el comportamiento Java',
                    style: TextStyle(color: Colors.blue),
                  ),
                  const SizedBox(height: 20),
                  
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testExactJavaExample,
                        icon: const Icon(Icons.code),
                        label: const Text('Ejemplo Java EXACTO'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testCustomSale,
                        icon: const Icon(Icons.edit),
                        label: const Text('Venta Personalizada'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _testChannelDirect,
                        icon: const Icon(Icons.settings_ethernet),
                        label: const Text('Canal Directo'),
                      ),
                    ],
                  ),
                  
                  if (_isLoading) ...[
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(),
                    const SizedBox(height: 10),
                    const Text('Procesando...'),
                  ],
                ],
              ),
            ),
          ),
          
          Expanded(
            child: Card(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Logs:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SingleChildScrollView(
                          child: Text(
                            _log.isEmpty 
                                ? 'Presiona un botón para comenzar...\n\n'
                                  '✅ Kotlin configurado: sendSale\n'
                                  '✅ Action: cl.getnet.payment.action.SALE\n'
                                  '✅ Extra: params\n'
                                  '✅ RequestCode: 3443'
                                : _log,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}