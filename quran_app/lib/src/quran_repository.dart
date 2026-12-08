import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

class QuranRepository {
  const QuranRepository({required this.verses, required this.metadata});

  static const assetPath = 'assets/data/quran_data.json';

  final List<Verse> verses;
  final List<RevelationMetadata> metadata;

  static Future<QuranRepository> load() async {
    final encoded = await rootBundle.loadString(assetPath);
    final root = jsonDecode(encoded) as Map<String, dynamic>;
    if (root['schemaVersion'] != 1) {
      throw const FormatException('نسخهٔ داده‌های برنامه پشتیبانی نمی‌شود.');
    }

    final verses = (root['verses'] as List<dynamic>)
        .map((value) => Verse.fromJson(value as Map<String, dynamic>))
        .toList(growable: false);
    final metadata = (root['metadata'] as List<dynamic>)
        .map(
          (value) => RevelationMetadata.fromJson(value as Map<String, dynamic>),
        )
        .toList(growable: false);
    return QuranRepository(verses: verses, metadata: metadata);
  }
}
