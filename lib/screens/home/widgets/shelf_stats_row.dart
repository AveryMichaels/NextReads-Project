import 'package:flutter/material.dart';

import '../../../app_routes.dart';
import '../../../models/shelf_entry.dart';
import '../../../widgets/shelf_picker_sheet.dart';

// Three tiles: Read / Reading / Want to read (with live counts).
// Each opens that shelf's full list.
class ShelfStatsRow extends StatelessWidget {
  final Map<ShelfStatus, int> counts;
  final bool loading;

  const ShelfStatsRow({super.key, required this.counts, this.loading = false});

  static const _order = [
    ShelfStatus.read,
    ShelfStatus.currentlyReading,
    ShelfStatus.wantToRead,
  ];

  static String _shortLabel(ShelfStatus s) => switch (s) {
        ShelfStatus.read => 'Read',
        ShelfStatus.currentlyReading => 'Reading',
        ShelfStatus.wantToRead => 'Want to read',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final (i, status) in _order.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => AppNav.openShelf(context, status),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(shelfIcon(status),
                            size: 20, color: theme.colorScheme.primary),
                        const SizedBox(height: 8),
                        Text(
                          loading ? '–' : '${counts[status] ?? 0}',
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          _shortLabel(status),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
