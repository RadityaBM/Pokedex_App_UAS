// lib/services/favorite_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritePokemon {
  final int id;
  final String name;
  final List<String> types;

  const FavoritePokemon(
      {required this.id, required this.name, required this.types});

  factory FavoritePokemon.fromJson(Map<String, dynamic> json) =>
      FavoritePokemon(
        id: json['id'] as int,
        name: json['name'] as String,
        types: List<String>.from(json['types'] as List),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'types': types};
}

class FavoriteService {
  static const _key = 'favorites';

  /// UI yang mendengarkan notifier ini otomatis diperbarui.
  static final favorites = ValueNotifier<List<FavoritePokemon>>([]);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    favorites.value = raw
        .map((s) =>
            FavoritePokemon.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  static bool isFavorite(int id) => favorites.value.any((p) => p.id == id);

  static Future<void> toggle(FavoritePokemon pokemon) async {
    final list = [...favorites.value];
    if (isFavorite(pokemon.id)) {
      list.removeWhere((p) => p.id == pokemon.id);
    } else {
      list.add(pokemon);
      list.sort((a, b) => a.id.compareTo(b.id));
    }
    favorites.value = list;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _key, list.map((p) => jsonEncode(p.toJson())).toList());
  }
}
