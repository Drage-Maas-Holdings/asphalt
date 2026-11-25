import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../device.dart';
import '../remembered_claims.dart';
import '../steps/cover_step.dart';
import '../steps/evidence_step.dart';
import '../steps/incident_step.dart';
import '../steps/people_step.dart';
import '../steps/ready_screen.dart';
import '../steps/review_step.dart';
import 'steps.dart';

/// The claim journey: five steps in one frame. It holds the claim, the open step and whether
/// the last save succeeded, and gives each step one save that writes through the API.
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

  /// A claim the home opens. A draft opens at its first missing item, and a claim that is not
  /// a draft opens the Ready to submit screen.
  final Claim? claim;

  /// The home's list, which gains the claim when a new one is created. A journey pumped on
  /// its own in a widget test leaves it out.
  final RememberedClaims? remembered;

  @override
  State<ClaimJourney> createState() => _ClaimJourneyState();
}

class _ClaimJourneyState extends State<ClaimJourney> {
  Claim? _claim;
  late ClaimStep _step;
  bool _saved = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final claim = widget.claim;
    _claim = claim;
    _step = claim == null
        ? ClaimStep.incident
        : claim.status != 'draft'
        ? ClaimStep.review
        : resumeStep(claim);
  }

  /// Runs one write for a step, remembers a new claim's id, and shows a failure while
  /// clearing the "Saved" badge. A failed write keeps what the step holds on screen.
  Future<bool> _save(Future<Claim> Function() write) async {
    if (_saving) return false;
    final isNew = _claim == null;
    setState(() => _saving = true);
    try {
      final claim = await write();
      if (isNew) await widget.remembered?.add(claim.id);
      if (!mounted) return false;
      setState(() {
        _claim = claim;
        _saved = true;
      });
      return true;
    } on ApiException catch (error) {
      if (!mounted) return false;
      _show(error);
      setState(() => _saved = false);
      return false;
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

  void _open(ClaimStep step) => setState(() => _step = step);

  /// The back arrow opens the previous step, and from step 1 it closes the journey.
  void _back() {
    final index = ClaimStep.values.indexOf(_step);
    if (index == 0) {
      Navigator.of(context).maybePop();
      return;
    }
    _open(ClaimStep.values[index - 1]);
  }

  @override
  Widget build(BuildContext context) {
    final claim = _claim;
    if (claim != null && claim.status != 'draft') {
      return ReadyScreen(
        claim: claim,
        api: widget.api,
        device: widget.device,
        save: _save,
        onBack: () => Navigator.of(context).maybePop(),
        onEdit: () => _open(ClaimStep.incident),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: switch (_step) {
          ClaimStep.incident => IncidentStep(
            claim: _claim,
            saved: _saved,
            api: widget.api,
            device: widget.device,
            save: _save,
            onBack: _back,
            onNext: () => _open(ClaimStep.people),
          ),
          ClaimStep.people => PeopleStep(
            claim: _claim,
            saved: _saved,
            api: widget.api,
            save: _save,
            onBack: _back,
            onNext: () => _open(ClaimStep.evidence),
          ),
          ClaimStep.evidence => EvidenceStep(
            claim: _claim,
            saved: _saved,
            api: widget.api,
            device: widget.device,
            save: _save,
            onBack: _back,
            onNext: () => _open(ClaimStep.cover),
          ),
          ClaimStep.cover => CoverStep(
            claim: _claim,
            saved: _saved,
            api: widget.api,
            save: _save,
            onBack: _back,
            onNext: () => _open(ClaimStep.review),
            onOpenStep: _open,
          ),
          ClaimStep.review => ReviewStep(
            claim: _claim,
            saved: _saved,
            api: widget.api,
            save: _save,
            onBack: _back,
          ),
        },
      ),
    );
  }
}
