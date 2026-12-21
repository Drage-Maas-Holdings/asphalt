import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';
import '../journey/item_form.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// The roles a person on a claim can have, as the driver reads them.
const personRoles = {
  'Driver': 'driver',
  'Passenger': 'passenger',
  'Other party': 'other_party',
};

/// Step 2, vehicles and people: a read-only card per vehicle and person, and one button that
/// asks Vehicle or Person and opens the full-screen form for either. Witnesses show on
/// step 3.
class PeopleStep extends StatelessWidget {
  const PeopleStep({
    super.key,
    required this.claim,
    required this.saved,
    required this.api,
    required this.save,
    required this.onBack,
    required this.onNext,
  });

  final Claim? claim;
  final bool saved;
  final ApiClient api;
  final SaveClaim save;
  final VoidCallback onBack;
  final VoidCallback onNext;

  /// Asks Vehicle or Person, then opens that item's form. The card appears once the save
  /// answers with the whole claim.
  Future<void> _add(BuildContext context, Claim claim) async {
    final kind = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('vehicle-option'),
              title: const Text('Vehicle'),
              onTap: () => Navigator.of(sheet).pop('vehicle'),
            ),
            ListTile(
              key: const Key('person-option'),
              title: const Text('Person'),
              onTap: () => Navigator.of(sheet).pop('person'),
            ),
          ],
        ),
      ),
    );
    if (kind == null || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            kind == 'vehicle' ? _vehicleForm(claim) : _personForm(claim),
      ),
    );
  }

  Widget _vehicleForm(Claim claim) => ItemForm(
    title: 'Add vehicle',
    fields: const [
      ItemField(
        label: 'Registration',
        key: Key('vehicle-registration-field'),
        required: true,
      ),
      ItemField(
        label: 'Make and model',
        key: Key('vehicle-make-model-field'),
        required: true,
      ),
    ],
    onSave: (values) => save(
      () => api.addVehicle(
        claim.id,
        registration: values['Registration']!,
        makeModel: values['Make and model']!,
      ),
    ),
  );

  Widget _personForm(Claim claim) => ItemForm(
    title: 'Add person',
    fields: const [
      ItemField(
        label: 'Role',
        key: Key('person-role-field'),
        required: true,
        choices: personRoles,
      ),
      ItemField(label: 'Name', key: Key('person-name-field'), required: true),
      ItemField(
        label: 'Phone',
        key: Key('person-phone-field'),
        keyboardType: TextInputType.phone,
      ),
    ],
    onSave: (values) => save(
      () => api.addPerson(
        claim.id,
        role: values['Role']!,
        name: values['Name']!,
        phone: values['Phone']!,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final claim = this.claim;
    return StepFrame.step(
      step: ClaimStep.people,
      claim: claim,
      saved: saved,
      onBack: onBack,
      action: FilledButton(
        key: const Key('next-button'),
        onPressed: onNext,
        child: ActionLabel(ClaimStep.people.button),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add each vehicle and person connected to the incident.',
            style: introStyle(context),
          ),
          const SizedBox(height: 14),
          if (claim != null) ...[
            for (final (index, vehicle) in claim.vehicles.indexed) ...[
              _VehicleCard(vehicle: vehicle, first: index == 0),
              const SizedBox(height: 14),
            ],
            for (final person in claim.people)
              if (person.role != 'witness') ...[
                _PersonCard(person: person),
                const SizedBox(height: 14),
              ],
          ],
          OutlinedButton.icon(
            key: const Key('add-item-button'),
            onPressed: claim == null ? null : () => _add(context, claim),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add vehicle or person'),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Include passengers, pedestrians and property owners, even if '
                  'their details are incomplete.',
                  style: _small(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

TextStyle? _small(BuildContext context) => TextStyle(
  fontSize: 12,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

/// One vehicle, read-only: the driver's own first, then the others.
class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.first});

  final Vehicle vehicle;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.directions_car, size: 22, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    first ? 'Your vehicle' : 'Other vehicle',
                    style: _cardHeading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              vehicle.makeModel,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Registration', style: _small(context)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(vehicle.registration, style: _small(context)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _cardHeading = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

/// One person, read-only, with their role as the title.
class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_outline, size: 22, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(_roleLabel(person.role), style: _cardHeading),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              person.name,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

/// A person's role as the driver reads it, or the API's word when the app does not know it.
String _roleLabel(String role) {
  for (final entry in personRoles.entries) {
    if (entry.value == role) return entry.key;
  }
  return role;
}
