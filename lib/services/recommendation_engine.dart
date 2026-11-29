import '../models/book.dart';
import '../models/book_recommendation.dart';
import '../models/quiz_answers.dart';

class RecommendationEngine{
  // Scoring Weights for each category: PLAY AROUND WITH THESE TO TUNE RECOMMENDATIONS!!!
  static const double genreWeight = 0.3;
  static const double moodWeight = 0.25;
  static const double readingExperienceWeight = 0.2;
  static const double lengthWeight = 0.15;
  static const double themeWeight = 0.1;

  // Preference keyword mapping 
  // OpenLibrary API subjects don't exactly match the keywords we use in the quiz,
  // so each option can match multiple subject keywords.
  static const Map<String, List<String>> genreKeywords = {
    'fantasy': ['fantasy', 'magic', 'wizards', 'dragons', 'mythology',],
    'romance': ['romance', 'love stories', 'romantic fiction',],
    'mystery': ['mystery', 'detective', 'crime fiction', 'investigation', 'thriller',],
    'science_fiction': ['science fiction', 'sci-fi', 'space', 'time travel', 'aliens', 'dystopia',],
    'horror': ['horror', 'ghost stories', 'supernatural', 'vampires',],
    'historical_fiction': ['historical fiction', 'period drama', 'historical novels', 'history',],
    'contemporary': ['contemporary fiction', 'modern fiction', 'realistic fiction',],
    'adventure': ['adventure stories', 'adventure fiction', 'survival', 'exploration', 'action',],
    'literary_fiction': ['literary fiction', 'fiction', 'classical literature', 'modern classics',],
  };

  static const Map<String, List<String>> moodKeywords ={
    'cozy': ['cozy', 'friendship', 'small towns', 'heartwarming', 'feel-good', 'family life', 'comforting', 'humor',],
    'emotional': ['emotional', 'grief', 'family relationships', 'loss', 'love', 'heartbreak',],
    'adventurous': ['adventure', 'exploration', 'action', 'journeys', 'thrills', 'quests',],
    'mysterious': ['mystery', 'suspense', 'detective', 'thriller', 'crime', 'suspenseful', 'suspense',],
    'dark': ['dark fiction', 'horror', 'tragedy', 'death', 'violence', 'psychological', 'gothic',],
    'lighthearted': ['humor', 'comedy', 'funny', 'satire', 'parody', 'lighthearted',],
    'thought_provoking': ['philosophy', 'social issues', 'politics', 'psychology', 'science', 'intellectual', 'cultural', 'human behavior',],
  };


  static const Map<String, List<String>> experienceKeywords = {
    'fast_paced': ['action', 'adventure', 'thrillers', 'suspense',],
    'slow_burn': ['romance', 'literary fiction', 'relationships', 'character development',],
    'character_driven': ['character development', 'family relationships', 'friendship', 'psychological fiction',],
    'plot_heavy': ['mystery', 'detective', 'thrillers', 'adventure', 'crime fiction',],
    'immersive_world_building': ['fantasy', 'science fiction', 'world building', 'mythology','magic',],
  };

  static const Map<String, List<String>> themeKeywords = {
    'found_family': ['found family', 'friendship', 'family relationships',],
    'enemies_to_lovers': ['enemies to lovers', 'romance', 'love stories',],
    'redemption': ['redemption', 'forgiveness', 'personal growth',],
    'coming_of_age': ['coming of age', 'young adults', 'adolescence', 'growing up',],
    'time_travel': ['time travel', 'time paradoxes', 'alternate histories',],
    'survival': ['survival', 'wilderness survival', 'disasters',],
    'revenge': ['revenge', 'vengeance', 'justice', 'retribution',],
    'chosen_one': ['chosen ones', 'prophecies', 'fantasy', 'chosen',],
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
  }){
    if (limit <= 0){
      return [];
    }

    // Determine which books are eligible for recommendation
    final candidates = _getCandidates(
      answers: answers,
      TBRList: TBRList,
      discoveryList: discoveryList,
      allSavedBooksIDs: allSavedBooksIDs,
    );

    // TODO: Score each canidate
    final recommendations = candidates.map((book){return _scoreBook(book, answers);}).toList();

    // Highest scoring books appear first

    // Use title as a tiebreaker for books with the same score

    // return only the limit of recommendations requested
  }

  // TODO: Candidate selection logic
  static List<Book> _getCandidates({
    required QuizAnswers answers,
    required List<Book> TBRList,
    required List<Book> discoveryList,
    required Set<String> allSavedBooksIDs,
  }){
    late List<Book> candidates;

  }

  // TODO: Book Scoring

  // TODO: Subject Matching

  // TODO: Length Matching

  // TODO: String Normalization
}