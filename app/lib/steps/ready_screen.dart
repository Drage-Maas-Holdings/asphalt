import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../claim_pack.dart';
import '../device.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// The Ready to submit screen: the claim pack card with its status footer, View and Share,
/// and the next steps that fit the claim's status.
class ReadyScreen extends StatefulWidget {
  const ReadyScreen({
    super.key,
    required this.claim,
    required this.api,
    required this.device,
    required this.save,
    required this.saved,
    required this.onBack,
    required this.onEdit,
  });

  final Claim claim;
  final ApiClient api;
  final Device device;
  final SaveClaim save;

  /// Whether the last save succeeded, which shows the "Saved" pill.
  final bool saved;

  /// The back arrow opens the home.
  final VoidCallback onBack;

  /// Opens step 1 after the claim has moved back to Draft.
  final VoidCallback onEdit;

  @override
  State<ReadyScreen> createState() => _ReadyScreenState();
}

class _ReadyScreenState extends State<ReadyScreen> {
  bool _busy = false;

  /// Builds the pack from the claim and its photographs, then opens it in the preview or
  /// hands it to the share sheet.
  Future<void> _showPdf({required bool share}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final claim = widget.claim;
    try {
      final photos = <Uint8List>[
        for (final photo in claim.photos)
          await widget.api.photoBytes(claim.id, photo.id),
      ];
      final bytes = await ClaimPack.of(claim).toPdf(photos);
      if (!mounted) return;
      final filename = 'asphalt-${claim.reference}.pdf';
      if (share) {
        await widget.device.sharePdf(bytes, filename);
      } else {
        await widget.device.viewPdf(context, bytes, filename);
      }
    } on ApiException catch (error) {
      if (mounted) showApiError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Moves the claim to [status] through the journey's save, which redraws this screen with
  /// the claim the API answers.
  Future<void> _move(String status) async {
    final claim = widget.claim;
    await widget.save(() => widget.api.moveClaim(claim.id, status));
  }

  /// Asks before moving the claim back to Draft, then opens step 1 with its saved answers.
  Future<void> _return() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit this claim?'),
        actions: [
          TextButton(
            key: const Key('cancel-edit-button'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm-edit-button'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Edit claim'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final claim = widget.claim;
    final moved = await widget.save(
      () => widget.api.moveClaim(claim.id, 'draft'),
    );
    if (moved && mounted) widget.onEdit();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final claim = widget.claim;
    final ready = claim.status == 'ready';
    return Scaffold(
      body: SafeArea(
        child: StepFrame(
          title: 'Claim pack',
          labels: const ['All steps complete'],
          filled: 5,
          claim: claim,
          saved: widget.saved,
          onBack: widget.onBack,
          action: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('view-pack-button'),
                  onPressed: _busy ? null : () => _showPdf(share: false),
                  child: const Text('View'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('share-pack-button'),
                  onPressed: _busy ? null : () => _showPdf(share: true),
                  child: const Text('Share'),
                ),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ready) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.verified_user,
                        size: 44,
                        color: scheme.primary,
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'Your claim is ready.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'Everything is together, checked and ready for your insurer.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.description_outlined,
                              size: 22,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Claim pack \u00b7 ${claim.reference}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _pillLabels[claim.status] ??
                              statusLabel(claim.status),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _footer(claim),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (ready) ...[
                        const SizedBox(height: 14),
                        InkWell(
                          key: const Key('edit-claim-button'),
                          onTap: _return,
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 17,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'Return to claim details',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const SectionTitle('Next steps'),
              const SizedBox(height: 10),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (final line in _nextSteps)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: line == _nextSteps.last ? 0 : 10,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 18,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  line,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (ready || claim.status == 'submitted')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton(
                    key: Key(ready ? 'sent-button' : 'mark-complete-button'),
                    onPressed: () => _move(ready ? 'submitted' : 'closed'),
                    child: Text(ready ? 'I sent it' : 'Mark complete'),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pack card's status pill. A Ready claim reads "Ready to submit"; the others use the
/// status label.
const _pillLabels = {'ready': 'Ready to submit'};

/// The card's status line: when the claim reached its status, and its reference.
String _footer(Claim claim) =>
    '${_footerLabels[claim.status] ?? statusLabel(claim.status)} '
    '${formatClaimDate(claim.updatedAt)} · ${claim.reference}';

const _footerLabels = {
  'ready': 'Ready since',
  'submitted': 'Sent',
  'closed': 'Complete',
};

/// The three lines of guidance under "Next steps".
const _nextSteps = [
  'Download your pack',
  "Send it through your insurer's preferred channel",
  'This app has not submitted your claim',
];
