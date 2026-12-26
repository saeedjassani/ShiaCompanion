import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Nothing breaks when a build ships without its crash symbols; reports just
/// turn unreadable. It happened when uploads moved to GitHub Actions.
void main() {
  final workflow =
      File('.github/workflows/internal-testing.yml').readAsStringSync();

  for (final (platform, upload, script) in [
    (
      'Android',
      '--bundle build/app/outputs/bundle/release/app-release.aab',
      'android/scripts/upload_crashlytics_mapping_with_retry.sh',
    ),
    (
      'iOS',
      'app-store-connect publish',
      'ios/scripts/upload_dsyms_to_crashlytics.sh',
    ),
  ]) {
    test('$platform uploads send their symbols to Crashlytics', () {
      final uploaded = workflow.indexOf(upload);
      expect(uploaded, isNonNegative);
      expect(workflow.indexOf('run: $script'), greaterThan(uploaded));
      // Git keeps the executable bit; the workflow runs the script directly.
      expect(File(script).statSync().modeString(), startsWith('rwx'));
    });
  }

  test('release builds carry a mapping ID', () {
    // False compiles in a blank ID, which no mapping can be matched to.
    expect(
      File('android/app/build.gradle').readAsStringSync(),
      contains('mappingFileUploadEnabled true'),
    );
  });
}
