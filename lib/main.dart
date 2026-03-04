import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/sensor_provider.dart';
import 'services/logging_service.dart';
import 'screens/connect_screen.dart';
import 'core/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize persistence layer
  final loggingService = LoggingService();
  await loggingService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SensorProvider()),
        Provider.value(value: loggingService),
      ],
      child: const BioinkApp(),
    ),
  );
}

class BioinkApp extends StatelessWidget {
  const BioinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bioink Smart Cartridge',
      theme: AppTheme.darkTheme,
      home: const ConnectScreen(),
    );
  }
}
