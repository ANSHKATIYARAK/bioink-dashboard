import 'dart:convert';

class Session {
  final String id;
  final String name;
  final DateTime startTime;
  DateTime? endTime;
  double avgTemperature;
  double maxPressure;
  int dataPointCount;

  Session({
    required this.id,
    required this.name,
    required this.startTime,
    this.endTime,
    this.avgTemperature = 0.0,
    this.maxPressure = 0.0,
    this.dataPointCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startTime': startTime.millisecondsSinceEpoch,
        'endTime': endTime?.millisecondsSinceEpoch,
        'avgTemperature': avgTemperature,
        'maxPressure': maxPressure,
        'dataPointCount': dataPointCount,
      };

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'],
      name: json['name'],
      startTime: DateTime.fromMillisecondsSinceEpoch(json['startTime']),
      endTime: json['endTime'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['endTime']) 
          : null,
      avgTemperature: (json['avgTemperature'] ?? 0.0).toDouble(),
      maxPressure: (json['maxPressure'] ?? 0.0).toDouble(),
      dataPointCount: json['dataPointCount'] ?? 0,
    );
  }
}
