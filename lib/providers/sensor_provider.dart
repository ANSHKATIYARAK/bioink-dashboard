import 'dart:async';
import 'dart:collection';
import 'package:flutter/material.dart';
import '../models/sensor_data.dart';
import '../models/session.dart';
import '../repositories/sensor_repository.dart';

class SensorProvider with ChangeNotifier {
  final SensorRepository _repository = SensorRepository();
  
  String? _ipAddress;
  SensorData? _currentData;
  final List<SensorData> _history = [];
  bool _isPolling = false;
  String _connectionStatus = 'Disconnected';
  Timer? _pollingTimer;

  // SMA Smoothing Queues (5-point)
  final Queue<double> _tempQueue = Queue();
  final Queue<double> _pressQueue = Queue();
  final Queue<double> _volQueue = Queue();

  // Session Management
  Session? _activeSession;
  bool _isRecording = false;

  // Alert State
  bool _hasAlert = false;
  String _alertMessage = '';

  SensorData? get currentData => _currentData;
  List<SensorData> get history => _history;
  String get connectionStatus => _connectionStatus;
  bool get isPolling => _isPolling;
  bool get isRecording => _isRecording;
  bool get hasAlert => _hasAlert;
  String get alertMessage => _alertMessage;
  Session? get activeSession => _activeSession;
  bool get isDemoMode => _repository.isDemoMode;

  Future<void> connect(String ip) async {
    _ipAddress = ip;
    _repository.isDemoMode = false;
    _connectionStatus = 'Connecting...';
    notifyListeners();

    try {
      await _repository.getSensorData(ip, null);
      _connectionStatus = 'Connected';
      startPolling();
    } catch (e) {
      _connectionStatus = 'Connection Failed: ${e.toString()}';
    }
    notifyListeners();
  }

  void startDemo() {
    _ipAddress = null;
    _repository.isDemoMode = true;
    _connectionStatus = 'Demo Mode';
    startPolling();
    notifyListeners();
  }

  void startPolling() {
    if (_isPolling) return;
    _isPolling = true;
    _pollingTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      await _fetchLatest();
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _isPolling = false;
    notifyListeners();
  }

  Future<void> startSession(String name) async {
    _activeSession = Session(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      startTime: DateTime.now(),
    );
    _isRecording = true;
    notifyListeners();
  }

  Future<void> endSession() async {
    if (_activeSession == null) return;
    _activeSession!.endTime = DateTime.now();
    await _repository.saveSession(_activeSession!);
    _isRecording = false;
    _activeSession = null;
    notifyListeners();
  }

  Future<void> _fetchLatest() async {
    try {
      final String? sessionId = _isRecording ? _activeSession?.id : null;
      final rawData = await _repository.getSensorData(_ipAddress, sessionId);
      
      // Calculate SMA
      final smoothedData = _applySMA(rawData);

      // Stability check
      bool stable = true;
      if (_currentData != null) {
        final diff = (smoothedData.pressure - _currentData!.pressure).abs();
        if (diff > _currentData!.pressure * 0.3) {
          stable = false;
        }
      }

      // Threshold Alerts
      _checkAlerts(smoothedData);

      _currentData = smoothedData.copyWith(isStable: stable);
      _history.add(_currentData!);
      if (_history.length > 100) _history.removeAt(0);
      
      if (_isRecording && _activeSession != null) {
        _updateSessionStats(_currentData!);
      }
      
      if (!_repository.isDemoMode) _connectionStatus = 'Connected';
    } catch (e) {
      if (!_repository.isDemoMode) {
        _connectionStatus = 'Lost Connection';
        stopPolling();
      }
    }
    notifyListeners();
  }

  SensorData _applySMA(SensorData raw) {
    _updateQueue(_tempQueue, raw.temperature);
    _updateQueue(_pressQueue, raw.pressure);
    _updateQueue(_volQueue, raw.volume);

    return SensorData(
      temperature: _calculateAverage(_tempQueue),
      pressure: _calculateAverage(_pressQueue),
      volume: _calculateAverage(_volQueue),
      timestamp: raw.timestamp,
      isStable: raw.isStable,
    );
  }

  void _updateQueue(Queue<double> queue, double val) {
    queue.add(val);
    if (queue.length > 5) queue.removeFirst();
  }

  double _calculateAverage(Queue<double> queue) {
    if (queue.isEmpty) return 0.0;
    return queue.reduce((a, b) => a + b) / queue.length;
  }

  void _checkAlerts(SensorData data) {
    if (data.temperature > 37.0) {
      _hasAlert = true;
      _alertMessage = 'CRITICAL TEMP: ${data.temperature.toStringAsFixed(1)}°C';
    } else if (data.pressure > 140.0) {
      _hasAlert = true;
      _alertMessage = 'HIGH PRESSURE: ${data.pressure.toStringAsFixed(1)} kPa';
    } else if (data.volume < 1.0) {
      _hasAlert = true;
      _alertMessage = 'LOW VOLUME: REFILL REQUIRED';
    } else {
      _hasAlert = false;
      _alertMessage = '';
    }
  }

  void _updateSessionStats(SensorData data) {
    if (_activeSession == null) return;
    final count = _activeSession!.dataPointCount;
    _activeSession!.maxPressure = data.pressure > _activeSession!.maxPressure 
        ? data.pressure 
        : _activeSession!.maxPressure;
    _activeSession!.avgTemperature = 
        ((_activeSession!.avgTemperature * count) + data.temperature) / (count + 1);
    _activeSession!.dataPointCount++;
  }

  Future<String> exportSession(String sessionId) async {
    return await _repository.exportSession(sessionId);
  }

  List<Session> getSessions() => _repository.getSessions();

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}



