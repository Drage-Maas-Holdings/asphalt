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

/// One typed answer, such as a registration or a name.
class TextQuestion extends StatelessWidget {
  const TextQuestion({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.label,
    this.keyboardType,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

/// The roles a person in the accident can have, as the driver reads them.
const personRoles = {
  'Driver': 'driver',
  'Passenger': 'passenger',
  'Other party': 'other_party',
};

/// A person's role, as one big button per role.
class RoleQuestion extends StatelessWidget {
  const RoleQuestion({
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
        for (final entry in personRoles.entries)
          ChoiceChip(
            key: Key('role-${entry.value}'),
            label: Text(entry.key),
            selected: selected == entry.value,
            onSelected: (_) => onSelected(entry.value),
          ),
      ],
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
            key: Key('incident-${entry.value}'),
            label: Text(entry.key),
            selected: selected == entry.value,
            onSelected: (_) => onSelected(entry.value),
          ),
      ],
    );
  }
}
