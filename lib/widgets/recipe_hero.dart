import 'package:flutter/material.dart';

class RecipeHero extends StatelessWidget {
  const RecipeHero({super.key, required this.recipeId, required this.child});

  final int recipeId;
  final Widget child;

  static String tagFor(int recipeId) => 'recipe-image-$recipeId';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tagFor(recipeId),
      flightShuttleBuilder: (
        flightContext,
        animation,
        direction,
        fromHeroContext,
        toHeroContext,
      ) => (fromHeroContext.widget as Hero).child,
      child: child,
    );
  }
}
