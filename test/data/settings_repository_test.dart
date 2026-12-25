import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/data/database.dart';
import 'package:humanlens/data/settings_repository.dart';
import 'package:humanlens/domain/app_settings.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test('has defaults, stores changes and can return to the device', () async {
    final initial = await repository.watch().first;
    expect(initial.languageCode, isNull);
    expect(initial.textSize, TextSize.device);
    expect(initial.reduceMotion, isFalse);

    await repository.setLanguage('nl');
    await repository.setTextSize(TextSize.large);
    await repository.setReduceMotion(true);
    final changed = await repository.watch().first;
    expect(changed.languageCode, 'nl');
    expect(changed.textSize, TextSize.large);
    expect(changed.reduceMotion, isTrue);

    await repository.setLanguage(null);
    expect((await repository.watch().first).languageCode, isNull);
  });

  test('ignores values it does not know', () async {
    for (final key in ['language', 'textSize', 'reduceMotion']) {
      await db
          .into(db.settings)
          .insert(SettingsCompanion.insert(key: key, value: 'unknown'));
    }
    final settings = await repository.watch().first;
    expect(settings.languageCode, isNull);
    expect(settings.textSize, TextSize.device);
    expect(settings.reduceMotion, isFalse);
  });
}
