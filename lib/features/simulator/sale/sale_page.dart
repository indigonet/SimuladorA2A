// features/simulator/sale/sale_page.dart - VERSIÓN CORREGIDA PARA EVITAR OVERFLOW
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/sale_request.dart';
import 'sale_service.dart';

class SalePage extends StatefulWidget {
  const SalePage({Key? key}) : super(key: key);

  @override
  State<SalePage> createState() => _SalePageState();
}

class _SalePageState extends State<SalePage> {
  // Controladores para los campos del formulario
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _ticketController = TextEditingController();
  final TextEditingController _saleTypeController = TextEditingController();
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _placeTimeoutController = TextEditingController();
  final TextEditingController _paymentTimeoutController = TextEditingController();
  final TextEditingController _restrictedCardsController = TextEditingController();
  final TextEditingController _allowedCardsController = TextEditingController();

  bool _printOnPos = true;
  int _typeApp = 0;
  bool _isLoading = false;

  final SaleService _saleService = SaleService();

  @override
  void initState() {
    super.initState();
    // Valores por defecto
    _amountController.text = '1200';
    _ticketController.text = '12345';
    _saleTypeController.text = '1';
    _employeeIdController.text = '1';
    _placeTimeoutController.text = '20';
    _paymentTimeoutController.text = '2';
    _restrictedCardsController.text = '12345678, 12345679, 12345670';
    _allowedCardsController.text = '87654321, 87654322, 87654323';
  }

  @override
  void dispose() {
    // Limpiar controladores
    _amountController.dispose();
    _ticketController.dispose();
    _saleTypeController.dispose();
    _employeeIdController.dispose();
    _placeTimeoutController.dispose();
    _paymentTimeoutController.dispose();
    _restrictedCardsController.dispose();
    _allowedCardsController.dispose();
    super.dispose();
  }

  // Método para parsear tarjetas (separadas por coma)
  List<String> _parseCards(String input) {
    if (input.trim().isEmpty) return [];
    return input.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

 SaleRequest _buildSaleRequest() {
  return SaleRequest(
    amount: double.tryParse(_amountController.text) ?? 0,
    ticketNumber: _ticketController.text,
    printOnPos: _printOnPos,
    saleType: int.tryParse(_saleTypeController.text) ?? 1,
    employeeId: int.tryParse(_employeeIdController.text) ?? 1,
    typeApp: _typeApp,
    restrictedCards: _parseCards(_restrictedCardsController.text),
    allowedCards: _parseCards(_allowedCardsController.text),
    placeCardToPayTimeout: int.tryParse(_placeTimeoutController.text),  // OK - nullable
    paymentResultTimeout: int.tryParse(_paymentTimeoutController.text), // OK - nullable
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('POST Venta'),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelpDialog,
            tooltip: 'Ayuda',
          ),
        ],
      ),
      body: SafeArea(  // ⬅️ Agregar SafeArea
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),  // ⬅️ Asegurar que siempre pueda hacer scroll
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Encabezado
              _buildHeader(),
              
              const SizedBox(height: 24),
              
              // Formulario
              _buildForm(),
              
              const SizedBox(height: 32),
              
              // Botones de acción
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                _buildActionButtons(),
              
              const SizedBox(height: 20),  // ⬅️ Espacio adicional al final
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.payment, color: Colors.green),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Configuración de Venta',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Configura todos los parámetros necesarios para procesar una transacción de venta.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Los campos marcados con * son obligatorios.',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección: Parámetros principales
            const Text(
              'Parámetros Principales',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            
            // Monto
            _buildTextField(
              controller: _amountController,
              label: 'Monto *',
              hintText: 'Ej: 1200.00',
              icon: Icons.attach_money,
              keyboardType: TextInputType.number,
              isRequired: true,
            ),
            
            const SizedBox(height: 16),
            
            // Número de Ticket
            _buildTextField(
              controller: _ticketController,
              label: 'Número de Ticket *',
              hintText: 'Ej: 12345',
              icon: Icons.receipt,
              isRequired: true,
            ),
            
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            
            // Sección: Configuración de impresión
            const Text(
              'Configuración de Impresión',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            
            SwitchListTile(
              title: const Text('Imprimir en POS'),
              subtitle: const Text('Generar comprobante físico en la terminal'),
              value: _printOnPos,
              onChanged: (value) {
                setState(() {
                  _printOnPos = value;
                });
              },
              secondary: const Icon(Icons.print, color: Colors.blue),
              activeTrackColor: Colors.green.shade100,
              activeThumbColor: Colors.green,
            ),
            
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            
            // Sección: Configuración de tipos
            const Text(
              'Configuración de Tipos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _saleTypeController,
                    label: 'Tipo de Venta',
                    hintText: 'Ej: 1',
                    icon: Icons.type_specimen,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: _employeeIdController,
                    label: 'ID Empleado',
                    hintText: 'Ej: 1',
                    icon: Icons.badge,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Tipo de App
            const Text(
              'Tipo de Aplicación:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: [
                _buildTypeAppChip(0, 'POS Estándar'),
                _buildTypeAppChip(1, 'E-Commerce'),
                _buildTypeAppChip(2, 'Móvil'),
                _buildTypeAppChip(3, 'Autoservicio'),
              ],
            ),
            
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            
            // Sección: Timeouts
            const Text(
              'Configuración de Timeouts',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _placeTimeoutController,
                    label: 'Colocar Tarjeta (segundos)',
                    hintText: 'Ej: 20',
                    icon: Icons.timer,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: _paymentTimeoutController,
                    label: 'Resultado Pago (segundos)',
                    hintText: 'Ej: 2',
                    icon: Icons.timer_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            
            // Sección: Tarjetas
            const Text(
              'Control de Tarjetas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildTextField(
              controller: _restrictedCardsController,
              label: 'Tarjetas Restringidas',
              hintText: 'Separadas por coma. Ej: 12345678, 12345679',
              icon: Icons.block,
              maxLines: 2,
            ),
            
            const SizedBox(height: 16),
            
            _buildTextField(
              controller: _allowedCardsController,
              label: 'Tarjetas Permitidas',
              hintText: 'Separadas por coma. Ej: 87654321, 87654322',
              icon: Icons.check_circle,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hintText,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        hintText: hintText,
        prefixIcon: icon != null ? Icon(icon) : null,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
    );
  }

  Widget _buildTypeAppChip(int value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _typeApp == value,
      onSelected: (selected) {
        setState(() {
          _typeApp = selected ? value : _typeApp;
        });
      },
      selectedColor: Colors.blue.shade100,
      labelStyle: TextStyle(
        color: _typeApp == value ? Colors.blue.shade800 : Colors.grey.shade700,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _showJsonPreview,
            icon: const Icon(Icons.code),
            label: const Text('VER JSON'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.blue),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _sendSaleRequest,
            icon: const Icon(Icons.send),
            label: const Text('ENVIAR VENTA'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _sendSaleRequest() async {
    // Validaciones básicas
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showErrorDialog('El monto debe ser un número mayor a 0');
      return;
    }
    
    if (_ticketController.text.isEmpty) {
      _showErrorDialog('El número de ticket es obligatorio');
      return;
    }
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final request = _buildSaleRequest();
      request.validate();  // Validar usando el método de SaleRequest
      
      final response = await _saleService.sendSale(request);
      
      _showSuccessDialog(response);
    } catch (e) {
      _showErrorDialog(e.toString());
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showJsonPreview() {
    final request = _buildSaleRequest();
    final jsonMap = request.toJson();
    final jsonString = jsonEncode(jsonMap);
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.code, color: Colors.blue),
              SizedBox(width: 12),
              Text('JSON de Venta'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Este será el JSON enviado al Intent:',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    _formatJson(jsonMap),
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'String completo para Intent:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  jsonString,
                  style: const TextStyle(
                    color: Colors.blue,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CERRAR'),
            ),
            ElevatedButton(
              onPressed: () {
                _copyToClipboard(jsonString);
                Navigator.pop(context);
              },
              child: const Text('COPIAR JSON'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog(Map<String, dynamic> response) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Venta Exitosa'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('La transacción fue procesada correctamente.'),
            const SizedBox(height: 16),
            Text(
              'ID Transacción: ${response['transactionId'] ?? 'N/A'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Estado: ${response['status'] ?? 'N/A'}'),
            Text('Monto: ${response['amount'] ?? 'N/A'}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text('Error'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('JSON copiado al portapapeles'),
        backgroundColor: Colors.green,
      ),
    );
  }

  String _formatJson(Map<String, dynamic> json) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(json);
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ayuda - Parámetros de Venta'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHelpItem(
                  'Amount',
                  'Monto de la transacción en la moneda local',
                  'Obligatorio',
                ),
                _buildHelpItem(
                  'TicketNumber',
                  'Número único que identifica la transacción',
                  'Obligatorio',
                ),
                _buildHelpItem(
                  'PrintOnPos',
                  'Si se debe imprimir comprobante en el terminal POS',
                  'Opcional (default: true)',
                ),
                _buildHelpItem(
                  'SaleType',
                  'Tipo de venta (1=Normal, 2=Cuotas, etc.)',
                  'Opcional (default: 1)',
                ),
                _buildHelpItem(
                  'EmployeeId',
                  'Identificador del empleado que realiza la venta',
                  'Opcional (default: 1)',
                ),
                _buildHelpItem(
                  'TypeApp',
                  'Tipo de aplicación (0=POS, 1=E-Commerce, etc.)',
                  'Opcional (default: 0)',
                ),
                _buildHelpItem(
                  'RestrictedCards',
                  'Lista de tarjetas bloqueadas para esta transacción',
                  'Opcional',
                ),
                _buildHelpItem(
                  'AllowedCards',
                  'Lista de tarjetas permitidas para esta transacción',
                  'Opcional',
                ),
                _buildHelpItem(
                  'PlaceCardToPayTimeout',
                  'Tiempo en segundos para que el cliente coloque la tarjeta',
                  'Opcional (default: 20)',
                ),
                _buildHelpItem(
                  'PaymentResultTimeout',
                  'Tiempo en segundos para obtener el resultado del pago',
                  'Opcional (default: 2)',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ENTENDIDO'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHelpItem(String param, String description, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '• $param:',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: status.contains('Obligatorio') 
                      ? Colors.red.shade50 
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: status.contains('Obligatorio')
                        ? Colors.red.shade200
                        : Colors.green.shade200,
                  ),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    color: status.contains('Obligatorio')
                        ? Colors.red.shade800
                        : Colors.green.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Text(
              description,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}