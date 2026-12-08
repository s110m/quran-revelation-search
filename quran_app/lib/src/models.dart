enum SearchMode { any, all, phrase }

extension SearchModeDetails on SearchMode {
  String get label => switch (this) {
    SearchMode.any => 'حداقل یکی از واژه‌ها',
    SearchMode.all => 'همهٔ واژه‌ها',
    SearchMode.phrase => 'عبارت دقیق',
  };

  String get shortLabel => switch (this) {
    SearchMode.any => 'OR',
    SearchMode.all => 'AND',
    SearchMode.phrase => 'PHRASE',
  };
}

class Verse {
  const Verse({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.text,
    required this.normalizedText,
  });

  factory Verse.fromJson(Map<String, dynamic> json) => Verse(
    surahNumber: json['surahNumber'] as int,
    surahName: json['surahName'] as String,
    ayahNumber: json['ayahNumber'] as int,
    text: json['text'] as String,
    normalizedText: json['normalizedText'] as String,
  );

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String text;
  final String normalizedText;
}

class AyahRange {
  const AyahRange(this.start, this.end);

  factory AyahRange.fromJson(List<dynamic> json) =>
      AyahRange(json[0] as int, json[1] as int);

  final int start;
  final int end;

  bool contains(int ayah) => start <= ayah && ayah <= end;

  String get label => start == end ? '$start' : '$start تا $end';
}

class RevelationMetadata {
  const RevelationMetadata({
    required this.surahNumber,
    required this.ranges,
    required this.topic,
    required this.year,
    required this.revelationOrder,
  });

  factory RevelationMetadata.fromJson(Map<String, dynamic> json) =>
      RevelationMetadata(
        surahNumber: json['surahNumber'] as int,
        ranges: (json['ranges'] as List<dynamic>)
            .map((value) => AyahRange.fromJson(value as List<dynamic>))
            .toList(growable: false),
        topic: json['topic'] as String,
        year: json['year'] as String,
        revelationOrder: (json['revelationOrder'] as num).toDouble(),
      );

  final int surahNumber;
  final List<AyahRange> ranges;
  final String topic;
  final String year;
  final double revelationOrder;

  AyahRange? rangeFor(int ayah) {
    for (final range in ranges) {
      if (range.contains(ayah)) return range;
    }
    return null;
  }
}

class QuranSearchResult {
  const QuranSearchResult({
    required this.verse,
    required this.metadata,
    required this.matchedRange,
  });

  final Verse verse;
  final RevelationMetadata metadata;
  final AyahRange matchedRange;

  String get orderLabel {
    final order = metadata.revelationOrder;
    return order == order.roundToDouble()
        ? order.toInt().toString()
        : order.toString();
  }
}

class SearchResponse {
  const SearchResponse({
    required this.results,
    required this.unmappedVerseCount,
  });

  final List<QuranSearchResult> results;
  final int unmappedVerseCount;
}
