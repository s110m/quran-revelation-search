import 'models.dart';
import 'quran_repository.dart';

class QuranSearchEngine {
  QuranSearchEngine(QuranRepository repository)
    : _verses = repository.verses,
      _metadataBySurah = _indexMetadata(repository.metadata);

  final List<Verse> _verses;
  final Map<int, List<RevelationMetadata>> _metadataBySurah;

  static Map<int, List<RevelationMetadata>> _indexMetadata(
    List<RevelationMetadata> metadata,
  ) {
    final index = <int, List<RevelationMetadata>>{};
    for (final item in metadata) {
      index.putIfAbsent(item.surahNumber, () => []).add(item);
    }
    return index;
  }

  static List<String> parseTerms(String value) => value
      .replaceAll(',', '،')
      .split('،')
      .map((term) => term.trim())
      .where((term) => term.isNotEmpty)
      .toList(growable: false);

  static String normalizeArabic(String value) {
    return value
        .replaceAll(
          RegExp(
            r'[\u0610-\u061A\u064B-\u0652\u0670\u06D6-\u06ED]',
            unicode: true,
          ),
          '',
        )
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ك', 'ک')
        .replaceAll('ي', 'ی')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ی')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ی')
        .replaceAll('ء', '')
        .replaceAll('ـ', '')
        .replaceAll('لَا', 'لا');
  }

  SearchResponse search(String query, SearchMode mode) {
    final terms = parseTerms(query)
        .map(normalizeArabic)
        .toList(growable: false);
    if (terms.isEmpty) {
      return const SearchResponse(results: [], unmappedVerseCount: 0);
    }

    final phrase = terms.join(' ');
    final results = <QuranSearchResult>[];
    var unmappedVerseCount = 0;

    for (final verse in _verses) {
      final matches = switch (mode) {
        SearchMode.any => terms.any(
          (term) => verse.normalizedText.contains(term),
        ),
        SearchMode.all => terms.every(
          (term) => verse.normalizedText.contains(term),
        ),
        SearchMode.phrase => verse.normalizedText.contains(phrase),
      };
      if (!matches) continue;

      RevelationMetadata? matchedMetadata;
      AyahRange? matchedRange;
      for (final metadata in _metadataBySurah[verse.surahNumber] ?? const []) {
        final range = metadata.rangeFor(verse.ayahNumber);
        if (range != null) {
          matchedMetadata = metadata;
          matchedRange = range;
          break;
        }
      }

      if (matchedMetadata == null || matchedRange == null) {
        unmappedVerseCount++;
        continue;
      }
      results.add(
        QuranSearchResult(
          verse: verse,
          metadata: matchedMetadata,
          matchedRange: matchedRange,
        ),
      );
    }

    results.sort(
      (left, right) => left.metadata.revelationOrder.compareTo(
        right.metadata.revelationOrder,
      ),
    );
    return SearchResponse(
      results: results,
      unmappedVerseCount: unmappedVerseCount,
    );
  }
}
