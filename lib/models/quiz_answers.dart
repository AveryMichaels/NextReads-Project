enum QuizSource{
  fromMyList,
  discoverNew,
}

enum BookLength{
  short,
  medium,
  long,
}

class QuizAnswers{
  final QuizSource source;
  final BookLength? length;

  // User can select multiple answers in each category so we use a set of strings to store answers
  final Set<String> genres;
  final Set<String> moods;
  final Set<String> readingExperiences;
  final Set<String> themes;

  const QuizAnswers({
    required this.source,
    this.genres = const {},
    this.moods = const {},
    this.readingExperiences = const {},
    this.themes = const {},
    this.length,
  });

  bool get hasPreferences =>
    genres.isNotEmpty ||
    moods.isNotEmpty ||
    readingExperiences.isNotEmpty ||
    themes.isNotEmpty ||
    length != null;

    /// Creates a new instance of [QuizAnswers] with the specified values.
    /// If a value is not provided, it will default to the current value.
    QuizAnswers copyWith({
      QuizSource? source,
      BookLength? length,
      Set<String>? genres,
      Set<String>? moods,
      Set<String>? readingExperiences,
      Set<String>? themes,
    }) {
      return QuizAnswers(
        source: source ?? this.source,
        length: length ?? this.length,
        genres: genres ?? this.genres,
        moods: moods ?? this.moods,
        readingExperiences: readingExperiences ?? this.readingExperiences,
        themes: themes ?? this.themes,
      );
    }
}