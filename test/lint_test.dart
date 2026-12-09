import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Files not yet migrated to AppColors; US-62 empties this list.
const _allow = {'lib/features/today/today_screen.dart'};

void main() {
  test('no Color(0x / Colors. outside lib/ui/theme/', () {
    final re = RegExp(r'Color\(0x|\bColors\.');
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final p = f.path.replaceAll(r'\', '/');
      if (p.startsWith('lib/ui/theme/') || _allow.contains(p)) continue;
      if (re.hasMatch(f.readAsStringSync())) bad.add(p);
    }
    expect(bad, isEmpty);
  });
}
