import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';

/// Step 1: the accident's date, time, place and kind. It creates the claim and hands it to
/// the flow, keeping what the driver typed when the call fails.
class StartStep extends StatefulWidget {
  const StartStep({super.key, required this.api, required this.onStarted});

  final ApiClient api;
  final ValueChanged<Claim> onStarted;

  @override
  State<StartStep> createState() => _StartStepState();
}

class _StartStepState extends State<StartStep> {
  /// The pill labels and the incident types the API knows.
  static const incidentTypes = {
    'Collision with another vehicle': 'collision',
    'Single-vehicle accident': 'single_vehicle',
    'Hit and run': 'hit_and_run',
    'Damage while parked': 'parked_damage',
    'Other': 'other',
  };

  final _location = TextEditingController();
  late DateTime _occurredAt = DateTime.now();
  String? _incidentType;
  bool _saving = false;

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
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

  Future<void> _start() async {
    final incidentType = _incidentType;
    if (_saving || incidentType == null || _location.text.trim().isEmpty) {
      return;
    }
    setState(() => _saving = true);
    try {
      final claim = await widget.api.createClaim(
        occurredAt: _occurredAt,
        location: _location.text.trim(),
        incidentType: incidentType,
      );
      widget.onStarted(claim);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.status == 0 ? error.title : error.toString()),
        ),
      );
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
                Text('When did it happen?', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(child: Text(formatClaimDate(_occurredAt))),
                    IconButton(
                      key: const Key('date-button'),
                      tooltip: 'Change date',
                      icon: const Icon(Icons.calendar_today),
                      onPressed: _pickDate,
                    ),
                    IconButton(
                      key: const Key('time-button'),
                      tooltip: 'Change time',
                      icon: const Icon(Icons.schedule),
                      onPressed: _pickTime,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  key: const Key('location-field'),
                  controller: _location,
                  decoration: const InputDecoration(
                    labelText: 'Where did it happen?',
                  ),
                ),
                const SizedBox(height: 20),
                Text('What happened?', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in incidentTypes.entries)
                      ChoiceChip(
                        label: Text(entry.key),
                        selected: _incidentType == entry.value,
                        onSelected: (_) =>
                            setState(() => _incidentType = entry.value),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _saving ? null : _start,
          child: const Text('Start the claim'),
        ),
      ],
    );
  }
}
