import 'package:flutter_test/flutter_test.dart';
import 'package:lxbox/services/install_source.dart';
import 'package:lxbox/services/project_links.dart';

/// §390 — канал установки: маппинг installer → [InstallSource] и адрес
/// обновления. Чистые функции, без `MethodChannel` и без device.
void main() {
  group('installSourceFromInstaller', () {
    test('любой installer → github', () {
      expect(installSourceFromInstaller('com.android.vending'),
          InstallSource.github);
      expect(installSourceFromInstaller('org.fdroid.fdroid'),
          InstallSource.github);
      expect(installSourceFromInstaller('com.android.packageinstaller'),
          InstallSource.github);
      expect(installSourceFromInstaller('com.google.android.packageinstaller'),
          InstallSource.github);
      expect(installSourceFromInstaller('com.example.whatever'),
          InstallSource.github);
      expect(installSourceFromInstaller(null), InstallSource.github);
    });
  });

  group('installSourceFromDefine', () {
    test('валидные значения', () {
      expect(installSourceFromDefine('github'), InstallSource.github);
    });

    test('регистр и пробелы не важны', () {
      expect(installSourceFromDefine('GitHub'), InstallSource.github);
      expect(installSourceFromDefine('  github  '), InstallSource.github);
    });

    test('мусор → null (caller логирует и остаётся на дефолте)', () {
      expect(installSourceFromDefine('xyz'), isNull);
      expect(installSourceFromDefine('play'), isNull);
      expect(installSourceFromDefine('fdroid'), isNull);
      expect(installSourceFromDefine(''), isNull);
    });
  });

  group('updateUrl — куда вести за новой версией', () {
    test('github → страница релиза', () {
      expect(InstallSource.github.updateUrl('v2.18.0'),
          ProjectLinks.releaseTag('v2.18.0'));
      expect(InstallSource.github.updateUrlFallback, isNull);
    });

    test('тег подставляется у github', () {
      expect(InstallSource.github.updateUrl('v2.18.0'),
          isNot(InstallSource.github.updateUrl('v9.9.9')));
    });
  });

  group('pageUrl (§426 — источники в About всегда)', () {
    test('github → latest, без тега', () {
      expect(InstallSource.github.pageUrl, ProjectLinks.latestRelease);
      expect(InstallSource.github.pageUrl, isNot(contains('/tag/')));
    });
  });
}