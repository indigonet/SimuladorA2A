// features/simulator/sale/sale_controller.dart
import 'package:flutter/material.dart';
import '../../../core/models/sale_request.dart';
import 'sale_service.dart';

class SaleController extends ChangeNotifier {
  final SaleService _saleService = SaleService();
  
  SaleRequest _request = SaleRequest(
    amount: 1200,
    ticketNumber: '12345',
    restrictedCards: ['12345678', '12345679', '12345670'],
    allowedCards: ['87654321', '87654322', '87654323'],
  );
  
  bool _isLoading = false;
  Map<String, dynamic>? _lastResponse;
  String? _errorMessage;
  
  // Getters
  SaleRequest get request => _request;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get lastResponse => _lastResponse;
  String? get errorMessage => _errorMessage;
  
  // Actualizar campos - Versión SIN copyWith
  void updateAmount(double amount) {
    _request = SaleRequest(
      amount: amount,
      ticketNumber: _request.ticketNumber,
      printOnPos: _request.printOnPos,
      saleType: _request.saleType,
      employeeId: _request.employeeId,
      restrictedCards: _request.restrictedCards,
      allowedCards: _request.allowedCards,
      placeCardToPayTimeout: _request.placeCardToPayTimeout,
      paymentResultTimeout: _request.paymentResultTimeout,
    );
    notifyListeners();
  }
  
  void updateTicketNumber(String ticketNumber) {
    _request = SaleRequest(
      amount: _request.amount,
      ticketNumber: ticketNumber,
      printOnPos: _request.printOnPos,
      saleType: _request.saleType,
      employeeId: _request.employeeId,
      restrictedCards: _request.restrictedCards,
      allowedCards: _request.allowedCards,
      placeCardToPayTimeout: _request.placeCardToPayTimeout,
      paymentResultTimeout: _request.paymentResultTimeout,
    );
    notifyListeners();
  }
  
  void updatePrintOnPos(bool printOnPos) {
    _request = SaleRequest(
      amount: _request.amount,
      ticketNumber: _request.ticketNumber,
      printOnPos: printOnPos,
      saleType: _request.saleType,
      employeeId: _request.employeeId,
      restrictedCards: _request.restrictedCards,
      allowedCards: _request.allowedCards,
      placeCardToPayTimeout: _request.placeCardToPayTimeout,
      paymentResultTimeout: _request.paymentResultTimeout,
    );
    notifyListeners();
  }
  
  void updateSaleType(int saleType) {
    _request = SaleRequest(
      amount: _request.amount,
      ticketNumber: _request.ticketNumber,
      printOnPos: _request.printOnPos,
      saleType: saleType,
      employeeId: _request.employeeId,
      restrictedCards: _request.restrictedCards,
      allowedCards: _request.allowedCards,
      placeCardToPayTimeout: _request.placeCardToPayTimeout,
      paymentResultTimeout: _request.paymentResultTimeout,
    );
    notifyListeners();
  }
  
  void updateEmployeeId(int employeeId) {
    _request = SaleRequest(
      amount: _request.amount,
      ticketNumber: _request.ticketNumber,
      printOnPos: _request.printOnPos,
      saleType: _request.saleType,
      employeeId: employeeId,
      restrictedCards: _request.restrictedCards,
      allowedCards: _request.allowedCards,
      placeCardToPayTimeout: _request.placeCardToPayTimeout,
      paymentResultTimeout: _request.paymentResultTimeout,
    );
    notifyListeners();
  }
  
  void updateRestrictedCards(List<String> cards) {
    _request = SaleRequest(
      amount: _request.amount,
      ticketNumber: _request.ticketNumber,
      printOnPos: _request.printOnPos,
      saleType: _request.saleType,
      employeeId: _request.employeeId,
      restrictedCards: cards,
      allowedCards: _request.allowedCards,
      placeCardToPayTimeout: _request.placeCardToPayTimeout,
      paymentResultTimeout: _request.paymentResultTimeout,
    );
    notifyListeners();
  }
  
  void updateAllowedCards(List<String> cards) {
    _request = SaleRequest(
      amount: _request.amount,
      ticketNumber: _request.ticketNumber,
      printOnPos: _request.printOnPos,
      saleType: _request.saleType,
      employeeId: _request.employeeId,
      restrictedCards: _request.restrictedCards,
      allowedCards: cards,
      placeCardToPayTimeout: _request.placeCardToPayTimeout,
      paymentResultTimeout: _request.paymentResultTimeout,
    );
    notifyListeners();
  }
  
  void updateTimeouts({
    int? placeTimeout,
    int? paymentTimeout,
  }) {
    _request = SaleRequest(
      amount: _request.amount,
      ticketNumber: _request.ticketNumber,
      printOnPos: _request.printOnPos,
      saleType: _request.saleType,
      employeeId: _request.employeeId,
      restrictedCards: _request.restrictedCards,
      allowedCards: _request.allowedCards,
      placeCardToPayTimeout: 100,
      paymentResultTimeout: 100,
    );
    notifyListeners();
  }
  
  // Enviar venta
  Future<void> sendSale() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _lastResponse = await _saleService.sendSale(_request);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Limpiar estado
  void clear() {
    _lastResponse = null;
    _errorMessage = null;
    notifyListeners();
  }
  
  // Resetear a valores por defecto
  void reset() {
    _request = SaleRequest(
      amount: 1200,
      ticketNumber: '12345',
    );
    clear();
  }
}