import 'package:flutter/material.dart';

import '../../../models/shelf_entry.dart';
import 'book_info_section_card.dart';

class ReadingProgressSection extends StatelessWidget {
  final ShelfEntry entry;
  final TextEditingController pageController;
  final FocusNode pageFocus;
  final bool isSaving;
  final VoidCallback onSave;

  const ReadingProgressSection({
    super.key,
    required this.entry,
    required this.pageController,
    required this.pageFocus,
    required this.isSaving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = entry.effectiveTotalPages;
    final progress = entry.progress;

    return BookInfoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BookInfoSectionTitle(
            title: 'Reading Progress',
            icon: Icons.trending_up,
          ),
          const SizedBox(height: 16),
          if (total != null && total > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress! * 100).round()}% complete',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${entry.currentPage} / $total pages',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (total == null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Page count is unavailable. You can still track your current page.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          TextField(
            controller: pageController,
            focusNode: pageFocus,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Current page',
              hintText: 'Enter your current page',
              suffixText: total == null ? null : 'of $total',
            ),
          ),
          const SizedBox(height: 12),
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
                  : const Text('Save Progress'),
            ),
          ),
        ],
      ),
    );
  }
}
