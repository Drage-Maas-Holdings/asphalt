import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../claim_pack.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// Step 5, review claim: the claim pack's summary, the declaration tick box and the move to
/// Ready. The button stays off until the API says nothing is missing and the box is ticked.
class ReviewStep extends StatefulWidget {
  const ReviewStep({
    super.key,
    required this.claim,
    required this.saved,
    required this.api,
    required this.save,
    required this.onBack,
  });

  final Claim? claim;
  final bool saved;
  final ApiClient api;
  final SaveClaim save;
  final VoidCallback onBack;

  @override
  State<ReviewStep> createState() => _ReviewStepState();
}

class _ReviewStepState extends State<ReviewStep> {
  /// The declaration is a guard in this screen only; the API never receives it.
  bool _confirmed = false;

  /// Moves the claim to Ready through the journey's save. The journey then shows the Ready
  /// to submit screen, because the claim is no longer a draft.
  Future<void> _generate() async {
    final claim = widget.claim;
    if (claim == null) return;
    await widget.save(() => widget.api.moveClaim(claim.id, 'ready'));
  }

  /// The line above the button: what stops it, or nothing once it can go.
  String? get _guard {
    final missing = widget.claim?.missing ?? const <String>[];
    if (missing.isNotEmpty) return 'Missing: ${missing.join(', ')}';
    if (!_confirmed) return 'Tick the declaration to continue';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final claim = widget.claim;
    final guard = _guard;
    final ready = claim != null && claim.missing.isEmpty && _confirmed;
    return StepFrame(
      step: ClaimStep.review,
      claim: claim,
      saved: widget.saved,
      onBack: widget.onBack,
      action: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (guard != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                guard,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
          FilledButton(
            onPressed: ready ? _generate : null,
            child: ActionLabel(ClaimStep.review.button),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Take a moment to check your details before creating your claim pack.',
          ),
          const SizedBox(height: 20),
          if (claim != null)
            for (final section in ClaimPack.of(claim).sections) ...[
              _SectionCard(section: section),
              const SizedBox(height: 12),
            ],
          Card(
            child: CheckboxListTile(
              key: const Key('declaration'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              value: _confirmed,
              onChanged: (value) => setState(() => _confirmed = value ?? false),
              title: const Text(
                'I confirm these details are accurate to the best of my knowledge.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One claim pack section as a card: its title and the lines it shows.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final ClaimPackSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(section.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final line in section.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(line),
              ),
          ],
        ),
      ),
    );
  }
}
