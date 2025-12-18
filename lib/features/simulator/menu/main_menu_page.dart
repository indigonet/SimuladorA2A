// features/simulator/menu/main_menu_page.dart - SIMPLIFICADO
import 'package:flutter/material.dart';
import 'package:simulador_app2app/features/simulator/menu/command_card.dart';
import '../../../core/constants/transaction_types.dart';

class MainMenuPage extends StatelessWidget {
  const MainMenuPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulador App2App'),
        centerTitle: true,
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final availableCommands = TransactionCommands.availableCommands;
    final unavailableCommands = TransactionCommands.unavailableCommands;
    
    return SingleChildScrollView(  // ⬅️ AÑADE ESTO para evitar overflow
      child: Column(
        children: [
          
          // Comandos disponibles
          if (availableCommands.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Comandos Disponibles',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildCommandsGrid(availableCommands),
          ],
          
          // Comandos no disponibles
          if (unavailableCommands.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Comandos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildCommandsGrid(unavailableCommands),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }


  Widget _buildCommandsGrid(List<TransactionCommand> commands) {
    return GridView.builder(
      shrinkWrap: true,  // ⬅️ IMPORTANTE: para usar dentro de SingleChildScrollView
      physics: const NeverScrollableScrollPhysics(),  // ⬅️ Evita conflicto de scroll
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.9,
      ),
      itemCount: commands.length,
      itemBuilder: (context, index) {
        return CommandCard(command: commands[index]);
      },
    );
  }
}