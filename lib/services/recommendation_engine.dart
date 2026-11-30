import '../models/book.dart';
import '../models/book_recommendation.dart';
import '../models/quiz_answers.dart';

class RecommendationEngine {
  // Scoring Weights for each category: PLAY AROUND WITH THESE TO TUNE RECOMMENDATIONS!!!
  static const double genreWeight = 0.3;
  static const double moodWeight = 0.25;
  static const double experienceWeight = 0.2;
  static const double lengthWeight = 0.15;
  static const double themeWeight = 0.1;

  // Preference keyword mapping
  // OpenLibrary API subjects don't exactly match the keywords we use in the quiz,
  // so each option can match multiple subject keywords.
  static const Map<String, List<String>> genreKeywords = {
    'fantasy': ['fantasy', 'magic', 'wizards', 'dragons', 'mythology'],
    'romance': ['romance', 'love stories', 'romantic fiction'],
    'mystery': [
      'mystery',
      'detective',
      'crime fiction',
      'investigation',
      'thriller',
    ],
    'science_fiction': [
      'science fiction',
      'sci-fi',
      'space',
      'time travel',
      'aliens',
      'dystopia',
    ],
    'horror': ['horror', 'ghost stories', 'supernatural', 'vampires'],
    'historical_fiction': [
      'historical fiction',
      'period drama',
      'historical novels',
      'history',
    ],
    'contemporary': [
      'contemporary fiction',
      'modern fiction',
      'realistic fiction',
    ],
    'adventure': [
      'adventure stories',
      'adventure fiction',
      'survival',
      'exploration',
      'action',
    ],
    'literary_fiction': [
      'literary fiction',
      'fiction',
      'classical literature',
      'modern classics',
    ],
  };

  static const Map<String, List<String>> moodKeywords = {
    'cozy': [
      'cozy',
      'friendship',
      'small towns',
      'heartwarming',
      'feel-good',
      'family life',
      'comforting',
      'humor',
    ],
    'emotional': [
      'emotional',
      'grief',
      'family relationships',
      'loss',
      'love',
      'heartbreak',
    ],
    'adventurous': [
      'adventure',
      'exploration',
      'action',
      'journeys',
      'thrills',
      'quests',
    ],
    'mysterious': [
      'mystery',
      'suspense',
      'detective',
      'thriller',
      'crime',
      'suspenseful',
      'suspense',
    ],
    'dark': [
      'dark fiction',
      'horror',
      'tragedy',
      'death',
      'violence',
      'psychological',
      'gothic',
    ],
    'lighthearted': [
      'humor',
      'comedy',
      'funny',
      'satire',
      'parody',
      'lighthearted',
    ],
    'thought_provoking': [
      'philosophy',
      'social issues',
      'politics',
      'psychology',
      'science',
      'intellectual',
      'cultural',
      'human behavior',
    ],
  };

  static const Map<String, List<String>> experienceKeywords = {
    'fast_paced': ['action', 'adventure', 'thrillers', 'suspense'],
    'slow_burn': [
      'romance',
      'literary fiction',
      'relationships',
      'character development',
    ],
    'character_driven': [
      'character development',
      'family relationships',
      'friendship',
      'psychological fiction',
    ],
    'plot_heavy': [
      'mystery',
      'detective',
      'thrillers',
      'adventure',
      'crime fiction',
    ],
    'immersive_world_building': [
      'fantasy',
      'science fiction',
      'world building',
      'mythology',
      'magic',
    ],
  };

  static const Map<String, List<String>> themeKeywords = {
    'found_family': ['found family', 'friendship', 'family relationships'],
    'enemies_to_lovers': ['enemies to lovers', 'romance', 'love stories'],
    'redemption': ['redemption', 'forgiveness', 'personal growth'],
    'coming_of_age': [
      'coming of age',
      'young adults',
      'adolescence',
      'growing up',
    ],
    'time_travel': ['time travel', 'time paradoxes', 'alternate histories'],
    'survival': ['survival', 'wilderness survival', 'disasters'],
    'revenge': ['revenge', 'vengeance', 'justice', 'retribution'],
    'chosen_one': ['chosen ones', 'prophecies', 'fantasy', 'chosen'],
  };

  // Recommendation logic
  static List<BookRecommendation> recommend({
    required QuizAnswers answers,
    // User's TBR list of books to recommend from if they selected "from my list" in the quiz
    required List<Book> TBRList,
    // List of books to recommend from if they selected "discover new" in the quiz
    required List<Book> discoveryList,
    // IDs of every book saved in user's library
    required Set<String> allSavedBooksIDs,
    int limit = 5,
  }) {
    if (limit <= 0) {
      return [];
    }

    // Determine which books are eligible for recommendation
    final candidates = _getCandidates(
      answers: answers,
      TBRList: TBRList,
      discoveryList: discoveryList,
      allSavedBooksIDs: allSavedBooksIDs,
    );

    // Score each canidate
    final recommendations = candidates.map((book) {
      return _scoreBook(book, answers);
    }).toList();

    // Highest scoring books appear first
    recommendations.sort((a, b) {
      final scoreComparison = b.score.compareTo(a.score);
      if (scoreComparison != 0) {
        return scoreComparison;
      }
      // Use title as tiebreaker
      return a.book.title.toLowerCase().compareTo(b.book.title.toLowerCase());
    });
    // return only the limit of recommendations requested
    return recommendations.take(limit).toList();
  }

  // Candidate selection logic
  static List<Book> _getCandidates({
    required QuizAnswers answers,
    required List<Book> TBRList,
    required List<Book> discoveryList,
    required Set<String> allSavedBooksIDs,
  }) {
    late List<Book> candidates;

    switch (answers.source) {
      case QuizSource.fromMyList:
        candidates = TBRList;
        break;
      case QuizSource.discoverNew:
        candidates = discoveryList.where((book) {
          return !allSavedBooksIDs.contains(book.id);
        }).toList();
        break;
    }

    // Remove all duplicate IDs
    final uniqueBooks = <String, Book>{};

    for (final book in candidates) {
      uniqueBooks.putIfAbsent(book.id, () => book);
    }

    return uniqueBooks.values.toList();
  }

  // Book Scoring
  static BookRecommendation _scoreBook(Book book, QuizAnswers answers) {
    final subjects = book.subjects.map(_normalize).toList();

    double weightedScore = 0.0;
    double availableWeight = 0.0;

    final reasons = <String>[];

    // Genre
    final genreResult = _scoreSubjectCategory(
      selectedOptions: answers.genres,
      keywordMap: genreKeywords,
      subjects: subjects,
    );

    if (genreResult != null) {
      weightedScore += genreResult * genreWeight;
      availableWeight += genreWeight;

      if (genreResult > 0) {
        reasons.add('Matches your genre preferences');
      }
    }

    // Mood
    final moodResult = _scoreSubjectCategory(
      selectedOptions: answers.moods,
      keywordMap: moodKeywords,
      subjects: subjects,
    );

    if (moodResult != null) {
      weightedScore += moodResult * moodWeight;
      availableWeight += moodWeight;

      if (moodResult > 0) {
        reasons.add('Matches your preferred mood');
      }
    }

    // Reading experience
    final experienceResult = _scoreSubjectCategory(
      selectedOptions: answers.readingExperiences,
      keywordMap: experienceKeywords,
      subjects: subjects,
    );

    if (experienceResult != null) {
      weightedScore += experienceResult * experienceWeight;
      availableWeight += experienceWeight;

      if (experienceResult > 0) {
        reasons.add('Matches your reading style');
      }
    }

    // Book length
    if (answers.length != null && book.pageCount != null) {
      final lengthResult = _scoreLength(book.pageCount!, answers.length!);

      weightedScore += lengthResult * lengthWeight;
      availableWeight += lengthWeight;

      if (lengthResult > 0) {
        reasons.add('Fits your preferred book length');
      }
    }

    // Themes
    final themeResult = _scoreSubjectCategory(
      selectedOptions: answers.themes,
      keywordMap: themeKeywords,
      subjects: subjects,
    );

    if (themeResult != null) {
      weightedScore += themeResult * themeWeight;
      availableWeight += themeWeight;

      if (themeResult > 0) {
        reasons.add('Contains themes you enjoy');
      }
    }

    // Normalize the score using the dimensions we have enough metadata for
    // Prevents books with missing metadata from being unfairly penalized
    final score = availableWeight == 0
        ? 0
        : ((weightedScore / availableWeight) * 100).round();

    return BookRecommendation(
      book: book,
      score: score,
      matchedReasons: reasons,
    );
  }

  // Subject Matching
  static double? _scoreSubjectCategory({
    required Set<String> selectedOptions,
    required Map<String, List<String>> keywordMap,
    required List<String> subjects,
  }) {
    // No preference selected doesn't affect the recommendation
    if (selectedOptions.isEmpty) return null;

    // Don't automatically penalize the book for no subject metadata
    if (subjects.isEmpty) return null;

    int matchedOptions = 0;
    int evaluableOptions = 0;

    for (final option in selectedOptions) {
      final keywords = keywordMap[option];

      // An unknown option should not count against a book
      if (keywords == null || keywords.isEmpty) continue;

      evaluableOptions++;

      final matched = subjects.any((subject) {
        return keywords.any((keyword) {
          return subject.contains(_normalize(keyword));
        });
      });

      if (matched) {
        matchedOptions++;
      }
    }

    if (evaluableOptions == 0) return null;

    return matchedOptions / evaluableOptions;
  }

  // Length Matching
  static double _scoreLength(int pageCount, BookLength preferredLength) {
    switch (preferredLength) {
      case BookLength.short:
        if (pageCount <= 200) return 1.0;
        if (pageCount <= 250) return 0.5;
        return 0.0;

      case BookLength.medium:
        if (pageCount >= 200 && pageCount <= 400) return 1.0;
        if (pageCount >= 150 && pageCount <= 500) return 0.5;
        return 0.0;

      case BookLength.long:
        if (pageCount >= 400) return 1.0;
        if (pageCount >= 300) return 0.5;
        return 0.0;
    }
  }

  // String Normalization
  static String _normalize(String value) {
    return value.toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ').trim();
  }
}
