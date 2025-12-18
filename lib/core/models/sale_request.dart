// core/models/sale_request.dart COMPLETO
import 'dart:convert';

class SaleRequest {
  final double amount;
  final String ticketNumber;
  final bool printOnPos;
  final int saleType;
  final int employeeId;
  final int typeApp;
  final List<String>? restrictedCards;
  final List<String>? allowedCards;
  final int placeCardToPayTimeout;
  final int paymentResultTimeout;

  SaleRequest({
    required this.amount,
    required this.ticketNumber,
    this.printOnPos = true,
    this.saleType = 1,
    this.employeeId = 1,
    this.typeApp = 0,
    this.restrictedCards,
    this.allowedCards,
    int? placeCardToPayTimeout,
    int? paymentResultTimeout,
  }) : placeCardToPayTimeout = placeCardToPayTimeout ?? 20,
       paymentResultTimeout = paymentResultTimeout ?? 2;

  void validate() {
    if (amount <= 0) {
      throw ArgumentError('El monto debe ser mayor a 0');
    }
    if (ticketNumber.isEmpty) {
      throw ArgumentError('El número de ticket es requerido');
    }
  }

  // Método principal: toMap()
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'Amount': amount,
      'TicketNumber': ticketNumber,
      'PrintOnPos': printOnPos,
      'SaleType': saleType,
      'EmployeeId': employeeId,
      'TypeApp': typeApp,
      'PlaceCardToPayTimeout': placeCardToPayTimeout,
      'PaymentResultTimeout': paymentResultTimeout,
    };

    if (restrictedCards != null && restrictedCards!.isNotEmpty) {
      map['RestrictedCards'] = restrictedCards;
    } else {
      map['RestrictedCards'] = [];
    }
    
    if (allowedCards != null && allowedCards!.isNotEmpty) {
      map['AllowedCards'] = allowedCards;
    } else {
      map['AllowedCards'] = [];
    }

    return map;
  }

  // Alias para toJson() si lo necesitas
  Map<String, dynamic> toJson() => toMap();

  // Método que genera JSON como Java
  String toJavaStyleJsonString() {
    final buffer = StringBuffer();
    buffer.write('{');
    
    buffer.write('"Amount":${amount.toInt()},');
    buffer.write('"TicketNumber":"$ticketNumber",');
    buffer.write('"PrintOnPos":$printOnPos,');
    buffer.write('"SaleType":$saleType,');
    buffer.write('"EmployeeId":$employeeId,');
    buffer.write('"TypeApp":$typeApp,');
    
    // RestrictedCards
    buffer.write('"RestrictedCards":[');
    if (restrictedCards != null && restrictedCards!.isNotEmpty) {
      for (int i = 0; i < restrictedCards!.length; i++) {
        buffer.write('"${restrictedCards![i]}"');
        if (i < restrictedCards!.length - 1) buffer.write(',');
      }
    }
    buffer.write('],');
    
    // AllowedCards
    buffer.write('"AllowedCards":[');
    if (allowedCards != null && allowedCards!.isNotEmpty) {
      for (int i = 0; i < allowedCards!.length; i++) {
        buffer.write('"${allowedCards![i]}"');
        if (i < allowedCards!.length - 1) buffer.write(',');
      }
    }
    buffer.write('],');
    
    buffer.write('"PlaceCardToPayTimeout":$placeCardToPayTimeout,');
    buffer.write('"PaymentResultTimeout":$paymentResultTimeout');
    
    buffer.write('}');
    
    return buffer.toString();
  }

  // Para debug
  String toFormattedJsonString() {
    final encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }

  bool matchesJavaExample() {
    final javaExample = '''
{"Amount":1200,"TicketNumber":"12345","PrintOnPos":true,"SaleType":1,"EmployeeId":1,"TypeApp":0,"RestrictedCards":["12345678","12345679","12345670"],"AllowedCards":["87654321","87654322","87654323"],"PlaceCardToPayTimeout":20,"PaymentResultTimeout":2}
'''.trim();
    
    return toJavaStyleJsonString() == javaExample;
  }

  @override
  String toString() {
    return 'SaleRequest(${toFormattedJsonString()})';
  }
}