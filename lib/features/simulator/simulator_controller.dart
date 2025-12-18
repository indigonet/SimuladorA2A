import 'simulator_service.dart';

class SimulatorController {
  final SimulatorService _service = SimulatorService();

  Future<String> executeSimulation() {
    return _service.startSale();
  }
}
