import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:resepku/main.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:resepku/services/auth_service.dart';
import 'package:resepku/services/recipe_service.dart';
import 'package:resepku/widgets/recipe_grid_card.dart';
import 'package:resepku/widgets/recipe_hero.dart';
import 'package:resepku/widgets/recipe_tile.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fakes.dart';

Widget buildTestApp({
  MemoryFavoriteStore? store,
  SettingsProvider? settings,
  AuthService? auth,
}) {
  final client = MockClient((request) async {
    if (request.url.path.endsWith('/recipes')) {
      return http.Response(
        jsonEncode({
          'recipes': [
            {
              'id': 1,
              'name': 'Classic Margherita Pizza',
              'cuisine': 'Italian',
              'difficulty': 'Easy',
              'prepTimeMinutes': 20,
              'cookTimeMinutes': 15,
              'servings': 4,
              'caloriesPerServing': 300,
              'rating': 4.6,
              'image': '',
              'ingredients': ['Pizza dough'],
              'instructions': ['Bake the pizza'],
            },
            {
              'id': 2,
              'name': 'Vegetarian Stir-Fry',
              'cuisine': 'Asian',
              'difficulty': 'Medium',
              'prepTimeMinutes': 15,
              'cookTimeMinutes': 20,
              'servings': 3,
              'caloriesPerServing': 250,
              'rating': 5,
              'image': '',
              'ingredients': ['Tofu'],
              'instructions': ['Stir-fry the tofu'],
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    return http.Response(jsonEncode({'isDeleted': true}), 200);
  });

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => FavoriteProvider(store ?? MemoryFavoriteStore())..load(),
      ),
      ChangeNotifierProvider(create: (_) => settings ?? SettingsProvider()),
      Provider<RecipeService>(
        create: (_) => RecipeService(client: client),
        dispose: (_, service) => service.close(),
      ),
      Provider<AuthService>(
        create: (_) =>
            auth ?? FakeAuthService(signedInAs: 'mahasiswa@unand.ac.id'),
        dispose: (_, service) {
          if (service is FakeAuthService) service.dispose();
        },
      ),
    ],
    child: const ResepKuApp(),
  );
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('loads recipes and toggles grid view', (tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Classic Margherita Pizza'), findsOneWidget);
    await tester.tap(find.byTooltip('Tampilan grid'));
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('opens detail and shows ingredients and instructions', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Classic Margherita Pizza'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Bahan'), findsOneWidget);
    expect(find.text('Pizza dough'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Langkah'), findsOneWidget);
    expect(find.text('Bake the pizza'), findsOneWidget);
  });

  testWidgets('restores grid choice from saved settings', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          SettingsProvider.keyGrid: true,
        });
    final settings = SettingsProvider();
    await settings.load();

    await tester.pumpWidget(buildTestApp(settings: settings));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeGridCard), findsWidgets);
    expect(find.byType(RecipeTile), findsNothing);
  });

  testWidgets('shows saved favorites and notes after opening the page', (
    tester,
  ) async {
    final store = MemoryFavoriteStore([sampleFavorite(note: 'Tambah keju')]);

    await tester.pumpWidget(buildTestApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byTooltip('Favorit saya'));
    await tester.pumpAndSettle();

    expect(find.text('Classic Margherita Pizza'), findsOneWidget);
    expect(find.text('Tambah keju'), findsOneWidget);
  });

  testWidgets('sorts favorites by name and clears all from settings', (
    tester,
  ) async {
    final store = MemoryFavoriteStore([
      sampleFavorite(id: 1, name: 'Zucchini', savedAt: DateTime(2026, 10, 2)),
      sampleFavorite(id: 2, name: 'Apple', savedAt: DateTime(2026, 10, 1)),
    ]);

    await tester.pumpWidget(buildTestApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favorit saya'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Urutkan favorit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nama A–Z'));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Apple')).dy,
      lessThan(tester.getTopLeft(find.text('Zucchini')).dy),
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus semua favorit'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus 2 resep dari daftar favorit?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('0 resep tersimpan'), findsOneWidget);
    expect(find.text('Semua favorit berhasil dihapus'), findsOneWidget);
  });

  testWidgets('shows account and returns to login after sign out', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();

    expect(find.text('mahasiswa@unand.ac.id'), findsOneWidget);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke ResepKu'), findsOneWidget);
  });

  testWidgets('login with fake auth opens HomePage', (tester) async {
    await tester.pumpWidget(buildTestApp(auth: FakeAuthService()));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke ResepKu'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'mahasiswa@unand.ac.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke ResepKu'), findsNothing);
    expect(find.byType(RecipeTile), findsNWidgets(2));
  });

  testWidgets('wrong password displays an authentication error', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(auth: FakeAuthService()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'mahasiswa@unand.ac.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'salah',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(find.byType(RecipeTile), findsNothing);
  });

  testWidgets('registration requires a six-character password', (tester) async {
    await tester.pumpWidget(buildTestApp(auth: FakeAuthService()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'mahasiswa@unand.ac.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '12345',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Minimal 6 karakter'), findsOneWidget);
    expect(find.text('Buat akun ResepKu'), findsOneWidget);
    expect(find.byType(RecipeTile), findsNothing);
  });
  testWidgets('forgot password validates email and shows a snackbar', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(auth: FakeAuthService()));
    await tester.pumpAndSettle();

    expect(find.text('Lupa password?'), findsOneWidget);

    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'mahasiswa@unand.ac.id',
    );
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();

    expect(
      find.text('Jika email terdaftar, tautan reset sudah dikirim.'),
      findsOneWidget,
    );
    expect(find.text('Email wajib diisi'), findsNothing);
  });

  testWidgets('forgot password is hidden in register mode', (tester) async {
    await tester.pumpWidget(buildTestApp(auth: FakeAuthService()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Lupa password?'), findsNothing);
  });

  testWidgets('double tap on photo adds favorite and never removes it', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Classic Margherita Pizza'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final photo = find.descendant(
      of: find.byType(FlexibleSpaceBar),
      matching: find.byType(RecipeHero),
    );
    final favorites = Provider.of<FavoriteProvider>(
      tester.element(photo),
      listen: false,
    );
    expect(favorites.count, 0);

    Future<void> doubleTap() async {
      await tester.tap(photo);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(photo);
      await tester.pump();
    }

    await doubleTap();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(
        of: find.byType(ScaleTransition),
        matching: find.byIcon(Icons.favorite),
      ),
      findsWidgets,
    );
    await tester.pumpAndSettle();
    expect(favorites.count, 1);

    await doubleTap();
    await tester.pumpAndSettle();
    expect(favorites.count, 1);
    expect(favorites.isFavorite(favorites.items.first.recipe), isTrue);
  });
}
