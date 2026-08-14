import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/traceability_engine.dart';
import 'services/auth_service.dart';
import 'services/demo_data_service.dart';
import 'theme/app_theme.dart';
import 'screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final engine = TraceabilityEngine();
  await engine.initialize();

  // If app is started fresh with zero batches, seed the Kopargaon Farm demo scenario automatically!
  if (engine.batches.isEmpty) {
    await DemoDataService.loadDemoScenario(engine);
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: engine),
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: const TraceChainApp(),
    ),
  );
}

class TraceChainApp extends StatelessWidget {
  const TraceChainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TraceChain — Digital Food Traceability System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigationScreen(),
    );
  }
}
