// lib/services/compare_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CompareData {
  final int id;
  final String name;
  final Map<String, int> stats;

  const CompareData(
      {required this.id, required this.name, required this.stats});

  factory CompareData.fromJson(Map<String, dynamic> json) => CompareData(
        id: json['id'] as int,
        name: json['name'] as String,
        stats: {
          for (final s in json['stats'] as List)
            s['stat']['name'] as String: s['base_stat'] as int,
        },
      );
}

class CompareService {
  static const _base = 'https://pokeapi.co/api/v2';

  static Future<Map<String, dynamic>> _get(String url) async {
    try {
      final res = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw 'Server mengembalikan status ${res.statusCode}.';
      }
      return jsonDecode(res.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw 'Permintaan melebihi batas waktu.';
    } on http.ClientException {
      throw 'Tidak ada koneksi internet.';
    } on FormatException {
      throw 'Format data dari server tidak valid.';
    }
  }

  static Future<List<String>> fetchNames() async {
    final data = await _get('$_base/pokemon?limit=1025');
    return [for (final p in data['results'] as List) p['name'] as String];
  }

  /// Dua detail diambil bersamaan dengan Future.wait.
  static Future<List<CompareData>> fetchPair(int firstId, String second) async {
    final results = await Future.wait([
      _get('$_base/pokemon/$firstId'),
      _get('$_base/pokemon/$second'),
    ]);
    return results.map(CompareData.fromJson).toList();
  }
}
