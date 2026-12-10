import 'package:arc_chain/controller/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('resetAll apaga progresso em memória e salvo', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    p.best[1] = 3;
    p.checkpoints.add(1);
    p.unlockedTrophies.add('stars_10');
    p.consecutiveDays = 4;
    await p.save();
    await p.saveCheckpoints();
    await p.saveUnlockedTrophies();
    await p.saveSoundEnabled(false);

    await p.resetAll();

    expect(p.best, isEmpty);
    expect(p.checkpoints, isEmpty);
    expect(p.unlockedTrophies, isEmpty);
    expect(p.consecutiveDays, 0);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);

    // Recarregar depois do reset não traz nada de volta.
    await p.load();
    expect(p.best, isEmpty);
    expect(await p.loadSoundEnabled(), isTrue);
  });
}
