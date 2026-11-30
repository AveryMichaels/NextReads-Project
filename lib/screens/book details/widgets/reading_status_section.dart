import 'package:flutter/material.dart';

import '../../../models/shelf_entry.dart';
import 'book_info_section_card.dart';

class ReadingStatusSection extends StatelessWidget {
  final ShelfEntry? entry;
  final ValueChanged<ShelfStatus> onStatusSelected;

  const ReadingStatusSection({
    super.key,
    required this.entry,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    final currentStatus = entry?.status;

    return BookInfoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BookInfoSectionTitle(
            title: 'Your Reading Status',
            icon: Icons.bookmark_outline,
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ShelfStatus.values.map((status) {
              return ChoiceChip(
                label: Text(status.label),
                selected: currentStatus == status,
                avatar: Icon(
                  switch (status) {
                    ShelfStatus.wantToRead => Icons.bookmark_outline,
                    ShelfStatus.currentlyReading => Icons.menu_book,
                    ShelfStatus.read => Icons.check_circle_outline,
                  },
                  size: 18,
                ),
                onSelected: (_) => onStatusSelected(status),
              );
            }).toList(),
          ),
          if (entry == null) ...[
            const SizedBox(height: 12),
            Text(
              'Choose a status to add this book to your library.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
