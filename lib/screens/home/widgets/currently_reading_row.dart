import 'package:flutter/material.dart';

import '../../../app_routes.dart';
import '../../../models/shelf_entry.dart';
import '../../../widgets/book_cover.dart';
import '../../../widgets/shelf_picker_sheet.dart';

// Horizontal list of in-progress books with a progress bar on each.
// Tapping a card opens the Book Info page, where progress is updated.
// Long press opens the shelf picker.
class CurrentlyReadingRow extends StatelessWidget {
  final List<ShelfEntry> entries;
  const CurrentlyReadingRow({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) => _ReadingCard(entry: entries[i]),
      ),
    );
  }
}

class _ReadingCard extends StatelessWidget {
  final ShelfEntry entry;
  const _ReadingCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = entry.progress;
    final total = entry.effectiveTotalPages;
    final width = (MediaQuery.sizeOf(context).width * 0.8).clamp(240.0, 340.0);

    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => AppNav.openBookInfo(context, entry.book),
          onLongPress: () =>
              showShelfPicker(context, entry.book, current: entry.status),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                BookCover(book: entry.book, width: 82),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(entry.book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(entry.book.authorText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                      const Spacer(),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress ?? 0,
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        total == null
                            ? 'Page ${entry.currentPage}'
                            : '${((progress ?? 0) * 100).round()}% · '
                                'p. ${entry.currentPage} of $total',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
