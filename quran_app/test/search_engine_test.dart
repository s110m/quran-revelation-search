import 'package:flutter_test/flutter_test.dart';
import 'package:quransearch/src/models.dart';
import 'package:quransearch/src/quran_repository.dart';
import 'package:quransearch/src/search_engine.dart';

void main() {
  final verses = [
    _verse(1, 'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ'),
    _verse(2, 'فَصَلِّ لِرَبِّكَ وَانْحَرْ'),
    _verse(3, 'إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ'),
  ];
  final metadata = RevelationMetadata(
    surahNumber: 108,
    ranges: const [AyahRange(1, 3)],
    topic: 'تمام سوره',
    year: 'سال اول بعثت',
    revelationOrder: 12,
  );
  final engine = QuranSearchEngine(
    QuranRepository(verses: verses, metadata: [metadata]),
  );

  test('normalization matches Arabic and Persian letter variants', () {
    expect(QuranSearchEngine.normalizeArabic('إِنَّا كَرِيمٌ'), 'انا کریم');
  });

  test('Persian and ASCII commas both split search terms', () {
    expect(QuranSearchEngine.parseTerms(' انسان، ناس, بشر '), [
      'انسان',
      'ناس',
      'بشر',
    ]);
  });

  test('OR mode finds a verse containing any term', () {
    final response = engine.search('کوثر، شانئک', SearchMode.any);
    expect(response.results.map((result) => result.verse.ayahNumber), [1, 3]);
  });

  test('AND mode finds a verse containing all terms', () {
    final response = engine.search('فصل، ربک', SearchMode.all);
    expect(response.results.map((result) => result.verse.ayahNumber), [2]);
  });

  test('phrase mode preserves word order', () {
    final response = engine.search('هو الابتر', SearchMode.phrase);
    expect(response.results.map((result) => result.verse.ayahNumber), [3]);
  });

  test('matching verses without metadata are counted and omitted', () {
    final unmappedEngine = QuranSearchEngine(
      QuranRepository(verses: [verses.first], metadata: const []),
    );
    final response = unmappedEngine.search('کوثر', SearchMode.any);
    expect(response.results, isEmpty);
    expect(response.unmappedVerseCount, 1);
  });
}

Verse _verse(int number, String text) => Verse(
  surahNumber: 108,
  surahName: 'کوثر',
  ayahNumber: number,
  text: text,
  normalizedText: QuranSearchEngine.normalizeArabic(text),
);
