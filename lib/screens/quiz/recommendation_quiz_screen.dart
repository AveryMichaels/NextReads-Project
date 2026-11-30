import 'package:flutter/material.dart';

import '../../app_routes.dart';
import '../../models/book.dart';
import '../../models/book_recommendation.dart';
import '../../models/quiz_answers.dart';
import '../../models/shelf_entry.dart';
import '../../services/library_service.dart';
import '../../services/open_library_service.dart';
import '../../services/recommendation_engine.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/shelf_picker_sheet.dart';

class RecommendationQuizScreen extends StatefulWidget {
  const RecommendationQuizScreen({super.key});

  @override
  State<RecommendationQuizScreen> createState() =>
      _RecommendationQuizScreenState();
}

class _RecommendationQuizScreenState extends State<RecommendationQuizScreen> {
  static const _genreOptions = {
    'fantasy': 'Fantasy',
    'romance': 'Romance',
    'mystery': 'Mystery',
    'science_fiction': 'Science fiction',
    'horror': 'Horror',
    'historical_fiction': 'Historical fiction',
    'contemporary': 'Contemporary',
    'adventure': 'Adventure',
    'literary_fiction': 'Literary fiction',
  };

  static const _moodOptions = {
    'cozy': 'Cozy',
    'emotional': 'Emotional',
    'adventurous': 'Adventurous',
    'mysterious': 'Mysterious',
    'dark': 'Dark',
    'lighthearted': 'Lighthearted',
    'thought_provoking': 'Thought-provoking',
  };

  static const _experienceOptions = {
    'fast_paced': 'Fast-paced',
    'slow_burn': 'Slow burn',
    'character_driven': 'Character-driven',
    'plot_heavy': 'Plot-heavy',
    'immersive_world_building': 'Immersive world-building',
  };

  static const _themeOptions = {
    'found_family': 'Found family',
    'enemies_to_lovers': 'Enemies to lovers',
    'redemption': 'Redemption',
    'coming_of_age': 'Coming of age',
    'time_travel': 'Time travel',
    'survival': 'Survival',
    'revenge': 'Revenge',
    'chosen_one': 'Chosen one',
  };

  late final Stream<List<ShelfEntry>> _library;
  QuizSource _source = QuizSource.discoverNew;
  BookLength? _length;
  final Set<String> _genres = {};
  final Set<String> _moods = {};
  final Set<String> _experiences = {};
  final Set<String> _themes = {};
  List<BookRecommendation> _recommendations = [];
  int _currentStep = 0;
  bool _busy = false;
  bool _showResults = false;
  bool _canRetry = false;
  String? _error;
  int _requestId = 0;

  static const _stepCount = 6;

  @override
  void initState() {
    super.initState();
    _library = LibraryService.instance.watchLibrary();
  }

  Future<void> _generate(List<ShelfEntry> entries) async {
    final answers = QuizAnswers(
      source: _source,
      genres: Set.of(_genres),
      moods: Set.of(_moods),
      readingExperiences: Set.of(_experiences),
      themes: Set.of(_themes),
      length: _length,
    );
    if (!answers.hasPreferences) {
      setState(() {
        _canRetry = false;
        _error = 'Choose at least one preference to get recommendations.';
      });
      return;
    }

    final requestId = ++_requestId;
    setState(() {
      _busy = true;
      _showResults = true;
      _canRetry = false;
      _error = null;
      _recommendations = [];
    });

    try {
      final savedBooks = entries.map((entry) => entry.book).toList();
      final discoveryBooks = _source == QuizSource.discoverNew
          ? await _fetchDiscoveryBooks(answers)
          : <Book>[];
      final recommendations = RecommendationEngine.recommend(
        answers: answers,
        tbrList: entries
            .where((entry) => entry.status == ShelfStatus.wantToRead)
            .map((entry) => entry.book)
            .toList(),
        discoveryList: discoveryBooks,
        allSavedBookIds: savedBooks.map((book) => book.id).toSet(),
      );
      if (!mounted || requestId != _requestId) return;
      setState(() => _recommendations = recommendations);
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.toString();
        _canRetry = true;
      });
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _busy = false);
      }
    }
  }

  Future<List<Book>> _fetchDiscoveryBooks(QuizAnswers answers) async {
    final queries = <String>{};

    void addQueries(
      Set<String> selected,
      Map<String, List<String>> keywordMap,
    ) {
      for (final option in selected) {
        final keywords = keywordMap[option];
        if (keywords != null && keywords.isNotEmpty) {
          queries.add(keywords.first);
        }
      }
    }

    addQueries(answers.genres, RecommendationEngine.genreKeywords);
    addQueries(answers.moods, RecommendationEngine.moodKeywords);
    addQueries(
      answers.readingExperiences,
      RecommendationEngine.experienceKeywords,
    );
    addQueries(answers.themes, RecommendationEngine.themeKeywords);
    if (queries.isEmpty) queries.add('fiction');

    final pages = await Future.wait(
      queries.take(3).map((query) => OpenLibraryService.instance.search(query)),
    );
    final booksById = <String, Book>{};
    for (final page in pages) {
      for (final book in page.books) {
        booksById.putIfAbsent(book.id, () => book);
      }
    }
    return booksById.values.toList();
  }

  void _toggle(Set<String> selection, String key, StateSetter update) {
    final next = Set<String>.of(selection);
    if (!next.add(key)) next.remove(key);
    update(() {
      _error = null;
      selection
        ..clear()
        ..addAll(next);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Let\'s find your next read!')),
      body: StreamBuilder<List<ShelfEntry>>(
        stream: _library,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _Message(
              icon: Icons.error_outline,
              message: "Couldn't load your library.\n${snapshot.error}",
            );
          }
          final entries = snapshot.data ?? const <ShelfEntry>[];
          if (_showResults) return _buildResultsPage(entries);
          return _buildQuiz(entries, loadingLibrary: !snapshot.hasData);
        },
      ),
    );
  }

  Widget _buildQuiz(List<ShelfEntry> entries, {required bool loadingLibrary}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [scheme.primary, scheme.tertiary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NEXTREADS MATCHMAKER',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onPrimary.withValues(alpha: 0.8),
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Let’s find your next favorite!',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Six quick questions, hundreds of possibilities!',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onPrimary.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.auto_awesome,
                        color: scheme.onPrimary.withValues(alpha: 0.9),
                        size: 38,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'QUESTION ${_currentStep + 1} OF $_stepCount',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      '${((_currentStep + 1) / _stepCount * 100).round()}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: (_currentStep + 1) / _stepCount,
                    minHeight: 8,
                    backgroundColor: scheme.primary.withValues(alpha: 0.12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _buildQuestion(theme, key: ValueKey(_currentStep)),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                _error!,
                style: TextStyle(color: scheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _currentStep == 0
                        ? null
                        : () => setState(() {
                            _currentStep--;
                            _error = null;
                          }),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _busy
                        ? null
                        : _currentStep == _stepCount - 1
                        ? loadingLibrary
                              ? null
                              : () => _generate(entries)
                        : () => setState(() {
                            _currentStep++;
                            _error = null;
                          }),
                    icon: Icon(
                      _currentStep == _stepCount - 1
                          ? Icons.auto_awesome
                          : Icons.arrow_forward,
                    ),
                    label: Text(
                      _currentStep == _stepCount - 1
                          ? 'Get my results'
                          : 'Next question',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (loadingLibrary)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Getting your library ready…'),
            ),
        ],
      ),
    );
  }

  Widget _buildQuestion(ThemeData theme, {required Key key}) {
    final scheme = theme.colorScheme;
    final (title, subtitle, icon) = switch (_currentStep) {
      0 => (
        'Where should we look?',
        'Your personal TBR or a fresh stack of possibilities?',
        Icons.explore_outlined,
      ),
      1 => (
        'What genres are your thing?',
        'Pick every kind of story you’d happily get lost in.',
        Icons.auto_stories_outlined,
      ),
      2 => (
        'What’s the vibe?',
        'Choose the feeling you want from your next read.',
        Icons.mood_outlined,
      ),
      3 => (
        'How do you like a story to move?',
        'From page-turner to slow burn... pick your pace.',
        Icons.speed_outlined,
      ),
      4 => (
        'Any favorite themes?',
        'Tap the tropes and ideas that excite you the most!',
        Icons.favorite_border,
      ),
      _ => (
        'How big a read are you feeling?',
        'No pressure! Choose “Any length” if you’re flexible.',
        Icons.menu_book_outlined,
      ),
    };

    return Card(
      key: key,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(icon, color: scheme.onPrimaryContainer, size: 28),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            _buildQuestionOptions(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionOptions() {
    switch (_currentStep) {
      case 0:
        return Column(
          children: [
            _SourceOption(
              title: 'Find something new',
              subtitle: 'Fresh picks from the Open Library',
              icon: Icons.auto_awesome,
              selected: _source == QuizSource.discoverNew,
              onTap: () => setState(() {
                _source = QuizSource.discoverNew;
                _error = null;
              }),
            ),
            const SizedBox(height: 10),
            _SourceOption(
              title: 'Pick from my TBR',
              subtitle: 'A perfect match from your saved books',
              icon: Icons.bookmark_add_outlined,
              selected: _source == QuizSource.fromMyList,
              onTap: () => setState(() {
                _source = QuizSource.fromMyList;
                _error = null;
              }),
            ),
          ],
        );
      case 1:
        return _buildPreferenceChips(_genreOptions, _genres);
      case 2:
        return _buildPreferenceChips(_moodOptions, _moods);
      case 3:
        return _buildPreferenceChips(_experienceOptions, _experiences);
      case 4:
        return _buildPreferenceChips(_themeOptions, _themes);
      default:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final length in BookLength.values)
              ChoiceChip(
                avatar: Icon(
                  _length == length
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  size: 18,
                ),
                label: Text(_lengthLabel(length)),
                selected: _length == length,
                onSelected: (_) => setState(() {
                  _length = _length == length ? null : length;
                  _error = null;
                }),
              ),
            ChoiceChip(
              avatar: Icon(
                _length == null ? Icons.check_circle : Icons.all_inclusive,
                size: 18,
              ),
              label: const Text('Any length'),
              selected: _length == null,
              onSelected: (_) => setState(() {
                _length = null;
                _error = null;
              }),
            ),
          ],
        );
    }
  }

  Widget _buildPreferenceChips(
    Map<String, String> options,
    Set<String> selection,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pick all that fit',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options.entries)
              FilterChip(
                label: Text(option.value),
                selected: selection.contains(option.key),
                showCheckmark: true,
                onSelected: (_) => _toggle(selection, option.key, setState),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultsPage(List<ShelfEntry> entries) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.tertiary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _busy
                      ? 'Your next reads are on their way…'
                      : 'Your picks are in!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _showResults = false;
                    _currentStep = _stepCount - 1;
                    _error = null;
                  }),
            icon: const Icon(Icons.tune),
            label: const Text('Edit my answers'),
          ),
        ),
        const SizedBox(height: 4),
        _buildRecommendations(entries),
      ],
    );
  }

  Widget _buildRecommendations(List<ShelfEntry> entries) {
    if (_busy) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (_error != null) {
      return _Message(
        icon: _canRetry ? Icons.cloud_off_outlined : Icons.info_outline,
        message: _error!,
        action: _canRetry
            ? TextButton(
                onPressed: () => _generate(entries),
                child: const Text('Try again'),
              )
            : null,
      );
    }
    if (_recommendations.isEmpty) {
      final fromList = _source == QuizSource.fromMyList;
      return _Message(
        icon: fromList ? Icons.bookmark_border : Icons.search_off,
        message: fromList
            ? 'Your Want-to-read list is empty. Add books to it or discover new books.'
            : 'No matching books found. Try different preferences.',
      );
    }

    final statusById = {
      for (final entry in entries) entry.book.id: entry.status,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your recommendations',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        for (final recommendation in _recommendations)
          _RecommendationTile(
            recommendation: recommendation,
            status: statusById[recommendation.book.id],
          ),
      ],
    );
  }

  static String _lengthLabel(BookLength length) => switch (length) {
    BookLength.short => 'Short',
    BookLength.medium => 'Medium',
    BookLength.long => 'Long',
  };
}

class _SourceOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SourceOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.6)
            : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: selected
                    ? scheme.primary
                    : scheme.surfaceContainerHighest,
                foregroundColor: selected
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
                child: Icon(icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendationTile extends StatelessWidget {
  final BookRecommendation recommendation;
  final ShelfStatus? status;

  const _RecommendationTile({
    required this.recommendation,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final book = recommendation.book;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => AppNav.openBookInfo(context, book),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(book: book, width: 64),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.authorText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text('${recommendation.score}% match'),
                    ),
                    if (recommendation.matchedReasons.isNotEmpty)
                      Text(
                        recommendation.matchedReasons.join(' · '),
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: status == null ? 'Add to library' : status!.label,
                icon: Icon(status == null ? Icons.add : shelfIcon(status!)),
                onPressed: () =>
                    showShelfPicker(context, book, current: status),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String message;
  final Widget? action;

  const _Message({required this.icon, required this.message, this.action});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Column(
      children: [
        Icon(icon, size: 40, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        if (action != null) action!,
      ],
    ),
  );
}
