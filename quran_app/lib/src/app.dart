import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'quran_repository.dart';
import 'search_engine.dart';

const _deepGreen = Color(0xFF1F6654);
const _ink = Color(0xFF18332B);
const _canvas = Color(0xFFF4F7F5);

class QuranSearchApp extends StatelessWidget {
  const QuranSearchApp({super.key, this.engine});

  final QuranSearchEngine? engine;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _deepGreen,
      brightness: Brightness.light,
      surface: Colors.white,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'جست‌وجوی هوشمند قرآن',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: _canvas,
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: _ink,
          displayColor: _ink,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD4E0DB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD4E0DB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _deepGreen, width: 2),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFDCE6E2)),
          ),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: engine == null
          ? const _QuranBootstrap()
          : QuranSearchHome(engine: engine!),
    );
  }
}

class _QuranBootstrap extends StatefulWidget {
  const _QuranBootstrap();

  @override
  State<_QuranBootstrap> createState() => _QuranBootstrapState();
}

class _QuranBootstrapState extends State<_QuranBootstrap> {
  late Future<QuranRepository> _repository;

  @override
  void initState() {
    super.initState();
    _repository = QuranRepository.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuranRepository>(
      future: _repository,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _LoadError(
            onRetry: () => setState(() => _repository = QuranRepository.load()),
          );
        }
        if (!snapshot.hasData) return const _LoadingScreen();
        return QuranSearchHome(engine: QuranSearchEngine(snapshot.requireData));
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 18),
            Text('در حال آماده‌سازی متن قرآن…'),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 54,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              const Text(
                'داده‌های قرآن بارگذاری نشد.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('تلاش دوباره'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuranSearchHome extends StatefulWidget {
  const QuranSearchHome({super.key, required this.engine});

  final QuranSearchEngine engine;

  @override
  State<QuranSearchHome> createState() => _QuranSearchHomeState();
}

class _QuranSearchHomeState extends State<QuranSearchHome> {
  final _queryController = TextEditingController();
  final _resultsAnchor = GlobalKey();
  SearchMode _mode = SearchMode.any;
  SearchResponse? _response;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _performSearch() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (QuranSearchEngine.parseTerms(_queryController.text).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لطفاً دست‌کم یک واژه یا عبارت وارد کنید.'),
        ),
      );
      return;
    }

    setState(() {
      _response = widget.engine.search(_queryController.text, _mode);
    });
  }

  Future<void> _copyResults() async {
    final response = _response;
    if (response == null || response.results.isEmpty) return;

    final csv = StringBuffer(
      '\uFEFFسوره,آیه,متن آیه,گروه آیات,موضوع,سال نزول,ترتیب نزول\n',
    );
    for (final result in response.results) {
      csv.writeln(
        [
          result.verse.surahName,
          result.verse.ayahNumber,
          result.verse.text,
          result.matchedRange.label,
          result.metadata.topic,
          result.metadata.year,
          result.orderLabel,
        ].map(_escapeCsv).join(','),
      );
    }
    await Clipboard.setData(ClipboardData(text: csv.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('نتایج برای انتقال به Excel کپی شد.')),
    );
  }

  static String _escapeCsv(Object value) =>
      '"${value.toString().replaceAll('"', '""')}"';

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'جست‌وجوی هوشمند قرآن',
      applicationVersion: '۱.۰.۰',
      applicationIcon: const CircleAvatar(
        backgroundColor: _deepGreen,
        child: Icon(Icons.menu_book_rounded, color: Colors.white),
      ),
      children: const [
        Text(
          'برنامه‌ای آفلاین برای جست‌وجوی متن قرآن و نمایش ترتیب تقریبی '
          'نزول. اطلاعات نزول عمدتاً بر پایهٔ جدول ۱۴ کتاب «سیر تحول قرآن» '
          'است و نباید تاریخ‌گذاری قطعی تلقی شود.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final response = _response;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'جست‌وجوی قرآن',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _showAbout,
            tooltip: 'دربارهٔ برنامه',
            icon: const Icon(Icons.info_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth < 600 ? 16.0 : 28.0;
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  24,
                  horizontalPadding,
                  14,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: _HeroAndSearch(
                        controller: _queryController,
                        mode: _mode,
                        onModeChanged: (mode) => setState(() => _mode = mode),
                        onSearch: _performSearch,
                      ),
                    ),
                  ),
                ),
              ),
              if (response == null)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _InitialMessage(),
                )
              else ...[
                SliverPadding(
                  key: _resultsAnchor,
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    4,
                    horizontalPadding,
                    12,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: _ResultSummary(
                          response: response,
                          onCopy: response.results.isEmpty
                              ? null
                              : _copyResults,
                        ),
                      ),
                    ),
                  ),
                ),
                if (response.unmappedVerseCount > 0)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      12,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: _UnmappedNotice(
                            count: response.unmappedVerseCount,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (response.results.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _NoResults(),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      32,
                    ),
                    sliver: SliverList.separated(
                      itemCount: response.results.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) => Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: _ResultCard(
                            result: response.results[index],
                            index: index,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HeroAndSearch extends StatelessWidget {
  const _HeroAndSearch({
    required this.controller,
    required this.mode,
    required this.onModeChanged,
    required this.onSearch,
  });

  final TextEditingController controller;
  final SearchMode mode;
  final ValueChanged<SearchMode> onModeChanged;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.auto_stories_rounded, color: _deepGreen, size: 42),
        const SizedBox(height: 10),
        Text(
          'جست‌وجوی هوشمند قرآن و ترتیب نزول آیات',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: _ink, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 7),
        Text(
          'جست‌وجوی واژه یا عبارت در متن قرآن؛ کاملاً آفلاین',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: const Color(0xFF5C716A)),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 760;
                final query = TextField(
                  key: const Key('search-field'),
                  controller: controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => onSearch(),
                  decoration: const InputDecoration(
                    labelText: 'کلمات جست‌وجو',
                    hintText: 'برای نمونه: انسان، ناس',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                );
                final modePicker = DropdownButtonFormField<SearchMode>(
                  key: ValueKey(mode),
                  initialValue: mode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'حالت جست‌وجو',
                    prefixIcon: Icon(Icons.tune_rounded),
                  ),
                  items: SearchMode.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text('${value.label} (${value.shortLabel})'),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) onModeChanged(value);
                  },
                );
                final button = SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    key: const Key('search-button'),
                    onPressed: onSearch,
                    icon: const Icon(Icons.manage_search_rounded),
                    label: const Text(
                      'جست‌وجو',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                );

                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      query,
                      const SizedBox(height: 12),
                      modePicker,
                      const SizedBox(height: 12),
                      button,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(flex: 5, child: query),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: modePicker),
                    const SizedBox(width: 12),
                    button,
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _InitialMessage extends StatelessWidget {
  const _InitialMessage();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.travel_explore_rounded,
              size: 54,
              color: Color(0xFF91A69F),
            ),
            SizedBox(height: 14),
            Text(
              'برای آغاز، واژه یا عبارت موردنظر را وارد کنید.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF60736D), fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultSummary extends StatelessWidget {
  const _ResultSummary({required this.response, required this.onCopy});

  final SearchResponse response;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final count = response.results.length;
    return Row(
      children: [
        Expanded(
          child: Text(
            count == 0 ? 'هیچ آیه‌ای یافت نشد.' : '$count آیه یافت شد.',
            key: const Key('result-count'),
            style: const TextStyle(
              color: _deepGreen,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (onCopy != null)
          OutlinedButton.icon(
            onPressed: onCopy,
            icon: const Icon(Icons.copy_all_rounded),
            label: const Text('کپی نتایج'),
          ),
      ],
    );
  }
}

class _UnmappedNotice extends StatelessWidget {
  const _UnmappedNotice({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5D6),
        border: Border.all(color: const Color(0xFFE9D28A)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFF806515)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count آیهٔ منطبق، اطلاعات ترتیب نزول نداشت و در فهرست نمایش داده نشد.',
              style: const TextStyle(color: Color(0xFF6D581B)),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 58, color: Color(0xFF91A69F)),
            SizedBox(height: 14),
            Text('واژه یا حالت جست‌وجو را تغییر دهید.'),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.index});

  final QuranSearchResult result;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('result-$index'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5F2ED),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'سوره ${result.verse.surahName}  •  آیه ${result.verse.ayahNumber}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _deepGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Tooltip(
                  message: 'ترتیب تقریبی نزول',
                  child: CircleAvatar(
                    radius: 21,
                    backgroundColor: _deepGreen,
                    child: Text(
                      result.orderLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SelectableText(
              result.verse.text,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFF12251F),
                fontSize: 21,
                height: 1.9,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 13),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoPill(
                  icon: Icons.segment_rounded,
                  label: 'گروه ${result.matchedRange.label}',
                ),
                _InfoPill(
                  icon: Icons.topic_outlined,
                  label: result.metadata.topic,
                ),
                _InfoPill(
                  icon: Icons.calendar_month_outlined,
                  label: result.metadata.year,
                ),
                _InfoPill(
                  icon: Icons.format_list_numbered_rtl_rounded,
                  label: 'ترتیب نزول ${result.orderLabel}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6F4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: const Color(0xFF5C756D)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF435B54), fontSize: 13),
          ),
        ],
      ),
    );
  }
}
