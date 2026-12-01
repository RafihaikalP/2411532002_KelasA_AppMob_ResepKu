import 'package:resepku/data/favorite_database.dart';
import 'package:resepku/models/favorite.dart';
import 'package:resepku/models/recipe.dart';

class MemoryFavoriteStore implements FavoriteStore {
  MemoryFavoriteStore([List<Favorite> initial = const []])
    : _rows = [...initial];

  final List<Favorite> _rows;

  @override
  Future<List<Favorite>> getAll() async {
    return [..._rows]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  @override
  Future<void> insert(Favorite favorite) async {
    _rows.removeWhere((item) => item.recipe.id == favorite.recipe.id);
    _rows.add(favorite);
  }

  @override
  Future<void> updateNote(int id, String note) async {
    final index = _rows.indexWhere((item) => item.recipe.id == id);
    if (index >= 0) _rows[index] = _rows[index].copyWith(note: note);
  }

  @override
  Future<void> delete(int id) async {
    _rows.removeWhere((item) => item.recipe.id == id);
  }

  @override
  Future<void> deleteAll() async {
    _rows.clear();
  }
}

Favorite sampleFavorite({
  int id = 1,
  String name = 'Classic Margherita Pizza',
  String note = '',
  DateTime? savedAt,
}) {
  return Favorite(
    recipe: Recipe(
      id: id,
      name: name,
      cuisine: 'Italian',
      difficulty: 'Easy',
      prepTimeMinutes: 20,
      cookTimeMinutes: 15,
      servings: 4,
      caloriesPerServing: 300,
      rating: 4.6,
      image: '',
      ingredients: const ['Pizza dough'],
      instructions: const ['Bake the pizza'],
    ),
    savedAt: savedAt ?? DateTime(2026, 10, 1),
    note: note,
  );
}
