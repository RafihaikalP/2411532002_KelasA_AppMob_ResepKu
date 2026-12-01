import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test(
    'default settings use list, light theme, and newest favorites',
    () async {
      final settings = SettingsProvider();
      await settings.load();

      expect(settings.isGrid, isFalse);
      expect(settings.isDark, isFalse);
      expect(settings.themeMode, ThemeMode.light);
      expect(settings.favoriteSort, FavoriteSort.newest);
    },
  );

  test(
    'settings and favorite sort persist across provider instances',
    () async {
      final original = SettingsProvider();
      await original.setGrid(true);
      await original.setDark(true);
      await original.setFavoriteSort(FavoriteSort.name);

      final reopened = SettingsProvider();
      await reopened.load();

      expect(reopened.isGrid, isTrue);
      expect(reopened.isDark, isTrue);
      expect(reopened.favoriteSort, FavoriteSort.name);
    },
  );

  test('unknown saved favorite sort falls back to newest', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          SettingsProvider.keyFavoriteSort: 'unknown',
        });

    final settings = SettingsProvider();
    await settings.load();

    expect(settings.favoriteSort, FavoriteSort.newest);
  });

  test('setDark notifies listeners', () async {
    final settings = SettingsProvider();
    var notifications = 0;
    settings.addListener(() => notifications++);

    await settings.setDark(true);

    expect(settings.isDark, isTrue);
    expect(notifications, 1);
  });
}
