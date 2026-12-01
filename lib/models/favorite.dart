import 'dart:convert';

import 'package:resepku/models/recipe.dart';

/// Satu resep favorit beserta data milik pengguna: catatan dan waktu disimpan.
class Favorite {
  const Favorite({
    required this.recipe,
    required this.savedAt,
    this.note = '',
  });

  final Recipe recipe;
  final DateTime savedAt;
  final String note;

  Favorite copyWith({String? note}) {
    return Favorite(recipe: recipe, savedAt: savedAt, note: note ?? this.note);
  }

  Map<String, Object?> toMap() {
    return {
      'id': recipe.id,
      'name': recipe.name,
      'data': jsonEncode(recipe.toJson()),
      'note': note,
      'saved_at': savedAt.millisecondsSinceEpoch,
    };
  }

  factory Favorite.fromMap(Map<String, Object?> map) {
    final json = jsonDecode(map['data'] as String);
    return Favorite(
      recipe: Recipe.fromJson(json as Map<String, dynamic>),
      note: map['note'] as String? ?? '',
      savedAt: DateTime.fromMillisecondsSinceEpoch(map['saved_at'] as int),
    );
  }
}
