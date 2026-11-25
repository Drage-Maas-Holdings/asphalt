import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../claim_pack.dart';
import '../device.dart';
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
    required this.onBack,
    required this.onEdit,
  });

  final Claim claim;
  final ApiClient api;
  final Device device;
  final SaveClaim save;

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
      if (mounted) _show(error);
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
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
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

  void _show(ApiException error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error.status == 0 ? error.title : error.detail ?? error.toString(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final claim = widget.claim;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('header-back'),
          tooltip: 'Back',
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Ready to submit'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Your claim is ready.', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(claim.reference, style: theme.textTheme.titleLarge),
                  const Divider(height: 24),
                  Text(_footer(claim), style: theme.textTheme.bodySmall),
                  if (claim.status == 'ready')
                    TextButton(
                      onPressed: _return,
                      child: const Text('Return to claim details'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _showPdf(share: false),
                  child: const Text('View'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _showPdf(share: true),
                  child: const Text('Share'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Next steps', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final line in _nextSteps)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(line)),
                ],
              ),
            ),
          if (claim.status == 'ready' || claim.status == 'submitted')
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton(
                onPressed: () =>
                    _move(claim.status == 'ready' ? 'submitted' : 'closed'),
                child: Text(
                  claim.status == 'ready' ? 'I sent it' : 'Mark complete',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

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
