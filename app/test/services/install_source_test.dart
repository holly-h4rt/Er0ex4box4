import 'package:flutter_test/flutter_test.dart';
import 'package:lxbox/services/install_source.dart';
import 'package:lxbox/services/project_links.dart';

/// §390 — канал установки: маппинг installer → [InstallSource] и адрес
/// обновления. Чистые функции, без `MethodChannel` и без device.
void main() {
  group('installSourceFromInstaller', () {
    test('Google Play installer → play', () {
      expect(installSourceFromInstaller('com.android.vending'),
          InstallSource.play);
    });

    test('null (файловый менеджер / adb install) → github', () {
      expect(installSourceFromInstaller(null), InstallSource.github);
    });

    test('системный installer → github', () {
      expect(installSourceFromInstaller('com.android.packageinstaller'),
          InstallSource.github);
      expect(installSourceFromInstaller('com.google.android.packageinstaller'),
          InstallSource.github);
    });

    test('неизвестный пакет → github (дефолт)', () {
      expect(installSourceFromInstaller('com.example.whatever'),
          InstallSource.github);
    });

    test('Obtainium ставит APK с GitHub → github', () {
      // Ключевой кейс: «сторонний стор», но подпись наша и обновление
      // нужно именно с GitHub.
      expect(installSourceFromInstaller('dev.imranr.obtainium'),
          InstallSource.github);
    });
  });

  group('installSourceFromDefine', () {
    test('валидные значения', () {
      expect(installSourceFromDefine('github'), InstallSource.github);
      expect(installSourceFromDefine('play'), InstallSource.play);
    });

    test('регистр и пробелы не важны', () {
      expect(installSourceFromDefine('Play'), InstallSource.play);
    });

    test('мусор → null (caller логирует и остаётся на дефолте)', () {
      expect(installSourceFromDefine('xyz'), isNull);
      expect(installSourceFromDefine(''), isNull);
    });
  });

  group('updateUrl — куда вести за новой версией', () {
    test('github → страница релиза', () {
      expect(InstallSource.github.updateUrl('v2.18.0'),
          ProjectLinks.releaseTag('v2.18.0'));
      expect(InstallSource.github.updateUrlFallback, isNull);
    });

    test('play → страница приложения', () {
      expect(InstallSource.play.updateUrl('v2.18.0'), ProjectLinks.playPage);
      expect(InstallSource.play.updateUrlFallback, ProjectLinks.playPageWeb);
    });

    test('тег подставляется только у github (у сторов — страница приложения)',
        () {
      expect(InstallSource.play.updateUrl('v2.18.0'),
          InstallSource.play.updateUrl('v9.9.9'));
      expect(InstallSource.github.updateUrl('v2.18.0'),
          isNot(InstallSource.github.updateUrl('v9.9.9')));
    });
  });

  group('pageUrl (§426 — источники в About всегда)', () {
    test('github → latest, без тега', () {
      expect(InstallSource.github.pageUrl, ProjectLinks.latestRelease);
      expect(InstallSource.github.pageUrl, isNot(contains('/tag/')));
    });

    test('play → страница приложения', () {
      expect(InstallSource.play.pageUrl, ProjectLinks.playPageWeb);
    });
  });
}