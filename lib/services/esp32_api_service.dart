import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sensor_data.dart';

class Esp32ApiService {
  static const int timeoutSeconds = 3;

  Future<SensorData> fetchSensorData(String ip) async {
    final url = Uri.parse('http://$ip/sensors');
    
    try {
      final response = await http.get(url).timeout(const Duration(seconds: timeoutSeconds));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return SensorData.fromJson(data);
      } else {
        throw Exception('Failed to load sensor data: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
