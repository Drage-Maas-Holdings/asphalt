import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../journey/item_form.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// Step 4, cover and checklist: the police report and policy details, changed through one
/// Edit form, and the readiness checklist the API's `missing` drives.
class CoverStep extends StatelessWidget {
  const CoverStep({
    super.key,
    required this.claim,
    required this.saved,
    required this.api,
    required this.save,
    required this.onBack,
    required this.onNext,
    required this.onOpenStep,
  });

  final Claim? claim;
  final bool saved;
  final ApiClient api;
  final SaveClaim save;
  final VoidCallback onBack;
  final VoidCallback onNext;

  /// Opens the step that answers a missing item.
  final ValueChanged<ClaimStep> onOpenStep;

  /// Opens the cover details form, prefilled, with all three values optional. Save writes
  /// them with the claim's accident details kept, through the journey's one save.
  Future<void> _edit(BuildContext context, Claim claim) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemForm(
          title: 'Edit cover details',
          fields: [
            ItemField(
              label: 'Police case reference',
              key: const Key('police-case-field'),
              initialValue: claim.policeCaseNumber,
            ),
            ItemField(
              label: 'Insurer',
              key: const Key('insurer-field'),
              initialValue: claim.insurerName,
            ),
            ItemField(
              label: 'Policy number',
              key: const Key('policy-field'),
              initialValue: claim.policyNumber,
            ),
          ],
          onSave: (values) => save(
            () => api.updateClaim(
              claim.id,
              occurredAt: claim.occurredAt,
              location: claim.location,
              incidentType: claim.incidentType,
              description: claim.description,
              policeCaseNumber: values['Police case reference']!,
              insurerName: values['Insurer']!,
              policyNumber: values['Policy number']!,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final claim = this.claim;
    final missing = claim?.missing ?? const <String>[];
    return StepFrame(
      step: ClaimStep.cover,
      claim: claim,
      saved: saved,
      onBack: onBack,
      action: FilledButton(
        onPressed: onNext,
        child: ActionLabel(ClaimStep.cover.button),
      ),
      footer: Text(
        'Your progress is saved automatically',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 11,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Connect the official records and clear the last item before review.',
          ),
          const SizedBox(height: 20),
          _CoverCard(
            title: 'Police report',
            rows: [('Police case reference', claim?.policeCaseNumber ?? '')],
          ),
          const SizedBox(height: 12),
          _CoverCard(
            title: 'Policy details',
            rows: [
              ('Insurer', claim?.insurerName ?? ''),
              ('Policy number', claim?.policyNumber ?? ''),
            ],
          ),
          if (claim != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _edit(context, claim),
                child: const Text('Edit'),
              ),
            ),
          const SizedBox(height: 20),
          Text('Checklist', style: Theme.of(context).textTheme.titleMedium),
          for (final item in readinessItems)
            ListTile(
              key: Key('checklist-${item.missing}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                missing.contains(item.missing)
                    ? Icons.radio_button_unchecked
                    : Icons.check_circle,
              ),
              title: Text(item.label),
            ),
          if (claim != null && missing.isNotEmpty)
            TextButton(
              onPressed: () => onOpenStep(resumeStep(claim)),
              child: const Text('Resolve outstanding item'),
            ),
        ],
      ),
    );
  }
}

/// One read-only card of the cover details: a heading and a label and value per row. A value
/// the claim has not recorded reads "Not added".
class _CoverCard extends StatelessWidget {
  const _CoverCard({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final (label, value) in rows) ...[
              Text(label, style: theme.textTheme.bodySmall),
              Text(value.isEmpty ? 'Not added' : value),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
