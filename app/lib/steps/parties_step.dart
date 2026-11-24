import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../claim.dart';

/// Step 2: the vehicles and the people in the accident. Each one is added to the claim
/// straight away, so Next never loses one.
class PartiesStep extends StatefulWidget {
  const PartiesStep({
    super.key,
    required this.api,
    required this.claim,
    required this.onClaim,
    required this.locked,
  });

  final ApiClient api;
  final Claim claim;
  final ValueChanged<Claim> onClaim;

  /// A claim outside Draft cannot be edited, so the add controls stay hidden.
  final bool locked;

  @override
  State<PartiesStep> createState() => _PartiesStepState();
}

class _PartiesStepState extends State<PartiesStep> {
  /// The pill labels and the roles the API knows. Witnesses belong to the evidence step.
  static const roles = {
    'Driver': 'driver',
    'Passenger': 'passenger',
    'Other party': 'other_party',
  };

  static const roleLabels = {
    'driver': 'Driver',
    'passenger': 'Passenger',
    'other_party': 'Other party',
    'witness': 'Witness',
  };

  final _registration = TextEditingController();
  final _makeModel = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String _role = 'driver';
  bool _addingVehicle = false;
  bool _addingPerson = false;

  @override
  void dispose() {
    _registration.dispose();
    _makeModel.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _addVehicle() async {
    final registration = _registration.text.trim();
    final makeModel = _makeModel.text.trim();
    if (_addingVehicle || registration.isEmpty || makeModel.isEmpty) return;
    setState(() => _addingVehicle = true);
    try {
      final claim = await widget.api.addVehicle(
        widget.claim.id,
        registration: registration,
        makeModel: makeModel,
      );
      _registration.clear();
      _makeModel.clear();
      widget.onClaim(claim);
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _addingVehicle = false);
    }
  }

  Future<void> _addPerson() async {
    final name = _name.text.trim();
    if (_addingPerson || name.isEmpty) return;
    setState(() => _addingPerson = true);
    try {
      final claim = await widget.api.addPerson(
        widget.claim.id,
        role: _role,
        name: name,
        phone: _phone.text.trim(),
      );
      _name.clear();
      _phone.clear();
      widget.onClaim(claim);
    } on ApiException catch (error) {
      if (mounted) _show(error);
    } finally {
      if (mounted) setState(() => _addingPerson = false);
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
                Text(
                  'Which vehicles were involved?',
                  style: theme.textTheme.titleMedium,
                ),
                if (!widget.locked) ...[
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('vehicle-registration-field'),
                    controller: _registration,
                    decoration: const InputDecoration(
                      labelText: 'Registration',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('vehicle-make-model-field'),
                    controller: _makeModel,
                    decoration: const InputDecoration(
                      labelText: 'Make and model',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _addingVehicle ? null : _addVehicle,
                    child: const Text('Add vehicle'),
                  ),
                ],
                for (final vehicle in widget.claim.vehicles) ...[
                  const SizedBox(height: 16),
                  Text(vehicle.registration, style: theme.textTheme.titleSmall),
                  Text(vehicle.makeModel),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Who was in the accident?',
                  style: theme.textTheme.titleMedium,
                ),
                if (!widget.locked) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in roles.entries)
                        ChoiceChip(
                          label: Text(entry.key),
                          selected: _role == entry.value,
                          onSelected: (_) =>
                              setState(() => _role = entry.value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('person-name-field'),
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('person-phone-field'),
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone number (optional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _addingPerson ? null : _addPerson,
                    child: const Text('Add person'),
                  ),
                ],
                for (final person in widget.claim.people) ...[
                  const SizedBox(height: 16),
                  Text(
                    roleLabels[person.role] ?? person.role,
                    style: theme.textTheme.labelLarge,
                  ),
                  Text(person.name),
                  if (person.phone.isNotEmpty) Text(person.phone),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
