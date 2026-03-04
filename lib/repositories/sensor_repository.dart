import '../models/sensor_data.dart';
import '../models/session.dart';
import '../services/esp32_api_service.dart';
import '../services/logging_service.dart';

class SensorRepository {
  final Esp32ApiService _api = Esp32ApiService();
  final LoggingService _logging = LoggingService();

  bool _isDemoMode = false;
  double _lastVolume = 5.0;

  bool get isDemoMode => _isDemoMode;
  set isDemoMode(bool value) {
    _isDemoMode = value;
    if (value) _lastVolume = 5.0; // Reset volume for new demo
  }

  Future<SensorData> getSensorData(String? ip, String? sessionId) async {
    SensorData data;

    if (_isDemoMode || ip == null) {
      data = SensorData.generateSynthetic(_lastVolume);
      _lastVolume = data.volume;
    } else {
      data = await _api.fetchSensorData(ip);
      _lastVolume = data.volume;
    }

    await _logging.logData(data, sessionId);
    return data;
  }

  Future<void> saveSession(Session session) => _logging.saveSession(session);
  List<Session> getSessions() => _logging.getSessions();
  Future<String> exportSession(String sessionId) async {
    final logs = _logging.getLogs(sessionId: sessionId);
    return await _logging.exportToCsv(logs);
  }
}

