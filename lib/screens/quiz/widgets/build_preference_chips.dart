import 'package:flutter/material.dart';

class BuildPreferenceChips extends StatelessWidget {
  final Map<String, String> options;
  final Set<String> selection;
  final ValueChanged<String> onSelected;

  const BuildPreferenceChips({
    super.key,
    required this.options,
    required this.selection,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pick all that fit',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options.entries)
              FilterChip(
                label: Text(option.value),
                selected: selection.contains(option.key),
                showCheckmark: true,
                onSelected: (_) => onSelected(option.key),
              ),
          ],
        ),
      ],
    );
  }
}
