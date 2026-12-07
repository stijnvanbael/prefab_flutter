import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Widget tests find icons by `IconData` and do not notice a missing icon font,
/// so this guards the pubspec setting that bundles it (PF-80).
void main() {
  test('pubspec bundles the Material icon font', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      RegExp(r'^flutter:\s*(#.*)?\n(\s+#.*\n|\s*\n)*\s+uses-material-design:\s*true\s*$',
              multiLine: true)
          .hasMatch(pubspec),
      isTrue,
      reason: 'pubspec.yaml needs "flutter:\\n  uses-material-design: true"; '
          'without it every icon renders as an empty box.',
    );
  });
}
