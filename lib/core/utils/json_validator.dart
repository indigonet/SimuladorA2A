// core/utils/json_validator.dart
import 'dart:convert';

class JsonValidator {
  // Comparar dos JSONs (ignorando espacios y orden)
  static bool compareJson(String json1, String json2) {
    try {
      final obj1 = jsonDecode(json1);
      final obj2 = jsonDecode(json2);
      return _deepEquals(obj1, obj2);
    } catch (e) {
      return false;
    }
  }

  static bool _deepEquals(dynamic a, dynamic b) {
    if (a == b) return true;
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final key in a.keys) {
        if (!b.containsKey(key) || !_deepEquals(a[key], b[key])) {
          return false;
        }
      }
      return true;
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (int i = 0; i < a.length; i++) {
        if (!_deepEquals(a[i], b[i])) return false;
      }
      return true;
    }
    return false;
  }

  // Validar formato exacto de JSON para Getnet
  static ValidationResult validateGetnetJson(String jsonString) {
    final errors = <String>[];
    final warnings = <String>[];
    
    try {
      final parsed = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // Campos requeridos
      final requiredFields = ['Amount', 'TicketNumber', 'PrintOnPos', 'SaleType'];
      for (final field in requiredFields) {
        if (!parsed.containsKey(field)) {
          errors.add('Campo requerido faltante: $field');
        }
      }
      
      // Tipos de datos
      if (parsed.containsKey('Amount') && parsed['Amount'] is! num) {
        errors.add('Amount debe ser número');
      }
      
      if (parsed.containsKey('TicketNumber') && parsed['TicketNumber'] is! String) {
        errors.add('TicketNumber debe ser string');
      }
      
      if (parsed.containsKey('PrintOnPos') && parsed['PrintOnPos'] is! bool) {
        errors.add('PrintOnPos debe ser boolean');
      }
      
      // Arrays opcionales
      if (parsed.containsKey('RestrictedCards') && parsed['RestrictedCards'] != null) {
        if (parsed['RestrictedCards'] is! List) {
          errors.add('RestrictedCards debe ser array');
        }
      }
      
      if (parsed.containsKey('AllowedCards') && parsed['AllowedCards'] != null) {
        if (parsed['AllowedCards'] is! List) {
          errors.add('AllowedCards debe ser array');
        }
      }
      
      // Advertencias
      if (!parsed.containsKey('PlaceCardToPayTimeout')) {
        warnings.add('PlaceCardToPayTimeout no está presente (usará default)');
      }
      
      if (!parsed.containsKey('PaymentResultTimeout')) {
        warnings.add('PaymentResultTimeout no está presente (usará default)');
      }
      
      return ValidationResult(
        isValid: errors.isEmpty,
        errors: errors,
        warnings: warnings,
        parsedJson: parsed,
      );
      
    } catch (e) {
      return ValidationResult(
        isValid: false,
        errors: ['JSON inválido: $e'],
        warnings: [],
        parsedJson: null,
      );
    }
  }
  
  // Generar JSON de ejemplo (como el de Java)
  static String getExampleJson() {
    return '''
    {
      "Amount": 1200,
      "TicketNumber": "12345",
      "PrintOnPos": true,
      "SaleType": 1,
      "EmployeeId": 1,
      "TypeApp": 0,
      "RestrictedCards": ["12345678", "12345679", "12345670"],
      "AllowedCards": ["87654321", "87654322", "87654323"],
      "PlaceCardToPayTimeout": 20,
      "PaymentResultTimeout": 2
    }
    ''';
  }
}

class ValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;
  final Map<String, dynamic>? parsedJson;
  
  ValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
    this.parsedJson,
  });
  
  @override
  String toString() {
    return 'ValidationResult(\n'
           '  isValid: $isValid,\n'
           '  errors: $errors,\n'
           '  warnings: $warnings\n'
           ')';
  }
}