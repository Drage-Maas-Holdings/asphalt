import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../device.dart';

/// Step 3: the accident photographs, the witnesses and where the dashcam footage is kept.
/// Each one is added to the claim straight away, and a refused photograph shows the API's
/// reason.
class EvidenceStep extends StatefulWidget {
  const EvidenceStep({
    super.key,
    required this.api,
    required this.device,
    required this.claim,
    required this.onClaim,
    required this.locked,
  });

  final ApiClient api;
  final Device device;
  final Claim claim;
  final ValueChanged<Claim> onClaim;

  /// A claim outside Draft cannot be edited, so the add controls stay hidden.
  final bool locked;

  @override
  State<EvidenceStep> createState() => _EvidenceStepState();
}

class _EvidenceStepState extends State<EvidenceStep> {
  final _witness = TextEditingController();
  final _dashcam = TextEditingController();
  final _thumbnails = <String, Future<Uint8List>>{};
  bool _addingPhoto = false;
  bool _addingWitness = false;
  bool _addingDashcam = false;

  @override
  void dispose() {
    _witness.dispose();
    _dashcam.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    if (_addingPhoto) return;
    final photo = await widget.device.pickPhoto();
    if (photo == null || !mounted) return;
    setState(() => _addingPhoto = true);
    try {
      final claim = await widget.api.addPhoto(
        widget.claim.id,
        photo.bytes,
        photo.contentType,
      );
      widget.onClaim(claim);
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _addingPhoto = false);
    }
  }

  Future<void> _addWitness() async {
    final name = _witness.text.trim();
    if (_addingWitness || name.isEmpty) return;
    setState(() => _addingWitness = true);
    try {
      final claim = await widget.api.addPerson(
        widget.claim.id,
        role: 'witness',
        name: name,
      );
      _witness.clear();
      widget.onClaim(claim);
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _addingWitness = false);
    }
  }

  Future<void> _addDashcam() async {
    final description = _dashcam.text.trim();
    if (_addingDashcam || description.isEmpty) return;
    setState(() => _addingDashcam = true);
    try {
      final claim = await widget.api.addDashcamRef(
        widget.claim.id,
        description: description,
      );
      _dashcam.clear();
      widget.onClaim(claim);
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _addingDashcam = false);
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
    final photos = widget.claim.photos;
    final witnesses = widget.claim.people.where((p) => p.role == 'witness');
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
                  'Photographs of the accident',
                  style: theme.textTheme.titleMedium,
                ),
                if (photos.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    photos.length == 1
                        ? '1 photograph'
                        : '${photos.length} photographs',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final photo in photos) _thumbnail(photo)],
                  ),
                ],
                const SizedBox(height: 16),
                if (!widget.locked)
                  FilledButton(
                    onPressed: _addingPhoto ? null : _addPhoto,
                    child: const Text('Add photograph'),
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
                Text('Witnesses', style: theme.textTheme.titleMedium),
                if (!widget.locked) ...[
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('witness-name-field'),
                    controller: _witness,
                    decoration: const InputDecoration(
                      labelText: 'Witness name',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _addingWitness ? null : _addWitness,
                    child: const Text('Add witness'),
                  ),
                ],
                for (final witness in witnesses) ...[
                  const SizedBox(height: 16),
                  Text(witness.name, style: theme.textTheme.titleSmall),
                ],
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
                Text('Dashcam footage', style: theme.textTheme.titleMedium),
                if (!widget.locked) ...[
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('dashcam-field'),
                    controller: _dashcam,
                    decoration: const InputDecoration(
                      labelText: 'Where is the footage kept?',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _addingDashcam ? null : _addDashcam,
                    child: const Text('Add dashcam reference'),
                  ),
                ],
                for (final ref in widget.claim.dashcamRefs) ...[
                  const SizedBox(height: 16),
                  Text(ref.description, style: theme.textTheme.titleSmall),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// One photograph, downloaded through the API. A photograph that cannot be loaded shows
  /// its placeholder rather than stopping the step.
  Widget _thumbnail(Photo photo) {
    final future = _thumbnails.putIfAbsent(
      photo.id,
      () => widget.api.photoBytes(widget.claim.id, photo.id),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: FutureBuilder<Uint8List>(
        future: future,
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes == null) {
            return Container(
              width: 72,
              height: 72,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            );
          }
          return Image.memory(
            bytes,
            width: 72,
            height: 72,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => Container(
              width: 72,
              height: 72,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          );
        },
      ),
    );
  }
}
