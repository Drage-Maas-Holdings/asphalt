import 'package:material_ui/material_ui.dart';

/// One field of an [ItemForm]: its label, the key a test finds it by, whether it is required,
/// the keyboard its text wants, and the choices that replace free text when it has any, as
/// the driver reads them mapped to the values the API stores.
class ItemField {
  const ItemField({
    required this.label,
    required this.key,
    this.required = false,
    this.keyboardType,
    this.choices = const {},
    this.initialValue = '',
  });

  /// The field's label, which is also the key of its value in the form's save.
  final String label;

  final Key key;
  final bool required;
  final TextInputType? keyboardType;

  /// The choices shown as chips, or empty for a text field.
  final Map<String, String> choices;

  /// What the field starts with, whether a text or a chosen value.
  final String initialValue;
}

/// The form's save: one value per field, keyed by the field's label, answering whether the
/// write succeeded. The form closes only on true.
typedef SaveItem = Future<bool> Function(Map<String, String> values);

/// A full-screen form for one vehicle, person, witness, dashcam reference or the cover
/// details: a title, its fields and Save in a bar fixed at the bottom over a scrolling body.
/// Save shows "Required" under an empty required field, and a failed save keeps the form and
/// what was typed.
class ItemForm extends StatefulWidget {
  const ItemForm({
    super.key,
    required this.title,
    required this.fields,
    required this.onSave,
  });

  final String title;
  final List<ItemField> fields;
  final SaveItem onSave;

  @override
  State<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<ItemForm> {
  late final Map<String, TextEditingController> _text = {
    for (final field in widget.fields)
      if (field.choices.isEmpty)
        field.label: TextEditingController(text: field.initialValue),
  };
  late final Map<String, String> _choice = {
    for (final field in widget.fields)
      if (field.choices.isNotEmpty) field.label: field.initialValue,
  };
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in _text.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _valueOf(ItemField field) => field.choices.isEmpty
      ? _text[field.label]!.text.trim()
      : _choice[field.label] ?? '';

  Future<void> _save() async {
    if (_saving) return;
    final values = {
      for (final field in widget.fields) field.label: _valueOf(field),
    };
    final empty = widget.fields.any(
      (field) => field.required && values[field.label]!.isEmpty,
    );
    if (empty) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await widget.onSave(values);
      if (saved && mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final field in widget.fields) ...[
            Text(
              field.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 7),
            if (field.choices.isEmpty)
              TextField(
                key: field.key,
                controller: _text[field.label],
                keyboardType: field.keyboardType,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  errorText:
                      _showErrors && field.required && _valueOf(field).isEmpty
                      ? 'Required'
                      : null,
                ),
              )
            else ...[
              Wrap(
                key: field.key,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final choice in field.choices.entries)
                    ChoiceChip(
                      key: Key('choice-${choice.value}'),
                      label: Text(choice.key),
                      selected: _choice[field.label] == choice.value,
                      onSelected: (_) =>
                          setState(() => _choice[field.label] = choice.value),
                    ),
                ],
              ),
              if (_showErrors && field.required && _valueOf(field).isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Required',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
            ],
            const SizedBox(height: 20),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: FilledButton(
            key: const Key('save-item-button'),
            onPressed: _saving ? null : _save,
            child: const Text('Save'),
          ),
        ),
      ),
    );
  }
}
