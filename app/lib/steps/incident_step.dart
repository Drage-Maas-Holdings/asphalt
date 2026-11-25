import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../device.dart';
import '../journey/map_picker.dart';
import '../journey/packed_rows.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';
import '../location.dart';

/// The incident types the API knows, as the driver reads them.
const incidentTypes = {
  'Collision': 'collision',
  'Single vehicle': 'single_vehicle',
  'Hit and run': 'hit_and_run',
  'Parked damage': 'parked_damage',
  'Other': 'other',
};

/// Step 1, incident details: the date, time, location and incident type, all required, and
/// the safety block. A new claim starts with no date or time. The first save creates the
/// claim and later saves replace its accident details.
class IncidentStep extends StatefulWidget {
  const IncidentStep({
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
  State<IncidentStep> createState() => _IncidentStepState();
}

class _IncidentStepState extends State<IncidentStep> {
  DateTime? _date;
  TimeOfDay? _time;
  late final TextEditingController _location;
  String? _incidentType;
  bool _showErrors = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    final occurredAt = widget.claim?.occurredAt;
    _date = occurredAt == null ? null : DateUtils.dateOnly(occurredAt);
    _time = occurredAt == null ? null : TimeOfDay.fromDateTime(occurredAt);
    _location = TextEditingController(text: widget.claim?.location ?? '');
    _incidentType = widget.claim?.incidentType;
    _location.addListener(_answersChanged);
  }

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  void _answersChanged() => setState(() {});

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() => _date = DateUtils.dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.fromDateTime(DateTime.now()),
    );
    if (picked == null) return;
    setState(() => _time = picked);
  }

  bool get _complete =>
      _date != null &&
      _time != null &&
      _location.text.trim().isNotEmpty &&
      _incidentType != null;

  /// Fills the location field with the address of where the phone is, or says why it cannot
  /// and leaves the field as it was.
  Future<void> _useMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final point = await widget.device.locate();
      await _fillFrom(point);
    } on LocationUnavailable catch (error) {
      if (!mounted) return;
      final message = error.problem == LocationProblem.refused
          ? locationRefusedMessage
          : locationOffMessage;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Opens the map picker and fills the location field with the place the pin chose.
  Future<void> _chooseOnMap() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final point = await Navigator.of(context).push<LatLng>(
        MaterialPageRoute(builder: (_) => MapPicker(device: widget.device)),
      );
      if (point == null) return;
      await _fillFrom(point);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _fillFrom(LatLng point) async {
    final text = await placeText(widget.device, point);
    if (!mounted) return;
    _location.text = text;
  }

  /// Saves the four required answers, creating the claim the first time and replacing its
  /// accident details after that, then opens step 2.
  Future<void> _saveAndContinue() async {
    if (!_complete) {
      setState(() => _showErrors = true);
      return;
    }
    final claim = widget.claim;
    final occurredAt = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    final location = _location.text.trim();
    final incidentType = _incidentType!;
    final saved = await widget.save(
      () => claim == null
          ? widget.api.createClaim(
              occurredAt: occurredAt,
              location: location,
              incidentType: incidentType,
            )
          : widget.api.updateClaim(
              claim.id,
              occurredAt: occurredAt,
              location: location,
              incidentType: incidentType,
              description: claim.description,
              policeCaseNumber: claim.policeCaseNumber,
              insurerName: claim.insurerName,
              policyNumber: claim.policyNumber,
            ),
    );
    if (saved && mounted) widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showDateError = _showErrors && _date == null;
    final showTimeError = _showErrors && _time == null;
    return StepFrame(
      step: ClaimStep.incident,
      claim: widget.claim,
      saved: widget.saved,
      onBack: widget.onBack,
      action: FilledButton(
        onPressed: _saveAndContinue,
        child: ActionLabel(ClaimStep.incident.button),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('date-button'),
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        _date == null ? 'Date' : formatClaimDay(_date!),
                      ),
                    ),
                    if (showDateError) _error(context, 'Choose the date'),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('time-button'),
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule),
                      label: Text(
                        _time == null
                            ? 'Time'
                            : '${_time!.hour.toString().padLeft(2, '0')}:'
                                  '${_time!.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                    if (showTimeError) _error(context, 'Choose the time'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            key: const Key('location-field'),
            controller: _location,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Location',
              border: const OutlineInputBorder(),
              errorText: _showErrors && _location.text.trim().isEmpty
                  ? 'Enter the location'
                  : null,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _locating ? null : _useMyLocation,
                icon: const Icon(Icons.my_location),
                label: const Text('Use my location'),
              ),
              OutlinedButton.icon(
                onPressed: _locating ? null : _chooseOnMap,
                icon: const Icon(Icons.map_outlined),
                label: const Text('Choose on map'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('What happened?', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          PackedRows(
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
          if (_showErrors && _incidentType == null)
            _error(context, 'Choose what happened'),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your safety comes first',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _error(BuildContext context, String message) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}
