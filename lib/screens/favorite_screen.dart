// lib/screens/favorite_screen.dart
import 'package:flutter/material.dart';
import '../services/favorite_service.dart';
import '../widgets/favorite_button.dart';

class FavoriteScreen extends StatelessWidget {
  /// Dipanggil saat item diketuk, untuk membuka DetailScreen.
  final void Function(BuildContext context, FavoritePokemon pokemon) onOpen;

  const FavoriteScreen({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pokémon Favorit')),
      body: ValueListenableBuilder<List<FavoritePokemon>>(
        valueListenable: FavoriteService.favorites,
        builder: (context, list, _) {
          if (list.isEmpty) {
            return const Center(child: Text('Belum ada Pokémon favorit.'));
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final p = list[i];
              return ListTile(
                leading: Image.network(
                  'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${p.id}.png',
                  width: 56,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.catching_pokemon),
                ),
                title: Text(p.name.toUpperCase()),
                subtitle: Text('#${p.id} · ${p.types.join(' / ')}'),
                trailing:
                    FavoriteButton(id: p.id, name: p.name, types: p.types),
                onTap: () => onOpen(context, p),
              );
            },
          );
        },
      ),
    );
  }
}
