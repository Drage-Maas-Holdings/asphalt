import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../device.dart';
import '../journey/item_form.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// Step 3, evidence: the photographs picked from the camera or the gallery, and the
/// witnesses and dashcam references added through their full-screen forms.
class EvidenceStep extends StatefulWidget {
  const EvidenceStep({
    super.key,
    required this.claim,
    required this.saved,
    required this.api,
    required this.device,
    required this.save,
    required this.onBack,
    required this.onNext,
  });

  final Claim? claim;
  final bool saved;
  final ApiClient api;
  final Device device;
  final SaveClaim save;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  State<EvidenceStep> createState() => _EvidenceStepState();
}

class _EvidenceStepState extends State<EvidenceStep> {
  /// Set before the source sheet opens, so a second tap opens no second picker.
  bool _addingPhoto = false;

  /// Asks Camera or Gallery, picks a photograph and saves it at once.
  Future<void> _addPhoto(Claim claim) async {
    if (_addingPhoto) return;
    setState(() => _addingPhoto = true);
    try {
      final source = await showModalBottomSheet<PhotoSource>(
        context: context,
        builder: (sheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                key: const Key('camera-option'),
                title: const Text('Camera'),
                onTap: () => Navigator.of(sheet).pop(PhotoSource.camera),
              ),
              ListTile(
                key: const Key('gallery-option'),
                title: const Text('Gallery'),
                onTap: () => Navigator.of(sheet).pop(PhotoSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (source == null || !mounted) return;
      final photo = await widget.device.pickPhoto(source);
      if (photo == null) return;
      await widget.save(
        () => widget.api.addPhoto(claim.id, photo.bytes, photo.contentType),
      );
    } finally {
      if (mounted) setState(() => _addingPhoto = false);
    }
  }

  /// Opens the witness form. Its Save writes through the journey's one save, so the claim
  /// and the Saved badge stay in step.
  Future<void> _addWitness(Claim claim) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemForm(
          title: 'Add witness',
          fields: const [
            ItemField(
              label: 'Name',
              key: Key('witness-name-field'),
              required: true,
            ),
            ItemField(
              label: 'Phone',
              key: Key('witness-phone-field'),
              keyboardType: TextInputType.phone,
            ),
          ],
          onSave: (values) => widget.save(
            () => widget.api.addPerson(
              claim.id,
              role: 'witness',
              name: values['Name']!,
              phone: values['Phone']!,
            ),
          ),
        ),
      ),
    );
  }

  /// Opens the dashcam reference form.
  Future<void> _addDashcamRef(Claim claim) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemForm(
          title: 'Add dashcam reference',
          fields: const [
            ItemField(
              label: 'Where is the footage kept?',
              key: Key('dashcam-description-field'),
              required: true,
            ),
          ],
          onSave: (values) => widget.save(
            () => widget.api.addDashcamRef(
              claim.id,
              description: values['Where is the footage kept?']!,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final claim = widget.claim;
    return StepFrame.step(
      step: ClaimStep.evidence,
      claim: claim,
      saved: widget.saved,
      onBack: widget.onBack,
      action: FilledButton(
        key: const Key('next-button'),
        onPressed: widget.onNext,
        child: ActionLabel(ClaimStep.evidence.button),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Keep everything that helps tell your side of the story in one place.',
            style: introStyle(context),
          ),
          const SizedBox(height: 14),
          _UploadBlock(
            key: const Key('add-photos-button'),
            onTap: claim == null ? null : () => _addPhoto(claim),
          ),
          if (claim != null && claim.photos.isNotEmpty) ...[
            const SizedBox(height: 18),
            const SectionTitle('Photographs'),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final photo in claim.photos)
                  KeyedSubtree(
                    key: ValueKey(photo.id),
                    child: _PhotoTile(
                      key: const Key('photo-tile'),
                      claimId: claim.id,
                      photo: photo,
                      api: widget.api,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          const SectionTitle('Witnesses & footage'),
          if (claim != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SquareAction(
                    key: const Key('add-witness-button'),
                    icon: Icons.person_add_alt_1,
                    label: 'Add witness',
                    onTap: () => _addWitness(claim),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SquareAction(
                    key: const Key('add-dashcam-button'),
                    icon: Icons.videocam_outlined,
                    label: 'Add dashcam reference',
                    onTap: () => _addDashcamRef(claim),
                  ),
                ),
              ],
            ),
          ],
          if (claim != null) ..._records(claim),
          const SizedBox(height: 18),
          const InfoBlock(
            icon: Icons.info_outline,
            title: 'Keep your original recordings',
            body:
                'The claim pack includes footage references. Keep original '
                'video files available for your insurer.',
          ),
        ],
      ),
    );
  }

  /// The witnesses and dashcam references in one card, with a divider between rows.
  List<Widget> _records(Claim claim) {
    final rows = <Widget>[
      for (final person in claim.people)
        if (person.role == 'witness')
          _RecordRow(
            icon: Icons.person_outline,
            title: person.name,
            caption: person.phone,
          ),
      for (final ref in claim.dashcamRefs)
        _RecordRow(
          icon: Icons.videocam,
          title: ref.description,
          caption: 'Dashcam reference',
        ),
    ];
    if (rows.isEmpty) return const [];
    return [
      const SizedBox(height: 10),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                ],
                row,
              ],
            ],
          ),
        ),
      ),
    ];
  }
}

/// The whole upload block is the tap target for adding photographs.
class _UploadBlock extends StatelessWidget {
  const _UploadBlock({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(14);
    return Material(
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.photo_camera_outlined,
                    size: 22,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Add accident & damage photos',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'JPG or PNG · Up to 8 MB each',
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A large square button with an icon over its label, for adding a witness or a dashcam
/// reference. It grows taller when a large font needs more lines.
class _SquareAction extends StatelessWidget {
  const _SquareAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// The widest a button gets, so it stays a sensible size on a wide screen.
  static const _maxSide = 180.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(14);
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, _maxSide);
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: side),
            child: SizedBox(
              width: side,
              child: Material(
                color: scheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: radius,
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: radius,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 30, color: scheme.primary),
                        const SizedBox(height: 10),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One witness or dashcam reference: a badge, the name or description, and a caption.
class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.icon,
    required this.title,
    required this.caption,
  });

  final IconData icon;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 22, color: scheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (caption.isNotEmpty)
                Text(
                  caption,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One photograph as a thumbnail, downloaded from the API.
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.claimId,
    required this.photo,
    required this.api,
  });

  final String claimId;
  final Photo photo;
  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: FutureBuilder<Uint8List>(
        future: api.photoBytes(claimId, photo.id),
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes == null) {
            return ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            );
          }
          return Image.memory(bytes, fit: BoxFit.cover);
        },
      ),
    );
  }
}
