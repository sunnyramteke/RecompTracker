import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no Color(0x / Colors. outside lib/ui/theme/', () {
    final re = RegExp(r'Color\(0x|\bColors\.');
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final p = f.path.replaceAll(r'\', '/');
      if (p.startsWith('lib/ui/theme/')) continue;
      if (re.hasMatch(f.readAsStringSync())) bad.add(p);
    }
    expect(bad, isEmpty);
  });
}
