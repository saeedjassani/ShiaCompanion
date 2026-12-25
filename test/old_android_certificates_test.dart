import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/utils/old_android_certificates.dart';

void main() {
  test('the bundled root is a certificate Dart accepts', () {
    expect(
      () =>
          SecurityContext(withTrustedRoots: false)
              .setTrustedCertificatesBytes(ascii.encode(isrgRootX1)),
      returnsNormally,
    );
  });

  test('does nothing off Android', () {
    expect(trustMissingRootCertificates, returnsNormally);
  });
}
