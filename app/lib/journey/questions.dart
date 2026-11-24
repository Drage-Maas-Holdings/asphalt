import 'package:material_ui/material_ui.dart';

import '../claim.dart';

/// The incident types the API knows, as the driver reads them.
const incidentTypes = {
  'Collision with another vehicle': 'collision',
  'Single-vehicle accident': 'single_vehicle',
  'Hit and run': 'hit_and_run',
  'Damage while parked': 'parked_damage',
  'Other': 'other',
};

/// The accident's date and time, changed through the phone's pickers.
class WhenQuestion extends StatelessWidget {
  const WhenQuestion({
    super.key,
    required this.occurredAt,
    required this.onPickDate,
    required this.onPickTime,
  });

  final DateTime occurredAt;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(formatClaimDate(occurredAt))),
        IconButton(
          key: const Key('date-button'),
          tooltip: 'Change date',
          icon: const Icon(Icons.calendar_today),
          onPressed: onPickDate,
        ),
        IconButton(
          key: const Key('time-button'),
          tooltip: 'Change time',
          icon: const Icon(Icons.schedule),
          onPressed: onPickTime,
        ),
      ],
    );
  }
}

/// The accident's place, as the driver types it.
class WhereQuestion extends StatelessWidget {
  const WhereQuestion({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('location-field'),
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Location',
        border: OutlineInputBorder(),
      ),
    );
  }
}

/// The accident's kind, as one big button per type.
class WhatHappenedQuestion extends StatelessWidget {
  const WhatHappenedQuestion({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in incidentTypes.entries)
          ChoiceChip(
            label: Text(entry.key),
            selected: selected == entry.value,
            onSelected: (_) => onSelected(entry.value),
          ),
      ],
    );
  }
}
