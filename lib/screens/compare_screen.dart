// lib/screens/compare_screen.dart
import 'package:flutter/material.dart';
import '../services/compare_service.dart';

/// Halaman 1: memilih Pokémon kedua.
class ComparePickerScreen extends StatefulWidget {
  final int firstId;
  const ComparePickerScreen({super.key, required this.firstId});

  @override
  State<ComparePickerScreen> createState() => _ComparePickerScreenState();
}

class _ComparePickerScreenState extends State<ComparePickerScreen> {
  late Future<List<String>> _future = CompareService.fetchNames();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Pokémon Kedua')),
      body: FutureBuilder<List<String>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _Retry(
              message: '${snapshot.error}',
              onRetry: () => setState(() {
                _future = CompareService.fetchNames();
              }),
            );
          }
          final names = snapshot.data!
              .where((n) => n.contains(_query.toLowerCase().trim()))
              .toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari nama Pokémon...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: names.isEmpty
                    ? const Center(child: Text('Pokémon tidak ditemukan.'))
                    : ListView.builder(
                        itemCount: names.length,
                        itemBuilder: (context, i) => ListTile(
                          title: Text(names[i].toUpperCase()),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CompareScreen(
                                  firstId: widget.firstId, second: names[i]),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Halaman 2: perbandingan stat berdampingan.
class CompareScreen extends StatefulWidget {
  final int firstId;
  final String second;
  const CompareScreen(
      {super.key, required this.firstId, required this.second});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late Future<List<CompareData>> _future = _load();

  Future<List<CompareData>> _load() =>
      CompareService.fetchPair(widget.firstId, widget.second);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bandingkan Pokémon')),
      body: FutureBuilder<List<CompareData>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _Retry(
              message: '${snapshot.error}',
              onRetry: () => setState(() {
                _future = _load();
              }),
            );
          }
          final a = snapshot.data![0];
          final b = snapshot.data![1];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(children: [_header(a), _header(b)]),
              const SizedBox(height: 16),
              for (final key in a.stats.keys)
                _statRow(key, a.stats[key]!, b.stats[key] ?? 0),
              const Divider(),
              _statRow(
                'total',
                a.stats.values.fold(0, (x, y) => x + y),
                b.stats.values.fold(0, (x, y) => x + y),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _header(CompareData p) => Expanded(
        child: Column(children: [
          Image.network(
            'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/${p.id}.png',
            height: 140,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.catching_pokemon, size: 80),
          ),
          Text(p.name.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      );

  Widget _statRow(String label, int a, int b) {
    TextStyle style(bool wins) => TextStyle(
          fontSize: 18,
          fontWeight: wins ? FontWeight.bold : FontWeight.normal,
          color: wins ? Colors.green : null,
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Expanded(
            child: Text('$a',
                textAlign: TextAlign.center, style: style(a > b))),
        Expanded(
            child: Text(label.toUpperCase(), textAlign: TextAlign.center)),
        Expanded(
            child: Text('$b',
                textAlign: TextAlign.center, style: style(b > a))),
      ]),
    );
  }
}

class _Retry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _Retry({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Coba Lagi')),
        ]),
      );
}
