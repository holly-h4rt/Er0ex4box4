import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// §776 — лента раздаётся с GitHub (ветка main) по двум адресам:
/// `app/assets/nudges.json` (бандл и адрес новых версий) и
/// `app/assets/support.json` (адрес версий до переименования, в APK не
/// входит). Правка ленты — оба файла в одном коммите.
void main() {
  test('assets/support.json equals assets/nudges.json (both empty)', () {
    final source = File('assets/nudges.json').readAsStringSync();
    final served = File('assets/support.json').readAsStringSync();
    expect(served, source,
        reason: 'app/assets/support.json should match app/assets/nudges.json');
  });
}