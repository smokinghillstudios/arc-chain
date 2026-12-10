import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('todas as línguas têm as mesmas chaves, sem texto vazio', () {
    Map<String, dynamic> read(File f) =>
        jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    Set<String> messages(Map<String, dynamic> arb) =>
        arb.keys.where((k) => !k.startsWith('@')).toSet();

    final template = read(File('lib/l10n/app_pt.arb'));
    final expected = messages(template);
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'))
        .toList();
    expect(files.length, 11);

    for (final f in files) {
      final arb = read(f);
      expect(messages(arb), expected, reason: f.path);
      for (final k in expected) {
        expect((arb[k] as String).trim(), isNotEmpty, reason: '${f.path}: $k');
      }
    }
  });
}
