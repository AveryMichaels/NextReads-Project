import 'package:flutter/material.dart';

import '../../app_routes.dart';
import '../../models/shelf_entry.dart';
import '../../services/library_service.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/shelf_picker_sheet.dart';

// Full list for one shelf: Books read, Currently reading, or Want to read.
// Opened from the dashboard's stat tiles and "See all" links.
class ShelfScreen extends StatefulWidget {
  final ShelfStatus status;
  const ShelfScreen({super.key, required this.status});

  @override
  State<ShelfScreen> createState() => _ShelfScreenState();
}

class _ShelfScreenState extends State<ShelfScreen> {
  late final Stream<List<ShelfEntry>> _shelf;

  @override
  void initState() {
    super.initState();
    _shelf = LibraryService.instance.watchShelf(widget.status);
  }

  Future<void> _remove(ShelfEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    await LibraryService.instance.removeFromShelf(entry.book.id);
    messenger.showSnackBar(SnackBar(
      content: Text('Removed “${entry.book.title}”'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => LibraryService.instance.restore(entry),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isWantToRead = widget.status == ShelfStatus.wantToRead;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.status.label),
        actions: [
          IconButton(
            tooltip: 'Add books',
            icon: const Icon(Icons.add),
            onPressed: () => AppNav.openSearch(context),
          ),
        ],
      ),
      floatingActionButton: isWantToRead
          ? FloatingActionButton.extended(
              onPressed: () => AppNav.openQuiz(context),
              icon: const Icon(Icons.psychology_alt_outlined),
              label: const Text('Find my next read'),
            )
          : null,
      body: StreamBuilder<List<ShelfEntry>>(
        stream: _shelf,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text("Couldn't load this shelf.\n${snap.error}",
                textAlign: TextAlign.center));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snap.data!;
          if (entries.isEmpty) return _EmptyShelf(status: widget.status);

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(0, 8, 0, isWantToRead ? 96 : 24),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 92),
            itemBuilder: (context, i) => Dismissible(
              key: ValueKey(entries[i].book.id),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Theme.of(context).colorScheme.errorContainer,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const Icon(Icons.delete_outline),
              ),
              onDismissed: (_) => _remove(entries[i]),
              child: _ShelfTile(entry: entries[i]),
            ),
          );
        },
      ),
    );
  }
}

class _ShelfTile extends StatelessWidget {
  final ShelfEntry entry;
  const _ShelfTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = entry.progress;
    return InkWell(
      onTap: () => AppNav.openBookInfo(context, entry.book),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            BookCover(book: entry.book, width: 60),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(entry.book.authorText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                  if (entry.status == ShelfStatus.currentlyReading) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                          value: progress ?? 0, minHeight: 5),
                    ),
                  ],
                  if (entry.status == ShelfStatus.read &&
                      entry.rating != null) ...[
                    const SizedBox(height: 6),
                    Row(children: [
                      for (var s = 1; s <= 5; s++)
                        Icon(
                          s <= entry.rating! ? Icons.star : Icons.star_border,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                    ]),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Move to…',
              icon: const Icon(Icons.more_vert),
              onPressed: () =>
                  showShelfPicker(context, entry.book, current: entry.status),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyShelf extends StatelessWidget {
  final ShelfStatus status;
  const _EmptyShelf({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(shelfIcon(status), size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text('No books here yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => AppNav.openSearch(context),
              icon: const Icon(Icons.search),
              label: const Text('Search books'),
            ),
          ],
        ),
      ),
    );
  }
}
