// lib/screens/quiz_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/compare_service.dart';
import '../utils/text_utils.dart';

/// Rentang nomor Pokédex untuk tiap pilihan region pada kuis.
class _QuizRange {
  final String label;
  final int minId;
  final int maxId;
  const _QuizRange(this.label, this.minId, this.maxId);
}

const _ranges = <_QuizRange>[
  _QuizRange('Semua Region', 1, 1025),
  _QuizRange('Kanto', 1, 151),
  _QuizRange('Johto', 152, 251),
  _QuizRange('Hoenn', 252, 386),
  _QuizRange('Sinnoh', 387, 493),
  _QuizRange('Unova', 494, 649),
  _QuizRange('Kalos', 650, 721),
  _QuizRange('Alola', 722, 809),
  _QuizRange('Galar', 810, 905),
  _QuizRange('Paldea', 906, 1025),
];

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _random = Random();
  late Future<List<String>> _future = CompareService.fetchNames();

  _QuizRange _range = _ranges[1]; // default Kanto
  int _namesCount = 0; // jumlah nama yang berhasil dimuat

  int? _answer; // id jawaban benar
  List<int> _options = [];
  int? _selected;
  int _score = 0;
  int _total = 0;

  // Batas atas efektif: tidak boleh melebihi jumlah nama yang tersedia.
  int get _hi => min(_range.maxId, _namesCount);
  int get _lo => _range.minId;
  bool get _rangeUsable => _hi - _lo + 1 >= 4;

  int _randomId() => _lo + _random.nextInt(_hi - _lo + 1);

  void _newQuestion() {
    final previous = _answer;
    int answer;
    do {
      answer = _randomId();
    } while (answer == previous);

    final options = <int>{answer};
    while (options.length < 4) {
      options.add(_randomId());
    }

    _answer = answer;
    _options = options.toList()..shuffle(_random);
    _selected = null;
  }

  void _changeRange(_QuizRange range) {
    if (range == _range) return;
    setState(() {
      _range = range;
      _score = 0;
      _total = 0;
      _answer = null; // soal baru dibuat saat build berikutnya
      _selected = null;
    });
  }

  void _choose(int id) {
    if (_selected != null) return; // hanya sekali menjawab
    setState(() {
      _selected = id;
      _total++;
      if (id == _answer) _score++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tebak Pokémon · ${_range.label}'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<String>>(
        future: _future,
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Error
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(() {
                      _future = CompareService.fetchNames();
                    }),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }
          // Success
          final names = snapshot.data!;
          _namesCount = names.length;
          if (_rangeUsable && _answer == null) _newQuestion();
          return Column(
            children: [
              _regionPicker(),
              Expanded(
                child: _rangeUsable
                    ? _buildQuiz(names)
                    : const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Data nama Pokémon untuk region ini belum '
                            'tersedia.',
                            textAlign: TextAlign.center,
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

  Widget _regionPicker() {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final r in _ranges)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(
                  r.label,
                  style: TextStyle(color: r == _range ? Colors.white : null),
                ),
                selected: r == _range,
                selectedColor: Colors.red,
                checkmarkColor: Colors.white,
                onSelected: (_) => _changeRange(r),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuiz(List<String> names) {
    final answered = _selected != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Skor: $_score / $_total',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          height: 240,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.shade100, // agar siluet terlihat di mode gelap
            borderRadius: BorderRadius.circular(16),
          ),
          child: Image.network(
            'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$_answer.png',
            key: ValueKey(_answer),
            color: answered ? null : Colors.black, // siluet
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : const Center(child: CircularProgressIndicator()),
            errorBuilder: (_, __, ___) => const Center(
              child: Text('Gambar gagal dimuat.',
                  style: TextStyle(color: Colors.black)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final id in _options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(14),
                backgroundColor: !answered
                    ? null
                    : id == _answer
                        ? Colors.green.withAlpha(90)
                        : id == _selected
                            ? Colors.red.withAlpha(90)
                            : null,
              ),
              onPressed: () => _choose(id),
              child: Text(capitalize(names[id - 1])),
            ),
          ),
        if (answered) ...[
          Text(
            _selected == _answer
                ? 'Benar!'
                : 'Salah, jawabannya ${capitalize(names[_answer! - 1])}.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => setState(_newQuestion),
            child: const Text('Soal Berikutnya'),
          ),
        ],
      ],
    );
  }
}
