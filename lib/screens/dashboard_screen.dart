import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sensor_data.dart';
import '../providers/sensor_provider.dart';
import '../widgets/sensor_card.dart';
import '../widgets/charts_widget.dart';
import 'history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorProvider>(
      builder: (context, provider, _) {
        final data = provider.currentData;
        final hasAlert = provider.hasAlert;

        return Scaffold(
          backgroundColor: const Color(0xFF0A0E12),
          appBar: AppBar(
            backgroundColor: hasAlert ? Colors.red.withOpacity(0.3) : (provider.isDemoMode ? Colors.blue.withOpacity(0.1) : Colors.transparent),
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.isDemoMode ? 'SIMULATED TELEMETRY' : 'TELEMETRY DASHBOARD',
                  style: const TextStyle(letterSpacing: 2, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                if (hasAlert)
                  Text(
                    provider.alertMessage,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.history, color: Colors.teal),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
              ),
            ],
          ),
          body: data == null
              ? const Center(child: CircularProgressIndicator(color: Colors.teal))
              : Stack(
                  children: [
                    if (hasAlert) _buildAlertPulse(),
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (provider.isDemoMode) _buildDemoBanner(),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _buildStatusIndicator(provider.connectionStatus),
                              if (provider.isRecording) ...[
                                const SizedBox(width: 12),
                                _buildRecordingIndicator(provider.activeSession?.name ?? 'SESSION'),
                              ],
                              const Spacer(),
                              Text(
                                'STABILITY: ${data.isStable ? "OPTIMAL" : "CRITICAL"}',
                                style: TextStyle(
                                  color: data.isStable ? Colors.teal : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.1,
                            children: [
                              SensorCard(
                                label: 'TEMPERATURE',
                                value: data.temperature.toStringAsFixed(1),
                                unit: '°C',
                                baseColor: _getColor(data.temperature, 20, 35, 37),
                                icon: Icons.thermostat_rounded,
                              ),
                              SensorCard(
                                label: 'PRESSURE',
                                value: data.pressure.toStringAsFixed(1),
                                unit: 'kPa',
                                baseColor: _getColor(data.pressure, 0, 130, 140),
                                icon: Icons.compress_rounded,
                              ),
                              SensorCard(
                                label: 'VOLUME',
                                value: data.volume.toStringAsFixed(2),
                                unit: 'mL',
                                baseColor: data.volume < 1.0 ? Colors.red : Colors.teal,
                                icon: Icons.opacity_rounded,
                              ),
                              SensorCard(
                                label: 'FLOW STATUS',
                                value: data.isStable ? 'STABLE' : 'UNSTABLE',
                                unit: '',
                                baseColor: data.isStable ? Colors.teal : Colors.orange,
                                icon: Icons.speed_rounded,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildChartSection(provider.history, 'PRESSURE ANALYTICS', Colors.teal, (s) => s.pressure),
                          const SizedBox(height: 16),
                          _buildChartSection(provider.history, 'TEMPERATURE TRENDS', Colors.orange, (s) => s.temperature),
                          const SizedBox(height: 16),
                          _buildChartSection(provider.history, 'VOLUME DISPENSE', Colors.blue, (s) => s.volume),
                          const SizedBox(height: 80), // Space for FAB
                        ],
                      ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => provider.isRecording ? provider.endSession() : _showStartSessionDialog(context, provider),
            backgroundColor: provider.isRecording ? Colors.red : Colors.teal,
            icon: Icon(provider.isRecording ? Icons.stop : Icons.fiber_manual_record),
            label: Text(provider.isRecording ? 'STOP RECORDING' : 'START SESSION'),
          ),
        );
      },
    );
  }

  Widget _buildAlertPulse() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red.withOpacity(0.4), width: 3),
        ),
      ),
    );
  }

  Widget _buildDemoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue, size: 16),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'DEMO MODE: Synthetic telemetry is being generated for testing.',
              style: TextStyle(color: Colors.blue, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingIndicator(String name) {

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.red.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.fiber_manual_record, color: Colors.red, size: 10),
          const SizedBox(width: 6),
          Text(
            name.toUpperCase(),
            style: const TextStyle(color: Colors.red, fontSize: 9, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(List<SensorData> history, String title, Color color, double Function(SensorData) selector) {
    return SizedBox(
      height: 220,
      child: ChartsWidget(
        history: history,
        title: title,
        color: color,
        selector: selector,
      ),
    );
  }

  void _showStartSessionDialog(BuildContext context, SensorProvider provider) {
    final controller = TextEditingController(text: 'Session ${DateTime.now().hour}:${DateTime.now().minute}');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F26),
        title: const Text('New Recording Session', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Session Name',
            labelStyle: TextStyle(color: Colors.teal),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.teal)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () {
              provider.startSession(controller.text);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            child: const Text('START'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(String status) {
    bool connected = status == 'Connected';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: connected ? Colors.teal.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: connected ? Colors.teal : Colors.red),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: connected ? Colors.teal : Colors.red,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: connected ? Colors.teal : Colors.red,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getColor(double val, double low, double mid, double high) {
    if (val < low || val > high) return Colors.red;
    if (val > mid) return Colors.orange;
    return Colors.teal;
  }
}

