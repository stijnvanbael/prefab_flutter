import 'package:material_ui/material_ui.dart';

/// A [FormField] whose `initialValue` follows the widget: when the parent
/// rebuilds with another list (the edit screen refills the form after a
/// conflict), the field shows the new list.
abstract class _ListFormField<V> extends FormField<List<V>> {
  const _ListFormField({
    super.key,
    required List<V> super.initialValue,
    required super.builder,
    super.validator,
  });

  @override
  FormFieldState<List<V>> createState() => _ListFormFieldState<V>();
}

class _ListFormFieldState<V> extends FormFieldState<List<V>> {
  @override
  void didUpdateWidget(covariant FormField<List<V>> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.initialValue, oldWidget.initialValue)) {
      setValue(widget.initialValue);
    }
  }
}

/// The form widget of `FieldWidget.tags`: a `List<String>` edited as chips.
///
/// The user types a value and adds it with Enter or the add button; the chip's
/// delete icon removes it. A value that is already in the list is not added
/// twice. [onChanged] gets the new list after every change; [validator] runs
/// on the list (generated forms use it for `Validator.required`).
class PrefabTagsField extends _ListFormField<String> {
  PrefabTagsField({
    super.key,
    required String label,
    required super.initialValue,
    required ValueChanged<List<String>> onChanged,
    super.validator,
  }) : super(
          builder: (state) =>
              _TagsEditor(label: label, state: state, onChanged: onChanged),
        );
}

class _TagsEditor extends StatefulWidget {
  const _TagsEditor({
    required this.label,
    required this.state,
    required this.onChanged,
  });

  final String label;
  final FormFieldState<List<String>> state;
  final ValueChanged<List<String>> onChanged;

  @override
  State<_TagsEditor> createState() => _TagsEditorState();
}

class _TagsEditorState extends State<_TagsEditor> {
  final _controller = TextEditingController();

  List<String> get _tags => widget.state.value ?? const [];

  void _set(List<String> tags) {
    widget.state.didChange(tags);
    widget.onChanged(tags);
  }

  void _add() {
    final text = _controller.text.trim();
    _controller.clear();
    if (text.isEmpty || _tags.contains(text)) return;
    _set([..._tags, text]);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: widget.state.errorText,
            suffixIcon: IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add',
              onPressed: _add,
            ),
          ),
          onSubmitted: (_) => _add(),
        ),
        if (_tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final tag in _tags)
                  InputChip(
                    label: Text(tag),
                    onDeleted: () => _set([
                      for (final t in _tags)
                        if (t != tag) t
                    ]),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The form widget of `FieldWidget.multiSelect`: a `List<T>` of enum values
/// edited as filter chips, one per value of [options], in the order of
/// [options]. [labelOf] gives the text of a chip.
class PrefabMultiSelectField<T extends Object> extends _ListFormField<T> {
  PrefabMultiSelectField({
    super.key,
    required String label,
    required List<T> options,
    required super.initialValue,
    required ValueChanged<List<T>> onChanged,
    String Function(T value)? labelOf,
    super.validator,
  }) : super(
          builder: (state) {
            final selected = state.value ?? const [];
            void toggle(T option, bool on) {
              final next = [
                for (final o in options)
                  if (o == option ? on : selected.contains(o)) o,
              ];
              state.didChange(next);
              onChanged(next);
            }

            return InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                errorText: state.errorText,
              ),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final option in options)
                    FilterChip(
                      label: Text(labelOf?.call(option) ?? '$option'),
                      selected: selected.contains(option),
                      onSelected: (on) => toggle(option, on),
                    ),
                ],
              ),
            );
          },
        );
}

/// The read-only display of a list of values (tags, enum values): one chip
/// per value, or an em dash when the list is empty or `null`. Used by the
/// generated detail screens and list tiles for `List` fields.
class PrefabChipList extends StatelessWidget {
  const PrefabChipList({super.key, required this.values});

  final Iterable<String>? values;

  @override
  Widget build(BuildContext context) {
    final list = values?.toList() ?? const <String>[];
    if (list.isEmpty) return const Text('—');
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [for (final v in list) Chip(label: Text(v))],
    );
  }
}
