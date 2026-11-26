import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'claim.dart';
import 'device.dart';
import 'journey/claim_journey.dart';
import 'remembered_claims.dart';
import 'theme.dart';

/// The app's first screen: this phone's claims by accident date, newest first. A claim opens
/// in the journey, and the list reloads when the journey is popped. A claim the API cannot
/// find keeps its id until the driver taps Remove.
class ClaimsHome extends StatefulWidget {
  const ClaimsHome({
    super.key,
    required this.api,
    required this.device,
    required this.remembered,
  });

  final ApiClient api;
  final Device device;
  final RememberedClaims remembered;

  @override
  State<ClaimsHome> createState() => _ClaimsHomeState();
}

/// One remembered id's state: a loaded claim, a claim the API answers 404 for, or a failed
/// load.
class _Row {
  const _Row.loaded(Claim this.claim) : id = '', notFound = false;

  const _Row.notFound(this.id) : claim = null, notFound = true;

  const _Row.failed(this.id) : claim = null, notFound = false;

  final String id;
  final Claim? claim;
  final bool notFound;
}

class _ClaimsHomeState extends State<ClaimsHome> {
  List<_Row> _rows = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Fetches every remembered claim at once and keeps one row state per id. Loaded claims
  /// come first, newest accident first; a claim that is gone or failed to load follows.
  Future<void> _load() async {
    setState(() => _loading = true);
    final ids = await widget.remembered.ids();
    final rows = await Future.wait(ids.map(_row));
    rows.sort((a, b) {
      final left = a.claim;
      final right = b.claim;
      if (left == null && right == null) return 0;
      if (left == null) return 1;
      if (right == null) return -1;
      return right.occurredAt.compareTo(left.occurredAt);
    });
    if (!mounted) return;
    setState(() {
      _rows = rows;
      _loading = false;
    });
  }

  Future<_Row> _row(String id) async {
    try {
      return _Row.loaded(await widget.api.getClaim(id));
    } on ApiException catch (error) {
      return error.status == 404 ? _Row.notFound(id) : _Row.failed(id);
    }
  }

  /// Opens the journey, then reloads so a new claim or an edit shows on the home.
  Future<void> _open(Claim? claim) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClaimJourney(
          api: widget.api,
          device: widget.device,
          claim: claim,
          remembered: widget.remembered,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _remove(String id) async {
    await widget.remembered.remove(id);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: asphaltGreen,
        foregroundColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/asphalt_logo.png',
              key: const Key('app-logo'),
              width: 28,
              height: 28,
              filterQuality: FilterQuality.medium,
            ),
            const SizedBox(width: 10),
            const Text('Asphalt'),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('new-claim-button'),
            tooltip: 'Start a claim',
            onPressed: () => _open(null),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_rows.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No claims yet'),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('start-claim-button'),
              onPressed: () => _open(null),
              child: const Text('Start a claim'),
            ),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final row in _rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: switch (row) {
              _Row(claim: final claim?, notFound: _) => _claimCard(claim),
              _Row(notFound: true) => _stateCard(
                'This claim could not be found',
                'Remove',
                () => _remove(row.id),
                Key('remove-claim-${row.id}'),
              ),
              _ => _stateCard(
                'Could not load',
                'Retry',
                _load,
                Key('retry-claim-${row.id}'),
              ),
            },
          ),
      ],
    );
  }

  Widget _claimCard(Claim claim) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        key: Key('claim-card-${claim.id}'),
        onTap: claim.status == 'draft' ? null : () => _open(claim),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      claim.reference,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(statusLabel(claim.status)),
                ],
              ),
              const SizedBox(height: 8),
              Text(claim.location),
              Text(formatClaimDate(claim.occurredAt)),
              if (claim.status == 'draft') ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    key: Key('continue-claim-${claim.id}'),
                    onPressed: () => _open(claim),
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stateCard(
    String message,
    String action,
    VoidCallback onPressed,
    Key buttonKey,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            TextButton(
              key: buttonKey,
              onPressed: onPressed,
              child: Text(action),
            ),
          ],
        ),
      ),
    );
  }
}
