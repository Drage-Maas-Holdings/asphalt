import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'claim.dart';
import 'device.dart';
import 'steps/evidence_step.dart';
import 'steps/parties_step.dart';
import 'steps/report_step.dart';
import 'steps/start_step.dart';

/// The five-step claim journey, with Next, Back and the progress bar. It opens the claim the
/// phone remembers, and starts at step 1 when there is none.
class ClaimFlow extends StatefulWidget {
  const ClaimFlow({super.key, required this.api, required this.device});

  final ApiClient api;
  final Device device;

  @override
  State<ClaimFlow> createState() => _ClaimFlowState();
}

class _ClaimFlowState extends State<ClaimFlow> {
  /// The key the phone remembers the current claim's id under.
  static const claimIdKey = 'claim_id';

  /// The report step saves through the API when Next is tapped, so the flow asks it to.
  final _reportKey = GlobalKey<ReportStepState>();

  Claim? _claim;
  int _step = 1;
  String? _loadError;
  bool _loading = true;

  /// Step 1 only exists before a claim does, so Back never returns to it.
  int get _firstStep => _claim == null ? 1 : 2;

  @override
  void initState() {
    super.initState();
    _openRememberedClaim();
  }

  Future<void> _openRememberedClaim() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(claimIdKey);
    if (!mounted) return;
    if (id == null) {
      setState(() {
        _loading = false;
        _step = 1;
      });
      return;
    }
    try {
      final claim = await widget.api.getClaim(id);
      if (!mounted) return;
      setState(() {
        _claim = claim;
        _step = 2;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.status == 0 ? error.title : error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _started(Claim claim) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(claimIdKey, claim.id);
    if (!mounted) return;
    setState(() {
      _claim = claim;
      _step = 2;
    });
  }

  Future<void> _startNewClaim() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(claimIdKey);
    if (!mounted) return;
    setState(() {
      _claim = null;
      _step = 1;
      _loadError = null;
    });
  }

  void _claimChanged(Claim claim) {
    if (!mounted) return;
    setState(() => _claim = claim);
  }

  /// Next saves the step through the API first, so a step that is rebuilt on the way back
  /// still shows what the driver entered.
  Future<void> _next() async {
    if (_step == 4) {
      final saved = await _reportKey.currentState?.save();
      if (!mounted || saved != true) return;
    }
    setState(() => _step = (_step + 1).clamp(1, 5));
  }

  void _back() => setState(() => _step = (_step - 1).clamp(_firstStep, 5));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asphalt'),
        actions: [
          if (_claim != null)
            TextButton(
              onPressed: _startNewClaim,
              child: const Text('Start a new claim'),
            ),
        ],
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final loadError = _loadError;
    if (loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(loadError, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _openRememberedClaim,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: _progress(),
          ),
          Expanded(child: _stepContent()),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Row(
              children: [
                if (_step > _firstStep) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _back,
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: _claim != null && _step < 5 ? _next : null,
                    child: const Text('Next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progress() {
    final theme = Theme.of(context);
    final claim = _claim;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var step = 1; step <= 5; step++) ...[
              if (step > 1) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: step <= _step
                        ? theme.colorScheme.primary
                        : Colors.white,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text('Step $_step of 5')),
            if (claim != null)
              Text(
                claim.reference,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _stepContent() {
    final claim = _claim;
    switch (_step) {
      case 1:
        return StartStep(api: widget.api, onStarted: _started);
      case 2:
        if (claim == null) return const SizedBox.shrink();
        return PartiesStep(
          api: widget.api,
          claim: claim,
          onClaim: _claimChanged,
        );
      case 3:
        if (claim == null) return const SizedBox.shrink();
        return EvidenceStep(
          api: widget.api,
          device: widget.device,
          claim: claim,
          onClaim: _claimChanged,
        );
      case 4:
        if (claim == null) return const SizedBox.shrink();
        return ReportStep(
          key: _reportKey,
          api: widget.api,
          claim: claim,
          onClaim: _claimChanged,
        );
      default:
        return _StepPlaceholder(
          title: 'Review',
          text: 'Check the claim and make its PDF claim pack.',
        );
    }
  }
}

/// A step the later sub-issues replace with its own screen.
class _StepPlaceholder extends StatelessWidget {
  const _StepPlaceholder({required this.title, required this.text});

  final String title;
  final String text;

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
                Text(title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
