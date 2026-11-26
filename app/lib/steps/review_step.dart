import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../claim_pack.dart';
import '../device.dart';

/// The review screen: what the API says is still missing, the claim pack's summary and
/// evidence list, and the actions that fit the claim's status.
class ReviewStep extends StatefulWidget {
  const ReviewStep({
    super.key,
    required this.api,
    required this.device,
    required this.claim,
    required this.onClaim,
    this.onBack,
  });

  final ApiClient api;
  final Device device;
  final Claim claim;
  final ValueChanged<Claim> onClaim;

  /// The journey gives a draft claim a Back to its policy question. A finished claim has no
  /// walk through the screens to return to, so it passes none.
  final VoidCallback? onBack;

  @override
  State<ReviewStep> createState() => _ReviewStepState();
}

class _ReviewStepState extends State<ReviewStep> {
  bool _busy = false;

  /// Moves the claim to [status] through the API, and shows its refusal when it says no.
  Future<void> _move(String status) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      widget.onClaim(await widget.api.moveClaim(widget.claim.id, status));
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Builds the pack from the claim and its photographs, then hands it to the share sheet.
  Future<void> _sharePack() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final photos = <Uint8List>[
        for (final photo in widget.claim.photos)
          await widget.api.photoBytes(widget.claim.id, photo.id),
      ];
      final bytes = await ClaimPack.of(widget.claim).toPdf(photos);
      if (!mounted) return;
      await widget.device.sharePdf(
        bytes,
        'asphalt-${widget.claim.reference}.pdf',
      );
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
    final pack = ClaimPack.of(widget.claim);
    final summary = ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusLabel(widget.claim.status),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                ..._actions(),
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
                  'What is still missing?',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (widget.claim.missing.isEmpty)
                  const Text('Nothing is missing.')
                else
                  for (final item in widget.claim.missing)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 6, right: 8),
                            child: Icon(Icons.circle, size: 6),
                          ),
                          Expanded(child: Text(item)),
                        ],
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
                for (final section in pack.sections) ...[
                  Text(section.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final line in section.lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(line),
                    ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ),
      ],
    );
    final onBack = widget.onBack;
    if (onBack == null) return summary;
    return Column(
      children: [
        Expanded(child: summary),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('back-button'),
                  onPressed: onBack,
                  child: const Text('Back'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The buttons the claim's status offers, and nothing it does not allow.
  List<Widget> _actions() {
    switch (widget.claim.status) {
      case 'draft':
        return [
          FilledButton(
            key: const Key('mark-ready-button'),
            onPressed: _busy ? null : () => _move('ready'),
            child: const Text('Mark ready'),
          ),
        ];
      case 'ready':
        return [
          FilledButton(
            key: const Key('make-pack-button'),
            onPressed: _busy ? null : _sharePack,
            child: const Text('Make claim pack'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('sent-button'),
            onPressed: _busy ? null : () => _move('submitted'),
            child: const Text('I sent it'),
          ),
          const SizedBox(height: 4),
          TextButton(
            key: const Key('edit-again-button'),
            onPressed: _busy ? null : () => _move('draft'),
            child: const Text('Edit again'),
          ),
        ];
      case 'submitted':
        return [
          FilledButton(
            key: const Key('make-pack-button'),
            onPressed: _busy ? null : _sharePack,
            child: const Text('Make claim pack'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('mark-complete-button'),
            onPressed: _busy ? null : () => _move('closed'),
            child: const Text('Mark complete'),
          ),
        ];
      default:
        return [
          FilledButton(
            key: const Key('make-pack-button'),
            onPressed: _busy ? null : _sharePack,
            child: const Text('Make claim pack'),
          ),
          const SizedBox(height: 16),
          const Text('This claim is complete.'),
        ];
    }
  }
}
