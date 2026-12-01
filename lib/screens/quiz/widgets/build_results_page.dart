import 'package:flutter/material.dart';

class BuildResultPage extends StatelessWidget {
  final bool busy;
  final VoidCallback onEdit;
  final Widget recommendations;

  const BuildResultPage({
    super.key,
    required this.busy,
    required this.onEdit,
    required this.recommendations,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                scheme.primary,
                scheme.tertiary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: scheme.onPrimary,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  busy
                      ? 'Your next reads are on their way…'
                      : 'Your picks are in!',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: busy ? null : onEdit,
            icon: const Icon(Icons.tune),
            label: const Text('Edit my answers'),
          ),
        ),
        const SizedBox(height: 4),
        recommendations,
      ],
    );
  }
}
