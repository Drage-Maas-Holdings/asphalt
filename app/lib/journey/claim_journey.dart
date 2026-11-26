import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../device.dart';
import '../remembered_claims.dart';
import '../steps/review_step.dart';
import 'questions.dart';
import 'screens.dart';

/// The claim journey: one question per screen with Back and Next fixed at the bottom, then
/// the review. It keeps the answers in memory and creates the claim at the third accident
/// question, so the API receives nothing before that.
class ClaimJourney extends StatefulWidget {
  const ClaimJourney({
    super.key,
    required this.api,
    required this.device,
    this.claim,
    this.remembered,
  });

  final ApiClient api;
  final Device device;

  /// A claim the home opens. A claim that is not a draft opens on the review.
  final Claim? claim;

  /// The home's list, which gains the claim when a new one is created. A journey pumped on
  /// its own in a widget test leaves it out.
  final RememberedClaims? remembered;

  @override
  State<ClaimJourney> createState() => _ClaimJourneyState();
}

class _ClaimJourneyState extends State<ClaimJourney> {
  late Screen _screen;
  late final TextEditingController _location;
  late DateTime _occurredAt;
  String? _incidentType;
  final _registration = TextEditingController();
  final _makeModel = TextEditingController();
  String? _role;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _witness = TextEditingController();
  final _dashcam = TextEditingController();
  late final TextEditingController _policeCaseNumber;
  late final TextEditingController _insurer;
  late final TextEditingController _policy;
  Claim? _claim;
  bool _saving = false;
  bool _addingPhoto = false;

  @override
  void initState() {
    super.initState();
    final claim = widget.claim;
    _claim = claim;
    _screen = claim == null
        ? Screen.when
        : claim.status != 'draft'
        ? Screen.review
        : resumeScreen(claim);
    _occurredAt = claim?.occurredAt ?? DateTime.now();
    _location = TextEditingController(text: claim?.location ?? '');
    _incidentType = claim?.incidentType;
    _policeCaseNumber = TextEditingController(
      text: claim?.policeCaseNumber ?? '',
    );
    _insurer = TextEditingController(text: claim?.insurerName ?? '');
    _policy = TextEditingController(text: claim?.policyNumber ?? '');
    _location.addListener(_answersChanged);
    _registration.addListener(_answersChanged);
    _makeModel.addListener(_answersChanged);
    _name.addListener(_answersChanged);
    _phone.addListener(_answersChanged);
    _witness.addListener(_answersChanged);
    _dashcam.addListener(_answersChanged);
    _policeCaseNumber.addListener(_answersChanged);
    _insurer.addListener(_answersChanged);
    _policy.addListener(_answersChanged);
  }

  @override
  void dispose() {
    _location.dispose();
    _registration.dispose();
    _makeModel.dispose();
    _name.dispose();
    _phone.dispose();
    _witness.dispose();
    _dashcam.dispose();
    _policeCaseNumber.dispose();
    _insurer.dispose();
    _policy.dispose();
    super.dispose();
  }

  void _answersChanged() => setState(() {});

  /// Next stays off until the question is answered. The API needs all three accident
  /// answers, so none of them can be skipped, and a typed registration must get its make
  /// and model.
  bool get _canNext => switch (_screen) {
    Screen.where => _location.text.trim().isNotEmpty,
    Screen.whatHappened => _incidentType != null,
    Screen.vehicleMakeModel => _makeModel.text.trim().isNotEmpty,
    _ => true,
  };

  /// Next reads Skip while the answer is empty, except on the accident questions and the
  /// make and model, which cannot be skipped. The photograph question has no answer to type,
  /// so it always reads Skip.
  String get _nextLabel => switch (_screen) {
    Screen.vehicleRegistration =>
      _registration.text.trim().isEmpty ? 'Skip' : 'Next',
    Screen.personRole => _role == null ? 'Skip' : 'Next',
    Screen.personName => _name.text.trim().isEmpty ? 'Skip' : 'Next',
    Screen.personPhone => _phone.text.trim().isEmpty ? 'Skip' : 'Next',
    Screen.photos => 'Skip',
    Screen.witnesses => _witness.text.trim().isEmpty ? 'Skip' : 'Next',
    Screen.dashcam => _dashcam.text.trim().isEmpty ? 'Skip' : 'Next',
    Screen.policeCaseNumber =>
      _policeCaseNumber.text.trim().isEmpty ? 'Skip' : 'Next',
    Screen.insurer => _insurer.text.trim().isEmpty ? 'Skip' : 'Next',
    Screen.policyNumber => _policy.text.trim().isEmpty ? 'Skip' : 'Next',
    _ => 'Next',
  };

  Future<void> _next() async {
    if (_saving || !_canNext) return;
    switch (_screen) {
      // The third accident question is the only one that creates the claim, and only for
      // a new one.
      case Screen.whatHappened:
        if (_claim != null) {
          _go(_screen.next);
        } else {
          await _create();
        }
      case Screen.vehicleRegistration:
        if (_registration.text.trim().isEmpty) {
          _resetVehicle();
          _go(Screen.moreVehicles);
        } else {
          _go(Screen.vehicleMakeModel);
        }
      case Screen.vehicleMakeModel:
        await _saveVehicle();
      case Screen.personRole:
        if (_role == null) {
          _resetPerson();
          _go(Screen.morePeople);
        } else {
          _go(Screen.personName);
        }
      case Screen.personName:
        if (_name.text.trim().isEmpty) {
          _resetPerson();
          _go(Screen.morePeople);
        } else {
          _go(Screen.personPhone);
        }
      case Screen.personPhone:
        await _savePerson();
      case Screen.witnesses:
        if (_witness.text.trim().isEmpty) {
          _resetWitness();
          _go(Screen.moreWitnesses);
        } else {
          await _saveWitness();
        }
      case Screen.dashcam:
        if (_dashcam.text.trim().isEmpty) {
          _resetDashcam();
          _go(Screen.moreDashcam);
        } else {
          await _saveDashcam();
        }
      // The report details are one write: the police case number, the insurer and the
      // policy number are saved together on leaving the policy question, empty or not.
      case Screen.policyNumber:
        await _saveReport();
      default:
        _go(_screen.next);
    }
  }

  void _resetVehicle() {
    _registration.clear();
    _makeModel.clear();
  }

  void _resetPerson() {
    _role = null;
    _name.clear();
    _phone.clear();
  }

  void _resetWitness() => _witness.clear();

  void _resetDashcam() => _dashcam.clear();

  void _go(Screen? screen) {
    if (screen == null) return;
    setState(() => _screen = screen);
  }

  /// Creates the claim and opens the vehicle questions. A failure keeps the answers on
  /// screen.
  Future<void> _create() async {
    setState(() => _saving = true);
    try {
      final claim = await widget.api.createClaim(
        occurredAt: _occurredAt,
        location: _location.text.trim(),
        incidentType: _incidentType!,
      );
      await widget.remembered?.add(claim.id);
      if (!mounted) return;
      setState(() {
        _claim = claim;
        _screen = Screen.vehicleRegistration;
      });
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Saves the vehicle once its make and model is answered, then asks about another.
  Future<void> _saveVehicle() async {
    final claim = _claim;
    if (claim == null) return;
    setState(() => _saving = true);
    try {
      final updated = await widget.api.addVehicle(
        claim.id,
        registration: _registration.text.trim(),
        makeModel: _makeModel.text.trim(),
      );
      if (!mounted) return;
      _resetVehicle();
      setState(() {
        _claim = updated;
        _screen = Screen.moreVehicles;
      });
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Saves the person once the phone question is answered, empty phone or not, then asks
  /// about another.
  Future<void> _savePerson() async {
    final claim = _claim;
    if (claim == null) return;
    setState(() => _saving = true);
    try {
      final updated = await widget.api.addPerson(
        claim.id,
        role: _role!,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
      );
      if (!mounted) return;
      _resetPerson();
      setState(() {
        _claim = updated;
        _screen = Screen.morePeople;
      });
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Picks a photograph and saves it at once, then asks whether there are more.
  Future<void> _addPhoto() async {
    if (_addingPhoto) return;
    setState(() => _addingPhoto = true);
    try {
      final photo = await widget.device.pickPhoto();
      final claim = _claim;
      if (photo == null || !mounted || claim == null) return;
      final updated = await widget.api.addPhoto(
        claim.id,
        photo.bytes,
        photo.contentType,
      );
      if (!mounted) return;
      setState(() {
        _claim = updated;
        _screen = Screen.morePhotos;
      });
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _addingPhoto = false);
    }
  }

  /// Saves the witness named on the question, then asks whether there is anyone else.
  Future<void> _saveWitness() async {
    final claim = _claim;
    if (claim == null) return;
    setState(() => _saving = true);
    try {
      final updated = await widget.api.addPerson(
        claim.id,
        role: 'witness',
        name: _witness.text.trim(),
      );
      if (!mounted) return;
      _resetWitness();
      setState(() {
        _claim = updated;
        _screen = Screen.moreWitnesses;
      });
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Saves where the dashcam footage is kept, then asks whether there is another.
  Future<void> _saveDashcam() async {
    final claim = _claim;
    if (claim == null) return;
    setState(() => _saving = true);
    try {
      final updated = await widget.api.addDashcamRef(
        claim.id,
        description: _dashcam.text.trim(),
      );
      if (!mounted) return;
      _resetDashcam();
      setState(() {
        _claim = updated;
        _screen = Screen.moreDashcam;
      });
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Saves the three report answers in one write on leaving the policy question, keeping the
  /// accident details the claim was created with. An empty answer is saved as empty, so the
  /// review lists what the API still calls missing.
  Future<void> _saveReport() async {
    final claim = _claim;
    if (claim == null) return;
    setState(() => _saving = true);
    try {
      final updated = await widget.api.updateClaim(
        claim.id,
        occurredAt: claim.occurredAt,
        location: claim.location,
        incidentType: claim.incidentType,
        description: claim.description,
        policeCaseNumber: _policeCaseNumber.text.trim(),
        insurerName: _insurer.text.trim(),
        policyNumber: _policy.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _claim = updated;
        _screen = Screen.review;
      });
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _saving = false);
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

  void _claimChanged(Claim claim) {
    if (!mounted) return;
    setState(() => _claim = claim);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _occurredAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _occurredAt.hour,
        _occurredAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (picked == null) return;
    setState(() {
      _occurredAt = DateTime(
        _occurredAt.year,
        _occurredAt.month,
        _occurredAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final claim = _claim;
    return Scaffold(
      appBar: AppBar(title: const Text('Asphalt')),
      body: SafeArea(
        child: Column(
          children: [
            _Progress(screen: _screen, claim: claim),
            Expanded(
              child: _screen == Screen.review && claim != null
                  ? ReviewStep(
                      api: widget.api,
                      device: widget.device,
                      claim: claim,
                      onClaim: _claimChanged,
                      // A draft walks back to its policy question; a finished claim has no
                      // walk through the screens to return to.
                      onBack: claim.status == 'draft'
                          ? () => _go(Screen.policyNumber)
                          : null,
                    )
                  : _question(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _question() {
    final title = switch (_screen) {
      Screen.when => 'When did it happen?',
      Screen.where => 'Where did it happen?',
      Screen.whatHappened => 'What happened?',
      Screen.vehicleRegistration => 'What is the registration?',
      Screen.vehicleMakeModel => 'What is the make and model?',
      Screen.moreVehicles => 'Any other vehicle?',
      Screen.personRole => 'What was their role?',
      Screen.personName => 'What is their name?',
      Screen.personPhone => 'What is their phone number?',
      Screen.morePeople => 'Anyone else?',
      Screen.photos => 'Add a photograph of the accident',
      Screen.morePhotos => 'Any more photographs?',
      Screen.witnesses => "What is the witness's name?",
      Screen.moreWitnesses => 'Anyone else?',
      Screen.dashcam => 'Where is the dashcam footage kept?',
      Screen.moreDashcam => 'Anyone else?',
      Screen.policeCaseNumber => 'What is the police case number?',
      Screen.insurer => 'Who is your insurer?',
      Screen.policyNumber => 'What is the policy number?',
      _ => '',
    };
    final body = switch (_screen) {
      Screen.when => WhenQuestion(
        occurredAt: _occurredAt,
        onPickDate: _pickDate,
        onPickTime: _pickTime,
      ),
      Screen.where => WhereQuestion(controller: _location),
      Screen.whatHappened => WhatHappenedQuestion(
        selected: _incidentType,
        onSelected: (value) => setState(() => _incidentType = value),
      ),
      Screen.vehicleRegistration => TextQuestion(
        fieldKey: const Key('vehicle-registration-field'),
        controller: _registration,
        label: 'Registration',
      ),
      Screen.vehicleMakeModel => TextQuestion(
        fieldKey: const Key('vehicle-make-model-field'),
        controller: _makeModel,
        label: 'Make and model',
      ),
      Screen.personRole => RoleQuestion(
        selected: _role,
        onSelected: (value) => setState(() => _role = value),
      ),
      Screen.personName => TextQuestion(
        fieldKey: const Key('person-name-field'),
        controller: _name,
        label: 'Name',
      ),
      Screen.personPhone => TextQuestion(
        fieldKey: const Key('person-phone-field'),
        controller: _phone,
        label: 'Phone number (optional)',
        keyboardType: TextInputType.phone,
      ),
      Screen.photos => FilledButton(
        key: const Key('add-photo-button'),
        onPressed: _addingPhoto ? null : _addPhoto,
        child: const Text('Add photograph'),
      ),
      Screen.witnesses => TextQuestion(
        fieldKey: const Key('witness-name-field'),
        controller: _witness,
        label: 'Witness name',
      ),
      Screen.dashcam => TextQuestion(
        fieldKey: const Key('dashcam-field'),
        controller: _dashcam,
        label: 'Where is the footage kept?',
      ),
      Screen.policeCaseNumber => TextQuestion(
        fieldKey: const Key('police-case-field'),
        controller: _policeCaseNumber,
        label: 'Police case number (optional)',
      ),
      Screen.insurer => TextQuestion(
        fieldKey: const Key('insurer-field'),
        controller: _insurer,
        label: 'Insurer',
      ),
      Screen.policyNumber => TextQuestion(
        fieldKey: const Key('policy-field'),
        controller: _policy,
        label: 'Policy number',
      ),
      _ => const SizedBox.shrink(),
    };
    // The "Anyone else?" screens put Yes and No in place of Back and Next.
    final loop = switch (_screen) {
      Screen.moreVehicles ||
      Screen.morePeople ||
      Screen.morePhotos ||
      Screen.moreWitnesses ||
      Screen.moreDashcam => true,
      _ => false,
    };
    return _QuestionFrame(
      title: title,
      onBack: loop
          ? _addAnother
          : _screen.back == null
          ? null
          : () => _go(_screen.back),
      backLabel: loop ? 'Yes, add one' : 'Back',
      onNext: loop ? () => _go(_screen.next) : _next,
      nextLabel: loop ? 'No, continue' : _nextLabel,
      canNext: loop || _canNext,
      children: [body],
    );
  }

  /// Yes on an "Anyone else?" screen clears the last item and asks its first question again.
  void _addAnother() {
    switch (_screen) {
      case Screen.moreVehicles:
        _resetVehicle();
        _go(Screen.vehicleRegistration);
      case Screen.morePeople:
        _resetPerson();
        _go(Screen.personRole);
      case Screen.morePhotos:
        _go(Screen.photos);
      case Screen.moreWitnesses:
        _resetWitness();
        _go(Screen.witnesses);
      case Screen.moreDashcam:
        _resetDashcam();
        _go(Screen.dashcam);
      default:
        break;
    }
  }
}

/// The one frame every question screen uses: the title and body above, and Back and Next
/// fixed below them, so they stay in view with the keyboard open.
class _QuestionFrame extends StatelessWidget {
  const _QuestionFrame({
    required this.title,
    required this.children,
    required this.canNext,
    required this.onNext,
    this.onBack,
    this.backLabel = 'Back',
    this.nextLabel = 'Next',
  });

  final String title;
  final List<Widget> children;
  final bool canNext;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final String backLabel;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 20),
                ...children,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Row(
            children: [
              if (onBack != null) ...[
                Expanded(
                  child: OutlinedButton(
                    key: const Key('back-button'),
                    onPressed: onBack,
                    child: Text(backLabel),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  key: const Key('next-button'),
                  onPressed: canNext ? onNext : null,
                  child: Text(nextLabel),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The progress bar counts sections, not screens, because a loop changes the screen count.
/// It shows the claim's reference once there is one.
class _Progress extends StatelessWidget {
  const _Progress({required this.screen, required this.claim});

  final Screen screen;
  final Claim? claim;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final section = screen.section;
    final filled = screen == Screen.review
        ? Section.values.length
        : section == null
        ? 0
        : Section.values.indexOf(section) + 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var index = 0; index < Section.values.length; index++) ...[
                if (index > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: index < filled
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (claim != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                claim!.reference,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
