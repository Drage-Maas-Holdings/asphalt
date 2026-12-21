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
              claim.copyWith(
                policeCaseNumber: values['Police case reference']!,
                insurerName: values['Insurer']!,
                policyNumber: values['Policy number']!,
              ),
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
    final done = readinessItems
        .where((i) => !missing.contains(i.missing))
        .toList();
    final doneCount = done.length;
    final checklist = [
      ...done,
      ...readinessItems.where((i) => missing.contains(i.missing)),
    ];
    return StepFrame.step(
      step: ClaimStep.cover,
      claim: claim,
      saved: saved,
      onBack: onBack,
      action: FilledButton(
        key: const Key('next-button'),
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
          Text(
            'Connect the official records and clear the last item before review.',
            style: introStyle(context),
          ),
          const SizedBox(height: 20),
          SectionTitle(
            'Police details',
            actions: [
              if (claim != null)
                TitleAction(
                  'Edit',
                  () => _edit(context, claim),
                  key: const Key('edit-police-button'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _InfoCard(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ValueLine(
                      value: claim?.policeCaseNumber ?? '',
                      label: 'Police case reference',
                      valueSize: 14,
                    ),
                  ),
                  Icon(
                    Icons.shield_outlined,
                    size: 22,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionTitle(
            'Insurer & policy',
            actions: [
              if (claim != null)
                TitleAction(
                  'Edit',
                  () => _edit(context, claim),
                  key: const Key('edit-insurer-button'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _InfoCard(
            children: [
              _ValueLine(
                value: claim?.insurerName ?? '',
                label: 'Insurer',
                valueSize: 16,
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Policy ', style: _smallStyle(context)),
                  Flexible(
                    child: Text(
                      (claim?.policyNumber ?? '').isEmpty
                          ? 'Not added'
                          : claim!.policyNumber,
                      style: _smallStyle(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const SectionTitle('Claim checklist'),
          const SizedBox(height: 10),
          _InfoCard(
            children: [
              for (final (index, item) in checklist.indexed) ...[
                if (index == doneCount && index > 0)
                  const Divider(height: 21)
                else if (index > 0)
                  const SizedBox(height: 12),
                _ChecklistRow(
                  key: Key('checklist-${item.missing}'),
                  label: item.label,
                  done: index < doneCount,
                ),
              ],
            ],
          ),
          if (claim != null && missing.isNotEmpty) ...[
            const SizedBox(height: 10),
            Material(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: const Key('resume-card'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => onOpenStep(resumeStep(claim)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      'Resolve outstanding item',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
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

TextStyle _smallStyle(BuildContext context) => TextStyle(
  fontSize: 12,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

/// A bordered card with the theme's card shape and 14 px of padding.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    ),
  );
}

/// A recorded value as the main line with its small label under it. A value the claim has not
/// recorded reads "Not added".
class _ValueLine extends StatelessWidget {
  const _ValueLine({
    required this.value,
    required this.label,
    required this.valueSize,
  });

  final String value;
  final String label;
  final double valueSize;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value.isEmpty ? 'Not added' : value,
        style: TextStyle(fontSize: valueSize, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 2),
      Text(label, style: _smallStyle(context)),
    ],
  );
}

/// One checklist item: a done or missing icon and its label.
class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({super.key, required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          done ? Icons.check_circle : Icons.circle_outlined,
          size: 19,
          color: done ? scheme.primary : scheme.tertiary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: done ? null : scheme.tertiary,
            ),
          ),
        ),
      ],
    );
  }
}
