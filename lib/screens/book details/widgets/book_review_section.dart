import 'package:flutter/material.dart';

import '../../../models/shelf_entry.dart';
import 'book_info_section_card.dart';

class BookReviewSection extends StatelessWidget {
  final ShelfEntry entry;
  final int? selectedRating;
  final ValueChanged<int> onRatingSelected;
  final TextEditingController reviewController;
  final FocusNode reviewFocus;
  final bool isSaving;
  final VoidCallback onSave;

  const BookReviewSection({
    super.key,
    required this.entry,
    required this.selectedRating,
    required this.onRatingSelected,
    required this.reviewController,
    required this.reviewFocus,
    required this.isSaving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final canReview = entry.status == ShelfStatus.read;
    final rating = selectedRating ?? entry.rating ?? 0;

    return BookInfoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BookInfoSectionTitle(
            title: 'My Review',
            icon: Icons.rate_review_outlined,
          ),
          const SizedBox(height: 12),
          if (!canReview) ...[
            const Text('Finish reading this book before leaving a review.'),
            const SizedBox(height: 8),
            Text(
              'Once you mark this book as Read, you can give it a rating and write your thoughts.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else ...[
            const Text('Your rating'),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (index) {
                final starRating = index + 1;
                final selected = rating >= starRating;

                return IconButton(
                  onPressed: () => onRatingSelected(starRating),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 42,
                  ),
                  icon: Icon(
                    selected ? Icons.star : Icons.star_border,
                    color: selected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline,
                    size: 30,
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reviewController,
              focusNode: reviewFocus,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'Your thoughts',
                hintText: 'What did you think of this book?',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isSaving ? null : onSave,
                child: isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Review'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
