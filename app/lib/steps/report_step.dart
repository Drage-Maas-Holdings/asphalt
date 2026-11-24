import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';

/// Step 4: the police case number, which is optional, and the insurer's name and policy
/// number. The flow saves them through the API on Next, so Back shows them again.
class ReportStep extends StatefulWidget {
  const ReportStep({
    super.key,
    required this.api,
    required this.claim,
    required this.onClaim,
    required this.locked,
  });

  final ApiClient api;
  final Claim claim;
  final ValueChanged<Claim> onClaim;

  /// A claim outside Draft cannot be edited, so the fields give way to their values.
  final bool locked;

  @override
  ReportStepState createState() => ReportStepState();
}

class ReportStepState extends State<ReportStep> {
  late final _policeCaseNumber = TextEditingController(
    text: widget.claim.policeCaseNumber,
  );
  late final _insurer = TextEditingController(text: widget.claim.insurerName);
  late final _policy = TextEditingController(text: widget.claim.policyNumber);
  bool _saving = false;

  @override
  void dispose() {
    _policeCaseNumber.dispose();
    _insurer.dispose();
    _policy.dispose();
    super.dispose();
  }

  /// Saves the report details on the claim, keeping the accident details it was given.
  /// Returns true when the API accepted them.
  Future<bool> save() async {
    if (_saving) return false;
    setState(() => _saving = true);
    try {
      final claim = await widget.api.updateClaim(
        widget.claim.id,
        occurredAt: widget.claim.occurredAt,
        location: widget.claim.location,
        incidentType: widget.claim.incidentType,
        description: widget.claim.description,
        policeCaseNumber: _policeCaseNumber.text.trim(),
        insurerName: _insurer.text.trim(),
        policyNumber: _policy.text.trim(),
      );
      widget.onClaim(claim);
      return true;
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.status == 0
                  ? error.title
                  : error.detail ?? error.toString(),
            ),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Was the police called?',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (widget.locked)
                  Text(
                    widget.claim.policeCaseNumber.isEmpty
                        ? 'No police case number'
                        : 'Police case number: '
                              '${widget.claim.policeCaseNumber}',
                  )
                else
                  TextField(
                    key: const Key('police-case-field'),
                    controller: _policeCaseNumber,
                    decoration: const InputDecoration(
                      labelText: 'Police case number (optional)',
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Who is your insurer?',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (widget.locked) ...[
                  Text(
                    widget.claim.insurerName.isEmpty
                        ? 'No insurer recorded'
                        : 'Insurer: ${widget.claim.insurerName}',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.claim.policyNumber.isEmpty
                        ? 'No policy number recorded'
                        : 'Policy number: ${widget.claim.policyNumber}',
                  ),
                ] else ...[
                  TextField(
                    key: const Key('insurer-field'),
                    controller: _insurer,
                    decoration: const InputDecoration(labelText: 'Insurer'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('policy-field'),
                    controller: _policy,
                    decoration: const InputDecoration(
                      labelText: 'Policy number',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
