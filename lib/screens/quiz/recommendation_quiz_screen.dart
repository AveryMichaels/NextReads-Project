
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

import 'widgets/build_question_options.dart';
import 'widgets/build_question.dart';
import 'widgets/build_quiz.dart';
import 'widgets/build_recommendations.dart';
import 'widgets/build_results_page.dart';

class RecommendationQuizScreen extends StatefulWidget {
  const RecommendationQuizScreen({super.key});

  @override
  State<RecommendationQuizScreen> createState() =>
      _RecommendationQuizScreenState();
}

class _RecommendationQuizScreenState
    extends State<RecommendationQuizScreen> {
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
      queries.take(3).map(
        (query) => OpenLibraryService.instance.search(query),
      ),
    );

    final booksById = <String, Book>{};

    for (final page in pages) {
      for (final book in page.books) {
        booksById.putIfAbsent(book.id, () => book);
      }
    }

    return booksById.values.toList();
  }

  void _toggle(
    Set<String> selection,
    String key,
    StateSetter update,
  ) {
    final next = Set<String>.of(selection);

    if (!next.add(key)) {
      next.remove(key);
    }

    update(() {
      _error = null;

      selection
        ..clear()
        ..addAll(next);
    });
  }

  // Builds the question information for the current quiz step.
  Widget _buildCurrentQuestion() {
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

    return BuildQuestion(
      key: ValueKey(_currentStep),
      title: title,
      subtitle: subtitle,
      icon: icon,
      options: _buildCurrentQuestionOptions(),
    );
  }

  // Builds the options for the current question.
  Widget _buildCurrentQuestionOptions() {
    return BuildQuestionOptions(
      currentStep: _currentStep,
      source: _source,
      length: _length,
      genres: _genres,
      moods: _moods,
      experiences: _experiences,
      themes: _themes,
      genreOptions: _genreOptions,
      moodOptions: _moodOptions,
      experienceOptions: _experienceOptions,
      themeOptions: _themeOptions,

      // _SourceOption stays in this parent file.
      sourceOptions: Column(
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
      ),

      onGenreSelected: (key) => _toggle(_genres, key, setState),
      onMoodSelected: (key) => _toggle(_moods, key, setState),
      onExperienceSelected: (key) =>
          _toggle(_experiences, key, setState),
      onThemeSelected: (key) => _toggle(_themes, key, setState),

      onLengthChanged: (length) => setState(() {
        _length = length;
        _error = null;
      }),
      onSourceChanged: (source) => setState(() {
        _source = source;
        _error = null;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Let\'s find your next read!'),
      ),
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

          if (_showResults) {
            return _buildResultsPage(entries);
          }

          return _buildQuiz(
            entries,
            loadingLibrary: !snapshot.hasData,
          );
        },
      ),
    );
  }

  // Assembles the quiz screen.
  Widget _buildQuiz(
    List<ShelfEntry> entries, {
    required bool loadingLibrary,
  }) {
    return BuildQuiz(
      currentStep: _currentStep,
      stepCount: _stepCount,
      busy: _busy,
      loadingLibrary: loadingLibrary,
      error: _error,
      question: _buildCurrentQuestion(),

      onBack: () => setState(() {
        _currentStep--;
        _error = null;
      }),

      onNext: () => setState(() {
        _currentStep++;
        _error = null;
      }),

      onGetResults: () => _generate(entries),
    );
  }

  // Assembles the results screen.
  Widget _buildResultsPage(List<ShelfEntry> entries) {
    return BuildResultPage(
      busy: _busy,

      onEdit: () => setState(() {
        _showResults = false;
        _currentStep = _stepCount - 1;
        _error = null;
      }),

      recommendations: _buildRecommendations(entries),
    );
  }

  // Builds loading, error, empty, and populated recommendation states.
  Widget _buildRecommendations(List<ShelfEntry> entries) {
    return BuildRecommendations(
      busy: _busy,
      error: _error,
      canRetry: _canRetry,
      source: _source,
      recommendations: _recommendations,
      entries: entries,
      onRetry: () => _generate(entries),

      // _RecommendationTile stays in this parent file.
      recommendationBuilder: (recommendation, status) {
        return _RecommendationTile(
          recommendation: recommendation,
          status: status,
        );
      },

      // _Message also stays in this parent file.
      messageBuilder: (icon, message, action) {
        return _Message(
          icon: icon,
          message: message,
          action: action,
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Existing helper classes — intentionally left in the parent file.
// -----------------------------------------------------------------------------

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
                tooltip: status == null
                    ? 'Add to library'
                    : status!.label,
                icon: Icon(
                  status == null ? Icons.add : shelfIcon(status!),
                ),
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

  const _Message({
    required this.icon,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(
              icon,
              size: 40,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            ?action,
          ],
        ),
      );
}
