import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_log.dart';
import '../vpn/platform_channels.dart';
import 'project_links.dart';

/// §390 — откуда установлено приложение. Единственный канал — GitHub Releases.
/// APK с GitHub не встанет поверх стор-сборок («signatures do not match»).
///
/// Резолв гибридный: build-time `--dart-define` первичен (в момент сборки мы
/// точно знаем адресата артефакта), рантайм-детект по installer'у — фолбэк для
/// локальных и dev-сборок, где define не задан.
enum InstallSource { github }

/// Резолвер канала. [init] зовётся один раз в `main()` перед `runApp` (паттерн
/// [VersionInfo]) — после этого [current] синхронно доступен из любого места.
class InstallSourceResolver {
  InstallSourceResolver._();

  static const _channel = MethodChannel(PlatformChannels.utils);

  /// Значение из `--dart-define=LXBOX_DISTRIBUTION=github`.
  ///
  /// Это НЕ откат §065/§066: там убирались *версионные* маркеры — версия
  /// переехала в pubspec, у факта появился единственный источник истины.
  /// Канал доставки в pubspec выразить нельзя.
  static const _define = String.fromEnvironment('LXBOX_DISTRIBUTION');

  static InstallSource _current = InstallSource.github;
  static bool _initialized = false;

  /// Канал установки. До [init] — дефолт `github`.
  static InstallSource get current => _current;

  /// Idempotent — повторный вызов no-op.
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    if (_define.isNotEmpty) {
      final parsed = installSourceFromDefine(_define);
      if (parsed != null) {
        _current = parsed;
        return;
      }
      AppLog.I.warning(
          'InstallSource: unknown LXBOX_DISTRIBUTION="$_define" — using github');
      return;
    }
    String? installer;
    try {
      installer = await _channel.invokeMethod<String>('installSource');
    } catch (e) {
      // Не Android / канал недоступен (тесты) — остаёмся на дефолте.
      AppLog.I.warning('InstallSource: native lookup failed ($e) — using github');
      return;
    }
    _current = installSourceFromInstaller(installer);
    AppLog.I.info(
        'InstallSource: installer=${installer ?? '<null>'} → ${_current.name}');
  }

  /// Тестовый сеттер — прод-код резолвит только через [init].
  @visibleForTesting
  static void setForTest(InstallSource source) {
    _current = source;
    _initialized = true;
  }

  @visibleForTesting
  static void resetForTest() {
    _current = InstallSource.github;
    _initialized = false;
  }
}

/// Парсит значение `--dart-define`. `null` — значение не распознано (caller
/// логирует и остаётся на дефолте).
InstallSource? installSourceFromDefine(String raw) {
  switch (raw.trim().toLowerCase()) {
    case 'github':
      return InstallSource.github;
    default:
      return null;
  }
}

/// Маппинг package name установщика → канал. Вынесен чистой функцией: вся
/// таблица тестируется без `MethodChannel` и без device.
///
/// Дефолт для всего неизвестного — [InstallSource.github] (sideload). Он же
/// для `null`: установка из файлового менеджера или `adb install` installer'а
/// не проставляет.
InstallSource installSourceFromInstaller(String? pkg) {
  return InstallSource.github;
}

extension InstallSourceX on InstallSource {
  /// Человекочитаемое имя канала — About + дамп версии (§378).
  String get label => 'GitHub';

  /// Куда вести пользователя за новой версией.
  String updateUrl(String tag) => ProjectLinks.releaseTag(tag);

  /// Https-форма для каналов, где основной URL — custom scheme. `null` если
  /// фолбэк не нужен.
  String? get updateUrlFallback => null;

  /// §426 — страница канала БЕЗ привязки к релизу: About показывает оба
  /// источника всегда, а не только когда чекер нашёл новую версию.
  String get pageUrl => ProjectLinks.latestRelease;
}