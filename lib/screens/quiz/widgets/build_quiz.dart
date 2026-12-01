
import 'package:flutter/material.dart';

class BuildQuiz extends StatelessWidget {
  final int currentStep;
  final int stepCount;
  final bool busy;
  final bool loadingLibrary;
  final String? error;
  final Widget question;

  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onGetResults;

  const BuildQuiz({
    super.key,
    required this.currentStep,
    required this.stepCount,
    required this.busy,
    required this.loadingLibrary,
    required this.error,
    required this.question,
    required this.onBack,
    required this.onNext,
    required this.onGetResults,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLastStep = currentStep == stepCount - 1;

    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NEXTREADS MATCHMAKER',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onPrimary.withValues(
                                  alpha: 0.8,
                                ),
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Let’s find your next favorite!',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Six quick questions, hundreds of possibilities!',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onPrimary.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.auto_awesome,
                        color: scheme.onPrimary.withValues(alpha: 0.9),
                        size: 38,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'QUESTION ${currentStep + 1} OF $stepCount',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      '${((currentStep + 1) / stepCount * 100).round()}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: (currentStep + 1) / stepCount,
                    minHeight: 8,
                    backgroundColor: scheme.primary.withValues(
                      alpha: 0.12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: question,
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                error!,
                style: TextStyle(color: scheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: currentStep == 0 ? null : onBack,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: busy || (isLastStep && loadingLibrary)
                        ? null
                        : isLastStep
                            ? onGetResults
                            : onNext,
                    icon: Icon(
                      isLastStep
                          ? Icons.auto_awesome
                          : Icons.arrow_forward,
                    ),
                    label: Text(
                      isLastStep
                          ? 'Get my results'
                          : 'Next question',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (loadingLibrary)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Getting your library ready…'),
            ),
        ],
      ),
    );
  }
}
