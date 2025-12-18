import 'package:flutter/material.dart';
import 'package:simulador_app2app/core/models/sale_request.dart';
import 'package:simulador_app2app/core/utils/json_validator.dart';
import 'dart:convert';
import '../../lib/features/simulator/sale/sale_service.dart';

class JsonTestPage extends StatefulWidget {
  @override
  _JsonTestPageState createState() => _JsonTestPageState();
}

class _JsonTestPageState extends State<JsonTestPage> {
  String _result = '';
  String _generatedJson = '';
  String _exampleJson = '';

  @override
  void initState() {
    super.initState();
    _loadExample();
  }

  void _loadExample() {
    _exampleJson = JsonValidator.getExampleJson();
    setState(() {});
  }

  void _testJsonGeneration() {
    setState(() {
      _result = '';
      _generatedJson = '';
    });

    final testRequest = SaleRequest(
      amount: 1200,
      ticketNumber: '12345',
      restrictedCards: ['12345678', '12345679', '12345670'],
      allowedCards: ['87654321', '87654322', '87654323'],
    );

    // CORRECCIÓN: Usar toJson() y luego jsonEncode() en lugar de un método que no existe
    final jsonMap = testRequest.toJson();
    final generated = jsonEncode(jsonMap);
    
    setState(() {
      _generatedJson = generated;
      _result = '✅ JSON generado (${generated.length} caracteres)\n\n';
    });

    // Validar
    final validation = JsonValidator.validateGetnetJson(generated);
    
    setState(() {
      _result += '🧪 VALIDACIÓN:\n';
      _result += '• Válido: ${validation.isValid}\n';
      
      if (validation.errors.isNotEmpty) {
        _result += '\n❌ ERRORES:\n';
        for (final error in validation.errors) {
          _result += '  • $error\n';
        }
      }
      
      if (validation.warnings.isNotEmpty) {
        _result += '\n⚠️ ADVERTENCIAS:\n';
        for (final warning in validation.warnings) {
          _result += '  • $warning\n';
        }
      }
      
      // Comparar con ejemplo
      final exampleCompact = jsonEncode(jsonDecode(_exampleJson));
      final areEqual = JsonValidator.compareJson(generated, exampleCompact);
      
      _result += '\n🔄 COMPARACIÓN CON EJEMPLO:\n';
      _result += '• Son iguales: $areEqual\n';
      
      if (!areEqual) {
        _result += '\n📝 DIFERENCIAS:\n';
        _result += 'Generado: $generated\n';
        _result += 'Ejemplo:  $exampleCompact\n';
      }
    });
  }

  void _testSendSale() async {
    setState(() {
      _result = '🔄 Enviando venta de prueba...\n';
    });

    final request = SaleRequest(
      amount: 1200,
      ticketNumber: 'TEST${DateTime.now().millisecond}',
      restrictedCards: ['12345678', '12345679'],
      allowedCards: ['87654321', '87654322'],
    );

    final service = SaleService();
    
    try {
      final response = await service.sendSale(request);
      
      setState(() {
        _result += '✅ RESPUESTA:\n';
        _result += '${jsonEncode(response)}\n';
      });
    } catch (e) {
      setState(() {
        _result += '❌ ERROR:\n';
        _result += '$e\n';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test JSON Getnet')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('JSON de Ejemplo (Java):', 
                         style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        _exampleJson,
                        style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton(
                  child: Text('Generar JSON'),
                  onPressed: _testJsonGeneration,
                ),
                ElevatedButton(
                  child: Text('Enviar Venta Test'),
                  onPressed: _testSendSale,
                ),
                ElevatedButton(
                  child: Text('Limpiar'),
                  onPressed: () => setState(() {
                    _result = '';
                    _generatedJson = '';
                  }),
                ),
              ],
            ),

            if (_generatedJson.isNotEmpty) ...[
              SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('JSON Generado:', 
                           style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SelectableText(
                          _generatedJson,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: Colors.green[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            SizedBox(height: 20),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Resultado:', 
                         style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: BoxConstraints(maxHeight: 300),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          _result,
                          style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}