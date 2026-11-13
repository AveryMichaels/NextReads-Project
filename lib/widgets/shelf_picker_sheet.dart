import 'package:flutter/material.dart';

import '../models/book.dart';
import '../models/shelf_entry.dart';
import '../services/library_service.dart';

// Icon for each shelf, shared across screens.
IconData shelfIcon(ShelfStatus status) => switch (status) {
      ShelfStatus.wantToRead => Icons.bookmark_add_outlined,
      ShelfStatus.currentlyReading => Icons.auto_stories_outlined,
      ShelfStatus.read => Icons.check_circle_outline,
    };

// Bottom sheet that lets the user put the book on a shelf (or remove it), then
// performs the write and shows a confirmation snackbar.

// Can be reused, e.g. an "Add to library" button on the Book Info
// page: `showShelfPicker(context, book, current: entry?.status)`.
Future<void> showShelfPicker(
  BuildContext context,
  Book book, {
  ShelfStatus? current,
}) async {
  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final status in ShelfStatus.values)
            ListTile(
              leading: Icon(shelfIcon(status)),
              title: Text(status.label),
              trailing: status == current ? const Icon(Icons.check) : null,
              selected: status == current,
              onTap: () => Navigator.pop(context, _Choice(status)),
            ),
          if (current != null) ...[
            const Divider(),
            ListTile(
              leading: Icon(Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error),
              title: Text('Remove from library',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.error)),
              onTap: () => Navigator.pop(context, const _Choice(null)),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  if (choice == null || !context.mounted) return;
  if (choice.status == current) return;

  final messenger = ScaffoldMessenger.of(context);
  try {
    if (choice.status == null) {
      await LibraryService.instance.removeFromShelf(book.id);
      messenger.showSnackBar(
          SnackBar(content: Text('Removed “${book.title}”')));
    } else {
      await LibraryService.instance.addToShelf(book, choice.status!);
      messenger.showSnackBar(SnackBar(
          content: Text('Added to ${choice.status!.label}')));
    }
  } catch (e) {
    messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't update your library. Try again.")));
  }
}

class _Choice {
  final ShelfStatus? status; // null = remove
  const _Choice(this.status);
}
