import 'package:material_ui/material_ui.dart';

import '../claim.dart';
import 'steps.dart';

/// The frame every step uses: the claim header with the back arrow, the step's place and
/// heading, a scrolling body, and the step's action button fixed at the bottom. Only step 4
/// shows the saved line under the button.
class StepFrame extends StatelessWidget {
  const StepFrame({
    super.key,
    required this.step,
    required this.claim,
    required this.saved,
    required this.onBack,
    required this.action,
    required this.body,
  });

  final ClaimStep step;
  final Claim? claim;

  /// Whether the last save succeeded, which shows the "Saved" badge.
  final bool saved;

  final VoidCallback onBack;

  /// The step's one action button, in the bar below the body.
  final Widget action;

  final Widget body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
          child: Row(
            children: [
              IconButton(
                key: const Key('header-back'),
                tooltip: 'Back',
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      claim == null ? 'New claim' : 'Claim',
                      style: theme.textTheme.titleMedium,
                    ),
                    if (claim != null)
                      Text(claim!.reference, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (saved)
                Text(
                  'Saved',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Step ${step.number} of 5',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              Text(step.subtitle, style: theme.textTheme.bodyMedium),
              Text(step.title, style: theme.textTheme.headlineSmall),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: body,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: action,
        ),
        if (step == ClaimStep.cover)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Your progress is saved automatically',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
