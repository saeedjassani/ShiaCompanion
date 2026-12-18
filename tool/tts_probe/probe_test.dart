// The Android half of the probe in probe.dart, as an integration test.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:probe/probe.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'tts probe',
    (tester) => runProbe(),
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
