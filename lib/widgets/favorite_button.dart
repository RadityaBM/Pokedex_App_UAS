// lib/widgets/favorite_button.dart
import 'package:flutter/material.dart';
import '../services/favorite_service.dart';

class FavoriteButton extends StatelessWidget {
  final int id;
  final String name;
  final List<String> types;

  const FavoriteButton(
      {super.key, required this.id, required this.name, required this.types});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<FavoritePokemon>>(
      valueListenable: FavoriteService.favorites,
      builder: (context, _, __) {
        final active = FavoriteService.isFavorite(id);
        return IconButton(
          tooltip: active ? 'Hapus dari favorit' : 'Tambah ke favorit',
          icon: Icon(active ? Icons.favorite : Icons.favorite_border,
              color: active ? Colors.pinkAccent : null),
          onPressed: () => FavoriteService.toggle(
              FavoritePokemon(id: id, name: name, types: types)),
        );
      },
    );
  }
}
