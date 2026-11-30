import 'package:flutter/material.dart';

import '../../../models/book.dart';
import '../../../services/open_library_service.dart';
import 'book_info_section_card.dart';

class BookDescriptionSection extends StatelessWidget {
  final Future<WorkDetails> detailsFuture;
  final Book book;
  final VoidCallback onRetry;

  const BookDescriptionSection({
    super.key,
    required this.detailsFuture,
    required this.book,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WorkDetails>(
      future: detailsFuture,
      builder: (context, snapshot) {
        final theme = Theme.of(context);

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const BookInfoSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookInfoSectionTitle(
                  title: 'About This Book',
                  icon: Icons.description_outlined,
                ),
                SizedBox(height: 16),
                Center(child: CircularProgressIndicator()),
              ],
            ),
          );
        }

        if (snapshot.hasError) {
          return BookInfoSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BookInfoSectionTitle(
                  title: 'About This Book',
                  icon: Icons.description_outlined,
                ),
                const SizedBox(height: 10),
                Text(
                  'The description could not be loaded.',
                  style: theme.textTheme.bodyMedium,
                ),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ],
            ),
          );
        }

        final details = snapshot.data;
        final description = details?.description?.trim();
        final subjects = details?.subjects.isNotEmpty == true
            ? details!.subjects
            : book.subjects;

        return BookInfoSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BookInfoSectionTitle(
                title: 'About This Book',
                icon: Icons.description_outlined,
              ),
              const SizedBox(height: 12),
              if (description != null && description.isNotEmpty)
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                )
              else
                Text(
                  'No description is available for this book yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (subjects.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Genres & Subjects',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: subjects.take(15).map((subject) {
                    return Chip(
                      label: Text(subject),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
