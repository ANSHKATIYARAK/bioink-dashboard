import 'dart:convert';
import 'dart:math';

class SensorData {
  final double temperature;
  final double pressure;
  final double volume;
  final DateTime timestamp;
  final bool isStable;

  SensorData({
    required this.temperature,
    required this.pressure,
    required this.volume,
    required this.timestamp,
    this.isStable = true,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      temperature: (json['temperature'] ?? 0.0).toDouble(),
      pressure: (json['pressure'] ?? 0.0).toDouble(),
      volume: (json['volume'] ?? 0.0).toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        ((json['timestamp'] ?? 0) * 1000).toInt(),
      ),
    );
  }

  static SensorData generateSynthetic(double? prevVolume) {
    final random = Random();
    
    // Smooth temperature: 32 - 36 C
    final temp = 32.0 + random.nextDouble() * 4.0;
    
    // Base pressure: 110 - 130 kPa
    double press = 110.0 + random.nextDouble() * 20.0;
    
    // 5% chance of pressure spike (e.g., clogging simulation)
    if (random.nextDouble() < 0.05) {
      press = 145.0 + random.nextDouble() * 10.0;
    }

    // Volume gradually decreases from 5.0 mL
    double vol = prevVolume ?? 5.0;
    vol -= 0.01 + (random.nextDouble() * 0.01);
    if (vol < 0) vol = 0;

    return SensorData(
      temperature: temp,
      pressure: press,
      volume: vol,
      timestamp: DateTime.now(),
      isStable: true,
    );
  }

  SensorData copyWith({bool? isStable}) {
    return SensorData(
      temperature: temperature,
      pressure: pressure,
      volume: volume,
      timestamp: timestamp,
      isStable: isStable ?? this.isStable,
    );
  }

  String toCsvRow() {
    return '${timestamp.toIso8601String()},$temperature,$pressure,$volume,$isStable';
  }

  Map<String, dynamic> toJson() => {
        'temperature': temperature,
        'pressure': pressure,
        'volume': volume,
        'timestamp': timestamp.millisecondsSinceEpoch ~/ 1000,
      };
}

