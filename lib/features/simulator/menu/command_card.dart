// features/simulator/menu/command_card.dart - VERSIÓN CORREGIDA
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para HapticFeedback
import 'package:simulador_app2app/features/simulator/sale/sale_page.dart';
import '../../../core/constants/transaction_types.dart';

class CommandCard extends StatelessWidget {
  final TransactionCommand command;
  final bool isEnabled;
  
  const CommandCard({
    Key? key,
    required this.command,
    this.isEnabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isEnabled ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: isEnabled ? () {
          HapticFeedback.lightImpact();
          _navigateToCommand(context, command);
        } : null,
        onLongPress: isEnabled ? () => _showCommandInfo(context, command) : null,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                command.color.withOpacity(isEnabled ? 0.15 : 0.08),
                command.color.withOpacity(isEnabled ? 0.05 : 0.02),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Fondo decorativo
              Positioned(
                top: -10,
                right: -10,
                child: Opacity(
                  opacity: isEnabled ? 0.1 : 0.05,
                  child: Icon(
                    command.icon,
                    size: 80,
                    color: command.color,
                  ),
                ),
              ),
              
              // Indicador de estado (no disponible)
              if (!isEnabled) ...[
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.black.withOpacity(0.05),
                    ),
                  ),
                ),
              ],
              
              // Contenido principal
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icono
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: command.color.withOpacity(isEnabled ? 0.2 : 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        command.icon,
                        size: 28,
                        color: isEnabled ? command.color : command.color.withOpacity(0.6),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Nombre del comando
                    Text(
                      command.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isEnabled ? Colors.grey.shade800 : Colors.grey.shade500,
                        fontSize: 16,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Descripción
                    Text(
                      command.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isEnabled ? Colors.grey.shade600 : Colors.grey.shade400,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Badge de estado
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: command.color.withOpacity(isEnabled ? 0.1 : 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: command.color.withOpacity(isEnabled ? 0.3 : 0.1),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isEnabled ? Icons.arrow_forward : Icons.build_outlined,
                            size: 12,
                            color: isEnabled ? command.color : Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isEnabled ? 'EJECUTAR' : 'EN DESARROLLO',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isEnabled ? command.color : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Indicador de esquina
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isEnabled ? command.color : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              
              // Badge "Próximamente" para comandos deshabilitados
              if (!isEnabled) ...[
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 10,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'PRÓXIMAMENTE',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCommand(BuildContext context, TransactionCommand command) {
    // Solo navegar si está habilitado
    if (!isEnabled) {
      _showComingSoonDialog(context, command);
      return;
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          switch (command.id) {
            case 'sale':
              return const SalePage();
            case 'refund':
              // TODO: Implementar RefundPage
              break;
            case 'cancellation':
              // TODO: Implementar CancellationPage
              break;
            case 'pre_auth':
              // TODO: Implementar PreAuthorizationPage
              break;
            case 'close_pre_auth':
              // TODO: Implementar ClosePreAuthPage
              break;
            case 'reconciliation':
              // TODO: Implementar ReconciliationPage
              break;
            case 'close_batch':
              // TODO: Implementar CloseBatchPage
              break;
          }
          
          // Página temporal solo para comandos no implementados
          return _buildTemporaryPage(context, command);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          
          return SlideTransition(
            position: offsetAnimation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
    
    // Mostrar snackbar temporal
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Abriendo ${command.name.toLowerCase()}...'),
        duration: const Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  void _showComingSoonDialog(BuildContext context, TransactionCommand command) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(command.icon, color: Colors.orange),
              const SizedBox(width: 12),
              Text(command.name),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.build_circle,
                size: 60,
                color: Colors.orange,
              ),
              const SizedBox(height: 16),
              const Text(
                'Funcionalidad en Desarrollo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                '${command.name} estará disponible en la próxima actualización.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Próximamente podrás:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              ..._getCommandFeatures(command.id).map((feature) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.chevron_right, size: 16, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(child: Text(feature)),
                    ],
                  ),
                );
              }),
            ],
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

  List<String> _getCommandFeatures(String commandId) {
    switch (commandId) {
      case 'refund':
        return [
          'Realizar devoluciones totales o parciales',
          'Consultar historial de reembolsos',
          'Validar políticas de devolución',
        ];
      case 'cancellation':
        return [
          'Anular transacciones pendientes',
          'Reversar autorizaciones',
          'Gestionar cancelaciones masivas',
        ];
      case 'pre_auth':
        return [
          'Reservar fondos temporalmente',
          'Gestionar pre-autorizaciones',
          'Configurar montos límite',
        ];
      default:
        return ['Funciones específicas del comando'];
    }
  }

  Widget _buildTemporaryPage(BuildContext context, TransactionCommand command) {
    return Scaffold(
      appBar: AppBar(
        title: Text(command.name),
        backgroundColor: command.color,
      ),
      body: Container(
        color: Colors.grey.shade50,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                command.icon,
                size: 80,
                color: command.color.withOpacity(0.5),
              ),
              const SizedBox(height: 20),
              Text(
                command.name,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: command.color,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  command.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.build_circle,
                      size: 50,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'En Desarrollo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Esta funcionalidad estará disponible próximamente',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('VOLVER AL MENÚ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: command.color,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCommandInfo(BuildContext context, TransactionCommand command) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(command.icon, color: command.color),
              const SizedBox(width: 12),
              Text(command.name),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Estado del comando
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isEnabled 
                      ? Colors.green.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isEnabled ? Colors.green : Colors.orange,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isEnabled ? Icons.check_circle : Icons.schedule,
                        size: 16,
                        color: isEnabled ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isEnabled ? 'DISPONIBLE' : 'EN DESARROLLO',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isEnabled ? Colors.green : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Text(
                  command.description,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Información del Comando:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                _buildInfoItem('ID:', command.id),
                _buildInfoItem('Ruta:', command.route),
                _buildInfoItem('Color:', _colorToString(command.color)),
                const SizedBox(height: 20),
                const Text(
                  'Parámetros típicos:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                _buildParameterList(command.id),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CERRAR'),
            ),
            if (isEnabled) ...[
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _navigateToCommand(context, command);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: command.color,
                ),
                child: const Text('EJECUTAR COMANDO'),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.blueGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _colorToString(Color color) {
    return 'RGB(${color.red}, ${color.green}, ${color.blue})';
  }

  Widget _buildParameterList(String commandId) {
    final parameters = _getCommandParameters(commandId);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parameters.map((param) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.circle, size: 8),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  param,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  List<String> _getCommandParameters(String commandId) {
    switch (commandId) {
      case 'sale':
        return [
          'Amount - Monto de la transacción',
          'TicketNumber - Número de ticket único',
          'Currency - Moneda (opcional)',
          'Installments - Número de cuotas',
          'CardNumber - Número de tarjeta',
          'ExpiryDate - Fecha de expiración',
        ];
      case 'refund':
        return [
          'OriginalTransactionId - ID de transacción original',
          'Amount - Monto a reembolsar',
          'Reason - Motivo del reembolso',
        ];
      case 'cancellation':
        return [
          'TransactionId - ID de transacción a anular',
          'AuthorizationCode - Código de autorización',
          'Reason - Motivo de anulación',
        ];
      case 'pre_auth':
        return [
          'Amount - Monto a reservar',
          'ExpiryDays - Días de validez',
          'CardToken - Token de tarjeta',
        ];
      case 'close_pre_auth':
        return [
          'PreAuthId - ID de pre-autorización',
          'FinalAmount - Monto final',
          'TransactionType - Tipo de cierre',
        ];
      case 'reconciliation':
        return [
          'BatchNumber - Número de lote',
          'ReportType - Tipo de reporte',
          'ForceClose - Forzar cierre',
        ];
      case 'close_batch':
        return [
          'TerminalId - ID de terminal',
          'MerchantId - ID de comercio',
          'BatchDate - Fecha del lote',
        ];
      default:
        return ['Parámetros específicos del comando'];
    }
  }
}