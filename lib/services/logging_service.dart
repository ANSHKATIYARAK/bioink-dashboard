import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/sensor_data.dart';
import '../models/session.dart';

class LoggingService {
  static const String logBoxName = 'sensor_logs';
  static const String sessionBoxName = 'sessions';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(logBoxName);
    await Hive.openBox(sessionBoxName);
  }

  Future<void> logData(SensorData data, String? sessionId) async {
    final box = Hive.box(logBoxName);
    final json = data.toJson();
    if (sessionId != null) {
      json['sessionId'] = sessionId;
    }
    await box.add(json);
  }

  List<SensorData> getLogs({String? sessionId}) {
    final box = Hive.box(logBoxName);
    var logs = box.values.map((json) => SensorData.fromJson(Map<String, dynamic>.from(json)));
    
    if (sessionId != null) {
      logs = logs.where((l) {
        final json = box.getAt(box.values.toList().indexOf(l)) as Map;
        return json['sessionId'] == sessionId;
      });
    }
    
    return logs.toList();
  }

  Future<void> saveSession(Session session) async {
    final box = Hive.box(sessionBoxName);
    await box.put(session.id, session.toJson());
  }

  List<Session> getSessions() {
    final box = Hive.box(sessionBoxName);
    return box.values
        .map((json) => Session.fromJson(Map<String, dynamic>.from(json)))
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  Future<String> exportToCsv(List<SensorData> logs) async {
    if (logs.isEmpty) return 'No data to export';

    final directory = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    final path = '${directory.path}/bioink_session_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);

    String csvContent = 'Timestamp,Temperature,Pressure,Volume,Stability\n';
    for (var log in logs) {
      csvContent += '${log.toCsvRow()}\n';
    }

    await file.writeAsString(csvContent);
    return path;
  }

  Future<void> clearAll() async {
    await Hive.box(logBoxName).clear();
    await Hive.box(sessionBoxName).clear();
  }
}

