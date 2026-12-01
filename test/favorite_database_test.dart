import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:resepku/data/favorite_database.dart';
import 'package:resepku/models/favorite.dart';
import 'package:resepku/models/recipe.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const rendang = Recipe(
  id: 1,
  name: 'Rendang',
  cuisine: 'Indonesian',
  difficulty: 'Hard',
  prepTimeMinutes: 30,
  cookTimeMinutes: 180,
  servings: 6,
  caloriesPerServing: 450,
  rating: 4.9,
  image: '',
  ingredients: ['Daging sapi', 'Santan', 'Cabai'],
  instructions: ['Tumis bumbu.', 'Masak dengan santan hingga kering.'],
);

const soto = Recipe(
  id: 2,
  name: 'Soto Padang',
  cuisine: 'Indonesian',
  difficulty: 'Medium',
  prepTimeMinutes: 20,
  cookTimeMinutes: 60,
  servings: 4,
  caloriesPerServing: 300,
  rating: 4.7,
  image: '',
  ingredients: ['Daging sapi', 'Bihun'],
);

final favRendang = Favorite(recipe: rendang, savedAt: DateTime(2026, 10, 1));
final favSoto = Favorite(recipe: soto, savedAt: DateTime(2026, 10, 2));

void main() {
  sqfliteFfiInit();
  late FavoriteDatabase db;

  setUp(() {
    db = FavoriteDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });
  tearDown(() => db.close());

  test('insert and getAll return newest favorites first', () async {
    await db.insert(favRendang);
    await db.insert(favSoto);

    final all = await db.getAll();

    expect(all.map((item) => item.recipe.name), ['Soto Padang', 'Rendang']);
  });

  test('saved recipe retains ingredients, instructions, and timestamp', () async {
    await db.insert(favRendang);

    final saved = (await db.getAll()).single;

    expect(saved.recipe.ingredients, rendang.ingredients);
    expect(saved.recipe.instructions, rendang.instructions);
    expect(saved.savedAt, DateTime(2026, 10, 1));
  });

  test('inserting the same recipe replaces its saved row', () async {
    await db.insert(favRendang);
    await db.insert(favRendang.copyWith(note: 'versi baru'));

    final all = await db.getAll();

    expect(all, hasLength(1));
    expect(all.single.note, 'versi baru');
  });

  test('updateNote, delete, and deleteAll update the stored rows', () async {
    await db.insert(favRendang);
    await db.insert(favSoto);
    await db.updateNote(1, 'Kurangi santan');

    expect((await db.getAll()).last.note, 'Kurangi santan');

    await db.delete(1);
    expect((await db.getAll()).map((item) => item.recipe.id), [2]);

    await db.deleteAll();
    expect(await db.getAll(), isEmpty);
  });

  test('version 1 migration preserves rows and adds an empty note', () async {
    final directory = await Directory.systemTemp.createTemp('resepku_test');
    final oldDatabasePath = p.join(directory.path, 'lama.db');

    try {
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        oldDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (database, version) => database.execute(
            'CREATE TABLE favorites (id INTEGER PRIMARY KEY, name TEXT NOT NULL, '
            'data TEXT NOT NULL, saved_at INTEGER NOT NULL)',
          ),
        ),
      );
      final row = favRendang.toMap();
      await oldDatabase.insert('favorites', {
        for (final column in ['id', 'name', 'data', 'saved_at'])
          column: row[column],
      });
      await oldDatabase.close();

      final upgraded = FavoriteDatabase(
        factory: databaseFactoryFfi,
        path: oldDatabasePath,
      );
      final favorites = await upgraded.getAll();

      expect(favorites.single.recipe.name, 'Rendang');
      expect(favorites.single.note, '');

      await upgraded.updateNote(1, 'Pedas');
      expect((await upgraded.getAll()).single.note, 'Pedas');
      await upgraded.close();
    } finally {
      await directory.delete(recursive: true);
    }
  });
}
