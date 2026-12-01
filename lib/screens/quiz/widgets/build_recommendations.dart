
import 'package:flutter/material.dart';

import '../../../models/book_recommendation.dart';
import '../../../models/shelf_entry.dart';
import '../../../models/quiz_answers.dart';

class BuildRecommendations extends StatelessWidget {
  final bool busy;
  final String? error;
  final bool canRetry;
  final QuizSource source;

  final List<BookRecommendation> recommendations;
  final List<ShelfEntry> entries;

  final VoidCallback onRetry;

  final Widget Function(
    BookRecommendation recommendation,
    ShelfStatus? status,
  ) recommendationBuilder;

  final Widget Function(
    IconData icon,
    String message,
    Widget? action,
  ) messageBuilder;

  const BuildRecommendations({
    super.key,
    required this.busy,
    required this.error,
    required this.canRetry,
    required this.source,
    required this.recommendations,
    required this.entries,
    required this.onRetry,
    required this.recommendationBuilder,
    required this.messageBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (busy) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (error != null) {
      return messageBuilder(
        canRetry ? Icons.cloud_off_outlined : Icons.info_outline,
        error!,
        canRetry
            ? TextButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              )
            : null,
      );
    }

    if (recommendations.isEmpty) {
      final fromList = source == QuizSource.fromMyList;

      return messageBuilder(
        fromList ? Icons.bookmark_border : Icons.search_off,
        fromList
            ? 'Your Want-to-read list is empty. Add books to it or discover new books.'
            : 'No matching books found. Try different preferences.',
        null,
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
        for (final recommendation in recommendations)
          recommendationBuilder(
            recommendation,
            statusById[recommendation.book.id],
          ),
      ],
    );
  }
}
