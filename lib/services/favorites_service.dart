import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Ги чува омилените рецепти локално на уредот и ги известува
/// слушателите (копчињата и екранот со омилени) при секоја промена.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  static const _storageKey = 'favorite_meals';

  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String mealId) => _favorites.any((m) => m.id == mealId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey) ?? [];
    _favorites
      ..clear()
      ..addAll(
        stored.map((e) => Meal.fromJson(jsonDecode(e) as Map<String, dynamic>)),
      );
    notifyListeners();
  }

  Future<void> toggle(Meal meal) async {
    if (isFavorite(meal.id)) {
      _favorites.removeWhere((m) => m.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _favorites.map((m) => jsonEncode(m.toJson())).toList(),
    );
  }
}
