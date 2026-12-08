import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quransearch/src/app.dart';
import 'package:quransearch/src/models.dart';
import 'package:quransearch/src/quran_repository.dart';
import 'package:quransearch/src/search_engine.dart';

void main() {
  testWidgets('bundled offline Quran corpus loads', (tester) async {
    final repository = await tester.runAsync(QuranRepository.load);

    expect(repository, isNotNull);
    expect(repository!.verses.length, 6236);
    expect(repository.metadata, isNotEmpty);

    final engine = QuranSearchEngine(repository);
    expect(engine.search('انسان', SearchMode.any).results.length, 64);
    expect(engine.search('فصل، ربک', SearchMode.all).results.length, 7);
    expect(engine.search('هو الابتر', SearchMode.phrase).results.length, 1);
  });

  testWidgets('searches on a phone layout', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final text = 'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ';
    final engine = QuranSearchEngine(
      QuranRepository(
        verses: [
          Verse(
            surahNumber: 108,
            surahName: 'کوثر',
            ayahNumber: 1,
            text: text,
            normalizedText: QuranSearchEngine.normalizeArabic(text),
          ),
        ],
        metadata: const [
          RevelationMetadata(
            surahNumber: 108,
            ranges: [AyahRange(1, 3)],
            topic: 'تمام سوره',
            year: 'سال اول بعثت',
            revelationOrder: 12,
          ),
        ],
      ),
    );

    await tester.pumpWidget(QuranSearchApp(engine: engine));
    await tester.enterText(find.byKey(const Key('search-field')), 'کوثر');
    await tester.tap(find.byKey(const Key('search-button')));
    await tester.pump();

    expect(find.byKey(const Key('result-count')), findsOneWidget);
    expect(find.byKey(const Key('result-0')), findsOneWidget);
  });
}
