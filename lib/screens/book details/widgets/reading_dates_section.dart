import 'package:flutter/material.dart';

import '../../../models/shelf_entry.dart';
import 'book_info_section_card.dart';

class ReadingDatesSection extends StatelessWidget {
  final ShelfEntry entry;
  final ValueChanged<DateTime?> onStartedDateSelected;
  final ValueChanged<DateTime?>? onFinishedDateSelected;
  final VoidCallback? onClearStartedDate;
  final VoidCallback? onClearFinishedDate;

  const ReadingDatesSection({
    super.key,
    required this.entry,
    required this.onStartedDateSelected,
    required this.onFinishedDateSelected,
    required this.onClearStartedDate,
    required this.onClearFinishedDate,
  });

  @override
  Widget build(BuildContext context) {
    final isReading = entry.status == ShelfStatus.currentlyReading;
    final isRead = entry.status == ShelfStatus.read;

    if (!isReading && !isRead) {
      return const SizedBox.shrink();
    }

    return BookInfoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BookInfoSectionTitle(
            title: 'Reading Dates',
            icon: Icons.calendar_month_outlined,
          ),
          const SizedBox(height: 8),
          _DateRow(
            label: 'Started reading',
            date: entry.startedAt,
            onSelected: onStartedDateSelected,
            onClear: onClearStartedDate,
          ),
          if (isRead) ...[
            const Divider(height: 24),
            _DateRow(
              label: 'Finished reading',
              date: entry.finishedAt,
              onSelected: onFinishedDateSelected!,
              onClear: onClearFinishedDate,
            ),
          ],
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final DateTime? date;
  final ValueChanged<DateTime?> onSelected;
  final VoidCallback? onClear;

  const _DateRow({
    required this.label,
    required this.date,
    required this.onSelected,
    required this.onClear,
  });

  String _formatDate(BuildContext context, DateTime? value) {
    if (value == null) return 'Not set';
    return MaterialLocalizations.of(context).formatMediumDate(value);
  }

  Future<void> _chooseDate(BuildContext context) async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: date ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 5),
    );

    if (selected != null) {
      onSelected(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(
                _formatDate(context, date),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (onClear != null)
          IconButton(
            tooltip: 'Clear date',
            onPressed: onClear,
            icon: const Icon(Icons.close),
          ),
        OutlinedButton(
          onPressed: () => _chooseDate(context),
          child: Text(date == null ? 'Choose date' : 'Change'),
        ),
      ],
    );
  }
}
