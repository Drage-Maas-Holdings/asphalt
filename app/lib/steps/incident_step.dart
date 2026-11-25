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

/// Step 1, incident details: the date, time, location and incident type, all required, the
/// optional brief description and the safety block. A new claim starts with no date or time. The first save creates the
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
  late final TextEditingController _description;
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
    _description = TextEditingController(text: widget.claim?.description ?? '');
    _incidentType = widget.claim?.incidentType;
    _location.addListener(_answersChanged);
  }

  @override
  void dispose() {
    _location.dispose();
    _description.dispose();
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
    final description = _description.text.trim();
    final saved = await widget.save(
      () => claim == null
          ? widget.api.createClaim(
              occurredAt: occurredAt,
              location: location,
              incidentType: incidentType,
              description: description,
            )
          : widget.api.updateClaim(
              claim.copyWith(
                occurredAt: occurredAt,
                location: location,
                incidentType: incidentType,
                description: description,
              ),
            ),
    );
    if (saved && mounted) widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showDateError = _showErrors && _date == null;
    final showTimeError = _showErrors && _time == null;
    return StepFrame.step(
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
          Text(
            'Tell us what happened. You can update these details at any time.',
            style: introStyle(context),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Labelled(
                  label: 'Accident date',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PickerBox(
                        key: const Key('date-button'),
                        value: _date == null ? '' : formatClaimDay(_date!),
                        icon: Icons.calendar_today,
                        onTap: _pickDate,
                      ),
                      if (showDateError) _error(context, 'Choose the date'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Labelled(
                  label: 'Time',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PickerBox(
                        key: const Key('time-button'),
                        value: _time == null
                            ? ''
                            : '${_time!.hour.toString().padLeft(2, '0')}:'
                                  '${_time!.minute.toString().padLeft(2, '0')}',
                        icon: Icons.schedule,
                        onTap: _pickTime,
                      ),
                      if (showTimeError) _error(context, 'Choose the time'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Labelled(
            label: 'Accident location',
            child: TextField(
              key: const Key('location-field'),
              controller: _location,
              textCapitalization: TextCapitalization.sentences,
              style: _valueStyle,
              decoration: InputDecoration(
                suffixIcon: Icon(
                  Icons.location_on,
                  size: 19,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                errorText: _showErrors && _location.text.trim().isEmpty
                    ? 'Enter the location'
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 16,
            children: [
              TextButton(
                onPressed: _locating ? null : _useMyLocation,
                child: const Text('Use my location'),
              ),
              TextButton(
                onPressed: _locating ? null : _chooseOnMap,
                child: const Text('Choose on map'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Labelled(
            label: 'Incident type',
            gap: 8,
            child: PackedRows(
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
          ),
          if (_showErrors && _incidentType == null)
            _error(context, 'Choose what happened'),
          const SizedBox(height: 14),
          _Labelled(
            label: 'Brief description',
            child: TextField(
              key: const Key('brief-description-field'),
              controller: _description,
              minLines: 2,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              style: _valueStyle,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.all(14),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const InfoBlock(
            icon: Icons.warning_amber_rounded,
            title: 'Your safety comes first',
            body:
                'If anyone is injured or in danger, contact emergency services '
                'before continuing.',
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

const _valueStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);

/// A field's label above its box, as the Figma layout shows it.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child, this.gap = 7});

  final String label;
  final Widget child;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      SizedBox(height: gap),
      child,
    ],
  );
}

/// A bordered box that opens a picker, with its value and a trailing icon.
class _PickerBox extends StatelessWidget {
  const _PickerBox({
    super.key,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value,
                style: _valueStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Icon(icon, size: 19, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
