import 'dart:async';

import 'package:resepku/data/favorite_database.dart';
import 'package:resepku/models/favorite.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/services/auth_service.dart';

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

class FakeAuthService implements AuthService {
  FakeAuthService({String? signedInAs, this.password = 'rahasia123'})
    : _email = signedInAs;

  final String password;
  final _changes = StreamController<String?>.broadcast();
  String? _email;

  @override
  Stream<String?> authStateChanges() async* {
    yield _email;
    yield* _changes.stream;
  }

  @override
  String? get currentEmail => _email;

  void _set(String? email) {
    _email = email;
    _changes.add(email);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (password != this.password) {
      throw AuthException('Email atau password salah.');
    }
    _set(email);
  }

  @override
  Future<void> register(String email, String password) async => _set(email);

  @override
  Future<void> signOut() async => _set(null);

  @override
  Future<void> sendPasswordReset(String email) async {}

  Future<void> dispose() => _changes.close();
}
