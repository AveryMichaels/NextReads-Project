import 'package:flutter/material.dart';

import '../../../app_routes.dart';
import '../../../models/book.dart';
import '../../../models/shelf_entry.dart';
import '../../../widgets/book_cover.dart';
import '../../../widgets/shelf_picker_sheet.dart';

// Horizontal strip of covers. 
// Tapping a cover opens the Book Info.
// long press opens the shelf picker.
// Books already in the library get a small shelf badge.
class BookRow extends StatelessWidget {
  final List<Book> books;
  final Map<String, ShelfStatus> statusById;

  const BookRow({super.key, required this.books, this.statusById = const {}});

  static const double _coverWidth = 104;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: _coverWidth * 1.5 + 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: books.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final book = books[i];
          final status = statusById[book.id];
          return SizedBox(
            width: _coverWidth,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => AppNav.openBookInfo(context, book),
              onLongPress: () =>
                  showShelfPicker(context, book, current: status),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      BookCover(book: book, width: _coverWidth),
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: _ShelfBadge(book: book, status: status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge),
                  Text(book.authorText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ShelfBadge extends StatelessWidget {
  final Book book;
  final ShelfStatus? status;
  const _ShelfBadge({required this.book, required this.status});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final saved = status != null;
    return Material(
      color: saved ? scheme.primary : Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => showShelfPicker(context, book, current: status),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            saved ? shelfIcon(status!) : Icons.add,
            size: 16,
            color: saved ? scheme.onPrimary : scheme.primary,
          ),
        ),
      ),
    );
  }
}
