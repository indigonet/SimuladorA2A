import 'package:flutter/services.dart';

class GetnetService {
  static const platform = MethodChannel('app2app_channel');

  // Método genérico para enviar ventas con parámetros personalizados
  static Future<String?> sendSale({
    required double amount,
    required String ticketNumber,
    bool printOnPos = true,
    int saleType = 1,
    int employeeId = 1,
    int typeApp = 0,
    List<String>? restrictedCards,
    List<String>? allowedCards,
    int placeCardToPayTimeout = 20,
    int paymentResultTimeout = 2,
  }) async {
    try {
      // Preparar los parámetros
      Map<String, dynamic> params = {
        "Amount": amount,
        "TicketNumber": ticketNumber,
        "PrintOnPos": printOnPos,
        "SaleType": saleType,
        "EmployeeId": employeeId,
        "TypeApp": typeApp,
        "PlaceCardToPayTimeout": placeCardToPayTimeout,
        "PaymentResultTimeout": paymentResultTimeout,
      };

      // Agregar arrays si existen
      if (restrictedCards != null && restrictedCards.isNotEmpty) {
        params["RestrictedCards"] = restrictedCards;
      }
      
      if (allowedCards != null && allowedCards.isNotEmpty) {
        params["AllowedCards"] = allowedCards;
      }

      // Llamar al método nativo
      final String? result = await platform.invokeMethod('startSale', params);
      return result;
      
    } on PlatformException catch (e) {
      print("Error en sendSale: ${e.message}");
      return "ERROR: ${e.message}";
    } catch (e) {
      print("Error inesperado: $e");
      return "ERROR: $e";
    }
  }

  // Método específico para Venta Normal
  static Future<String?> sendNormalSale({
    required double amount,
    String ticketNumber = "12345",
    bool printOnPos = true,
  }) async {
    return await sendSale(
      amount: amount,
      ticketNumber: ticketNumber,
      printOnPos: printOnPos,
      saleType: 1,
      employeeId: 1,
    );
  }

  // Método específico para Venta con tarjetas permitidas
  static Future<String?> sendSaleWithAllowedCards({
    required double amount,
    required List<String> allowedCards,
    String ticketNumber = "12345",
  }) async {
    return await sendSale(
      amount: amount,
      ticketNumber: ticketNumber,
      allowedCards: allowedCards,
    );
  }

  // Método específico para Venta con tarjetas restringidas
  static Future<String?> sendSaleWithRestrictedCards({
    required double amount,
    required List<String> restrictedCards,
    String ticketNumber = "12345",
  }) async {
    return await sendSale(
      amount: amount,
      ticketNumber: ticketNumber,
      restrictedCards: restrictedCards,
    );
  }

  // Método para venta con timeout personalizado
  static Future<String?> sendSaleWithTimeout({
    required double amount,
    int placeCardToPayTimeout = 30,
    int paymentResultTimeout = 5,
    String ticketNumber = "12345",
  }) async {
    return await sendSale(
      amount: amount,
      ticketNumber: ticketNumber,
      placeCardToPayTimeout: placeCardToPayTimeout,
      paymentResultTimeout: paymentResultTimeout,
    );
  }
}