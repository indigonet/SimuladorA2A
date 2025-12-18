// core/constants/transaction_types.dart - VERSIÓN CORREGIDA
import 'package:flutter/material.dart';

class TransactionCommand {
  final String id;
  final String name;
  final IconData icon;
  final String description;
  final Color color;
  final String route;
  final bool available;
  
  const TransactionCommand({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.color,
    required this.route,
    this.available = true,
  });
}

class TransactionCommands {
  // Lista completa de comandos
  static const List<TransactionCommand> all = [
    venta,
    anulacion,
    cierre,
    detalleVentas,
    devolucion,
    duplicados,
    servicioImpresion,
  ];

  // Venta
  static const venta = TransactionCommand(
    id: 'sale',
    name: 'Venta',
    icon: Icons.payment,
    description: 'Procesar pago con tarjeta',
    color: Color(0xFF4CAF50),
    route: '/sale',
    available: true,  // ¡Disponible!
  );

  // Anulación
  static const anulacion = TransactionCommand(
    id: 'cancellation',
    name: 'Anulación',
    icon: Icons.cancel,
    description: 'Anular transacción pendiente',
    color: Color(0xFFF44336),
    route: '/cancellation',
    available: false,
  );

  // Cierre
  static const cierre = TransactionCommand(
    id: 'close_batch',
    name: 'Cierre',
    icon: Icons.lock,
    description: 'Cerrar sesión del TPV',
    color: Color(0xFF607D8B),
    route: '/close_batch',
    available: false,
  );

  // Detalle de Ventas
  static const detalleVentas = TransactionCommand(
    id: 'reconciliation',
    name: 'Detalle Ventas',
    icon: Icons.list_alt,
    description: 'Obtener detalle de transacciones',
    color: Color(0xFF9C27B0),
    route: '/reconciliation',
    available: false,
  );

  // Devolución
  static const devolucion = TransactionCommand(
    id: 'refund',
    name: 'Devolución',
    icon: Icons.refresh,
    description: 'Reembolsar transacción existente',
    color: Color(0xFFFF9800),
    route: '/refund',
    available: false,
  );

  // Duplicados
  static const duplicados = TransactionCommand(
    id: 'close_pre_auth',
    name: 'Duplicados',
    icon: Icons.content_copy,
    description: 'Generar duplicado de comprobante',
    color: Color(0xFF795548),
    route: '/close_pre_auth',
    available: false,
  );

  // Servicio de Impresión
  static const servicioImpresion = TransactionCommand(
    id: 'pre_auth',
    name: 'Servicio Impresión',
    icon: Icons.print,
    description: 'Enviar texto a imprimir en POS',
    color: Color(0xFF009688),
    route: '/pre_auth',
    available: false,
  );

  // Métodos auxiliares
  static TransactionCommand? findById(String id) {
    try {
      return all.firstWhere((command) => command.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<TransactionCommand> get availableCommands {
    return all.where((command) => command.available).toList();
  }

  static List<TransactionCommand> get unavailableCommands {
    return all.where((command) => !command.available).toList();
  }

  // Obtener comandos por categoría
  static Map<String, List<TransactionCommand>> get categorizedCommands {
    return {
      'Principales': [venta, anulacion],
      'Administrativos': [cierre, detalleVentas],
      'Operaciones': [devolucion, duplicados, servicioImpresion],
    };
  }
}

// Clase para tipos de venta específicos
class SaleTypes {
  static const Map<int, String> types = {
    1: 'Venta Normal',
    2: 'Venta en Cuotas',
    3: 'Venta Prepago',
    4: 'Venta Diferida',
    5: 'Venta con Propina',
  };

  static String getTypeName(int type) {
    return types[type] ?? 'Desconocido';
  }
}

// Clase para tipos de aplicación
class AppTypes {
  static const Map<int, String> types = {
    0: 'POS Estándar',
    1: 'E-Commerce',
    2: 'Móvil',
    3: 'Autoservicio',
  };

  static String getTypeName(int type) {
    return types[type] ?? 'Desconocido';
  }
}

// Códigos de error comunes
class ErrorCodes {
  static const Map<int, String> codes = {
    0: 'Éxito',
    1: 'Error de conexión',
    2: 'Timeout',
    3: 'Tarjeta rechazada',
    4: 'Fondos insuficientes',
    5: 'Transacción cancelada',
    6: 'Error en terminal',
    7: 'Error de comunicación',
    8: 'Transacción duplicada',
    9: 'Error de autenticación',
    10: 'Error de configuración',
  };

  static String getErrorMessage(int code) {
    return codes[code] ?? 'Error desconocido';
  }
}

// Estados de transacción
class TransactionStatus {
  static const Map<String, String> statuses = {
    'pending': 'Pendiente',
    'approved': 'Aprobada',
    'declined': 'Rechazada',
    'cancelled': 'Cancelada',
    'refunded': 'Reembolsada',
    'error': 'Error',
    'timeout': 'Timeout',
    'processing': 'Procesando',
  };

  static String getStatusName(String status) {
    return statuses[status] ?? 'Desconocido';
  }

  static Color getStatusColor(String status) {
    final colors = {
      'pending': Colors.orange,
      'approved': Colors.green,
      'declined': Colors.red,
      'cancelled': Colors.grey,
      'refunded': Colors.blue,
      'error': Colors.red,
      'timeout': Colors.amber,
      'processing': Colors.blue,
    };
    return colors[status] ?? Colors.grey;
  }
}