import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tracechain/main.dart';
import 'package:tracechain/services/traceability_engine.dart';
import 'package:tracechain/services/auth_service.dart';
import 'package:tracechain/services/demo_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('TraceChain main app smoke test', (WidgetTester tester) async {
    final engine = TraceabilityEngine();
    await DemoDataService.loadDemoScenario(engine);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: engine),
          ChangeNotifierProvider(create: (_) => AuthService()),
        ],
        child: const TraceChainApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify TRACECHAIN header is displayed on Dashboard
    expect(find.text('TRACECHAIN PROTOCOL'), findsOneWidget);
    expect(find.text('Active Batches'), findsOneWidget);
  });
}
