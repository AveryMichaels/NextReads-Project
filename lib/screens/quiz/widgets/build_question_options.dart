
import 'package:flutter/material.dart';

import '../../../models/quiz_answers.dart';
import 'build_preference_chips.dart';

class BuildQuestionOptions extends StatelessWidget {
  final int currentStep;
  final QuizSource source;
  final BookLength? length;

  final Set<String> genres;
  final Set<String> moods;
  final Set<String> experiences;
  final Set<String> themes;

  final Map<String, String> genreOptions;
  final Map<String, String> moodOptions;
  final Map<String, String> experienceOptions;
  final Map<String, String> themeOptions;

  final Widget sourceOptions;

  final ValueChanged<QuizSource> onSourceChanged;
  final ValueChanged<String> onGenreSelected;
  final ValueChanged<String> onMoodSelected;
  final ValueChanged<String> onExperienceSelected;
  final ValueChanged<String> onThemeSelected;
  final ValueChanged<BookLength?> onLengthChanged;

  const BuildQuestionOptions({
    super.key,
    required this.currentStep,
    required this.source,
    required this.length,
    required this.genres,
    required this.moods,
    required this.experiences,
    required this.themes,
    required this.genreOptions,
    required this.moodOptions,
    required this.experienceOptions,
    required this.themeOptions,
    required this.sourceOptions,
    required this.onSourceChanged,
    required this.onGenreSelected,
    required this.onMoodSelected,
    required this.onExperienceSelected,
    required this.onThemeSelected,
    required this.onLengthChanged,
  });

  static String _lengthLabel(BookLength length) => switch (length) {
        BookLength.short => 'Short',
        BookLength.medium => 'Medium',
        BookLength.long => 'Long',
      };

  @override
  Widget build(BuildContext context) {
    switch (currentStep) {
      case 0:
        return sourceOptions;

      case 1:
        return BuildPreferenceChips(
          options: genreOptions,
          selection: genres,
          onSelected: onGenreSelected,
        );

      case 2:
        return BuildPreferenceChips(
          options: moodOptions,
          selection: moods,
          onSelected: onMoodSelected,
        );

      case 3:
        return BuildPreferenceChips(
          options: experienceOptions,
          selection: experiences,
          onSelected: onExperienceSelected,
        );

      case 4:
        return BuildPreferenceChips(
          options: themeOptions,
          selection: themes,
          onSelected: onThemeSelected,
        );

      default:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final bookLength in BookLength.values)
              ChoiceChip(
                avatar: Icon(
                  length == bookLength
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  size: 18,
                ),
                label: Text(_lengthLabel(bookLength)),
                selected: length == bookLength,
                onSelected: (_) {
                  onLengthChanged(
                    length == bookLength ? null : bookLength,
                  );
                },
              ),
            ChoiceChip(
              avatar: Icon(
                length == null
                    ? Icons.check_circle
                    : Icons.all_inclusive,
                size: 18,
              ),
              label: const Text('Any length'),
              selected: length == null,
              onSelected: (_) => onLengthChanged(null),
            ),
          ],
        );
    }
  }
}
