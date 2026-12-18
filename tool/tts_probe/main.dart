// The iOS half of the probe in probe.dart: runs on launch, with no test
// harness to attach. Its TTSPROBE lines are read from the Simulator's log.

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:probe/probe.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SizedBox.shrink());
  final docs = await getApplicationDocumentsDirectory();
  probeLogFile = File('${docs.path}/probe.jsonl')..writeAsStringSync('');
  try {
    await runProbe();
  } catch (e, stack) {
    report('crash', {'error': '$e', 'stack': '$stack'});
  }
}
