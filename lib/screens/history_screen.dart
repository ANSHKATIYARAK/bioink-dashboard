import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('SESSION HISTORY', style: TextStyle(letterSpacing: 2, fontSize: 16)),
      ),
      body: Consumer<SensorProvider>(
        builder: (context, provider, _) {
          final sessions = provider.getSessions();

          if (sessions.isEmpty) {
            return const Center(
              child: Text(
                'NO SESSIONS RECORDED',
                style: TextStyle(color: Colors.white38, letterSpacing: 1),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              return Card(
                color: Colors.white.withOpacity(0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  title: Text(
                    session.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${session.startTime.toString().split('.')[0]} • ${session.dataPointCount} pts',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${session.avgTemperature.toStringAsFixed(1)}°C',
                            style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${session.maxPressure.toStringAsFixed(1)} kPa',
                            style: const TextStyle(color: Colors.orange, fontSize: 10),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.download, color: Colors.teal),
                        onPressed: () async {
                          final path = await provider.exportSession(session.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Session Exported: $path')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
