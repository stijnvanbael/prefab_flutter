/// Hint to the form-screen generator about which Flutter widget to render
/// for a particular field.
enum FieldWidget {
  /// Infer the widget from the Dart type (default):
  ///
  /// - `bool` → [toggle]
  /// - enum types → [dropdown]
  /// - `DateTime` → [datePicker]
  /// - `List<String>` → [tags]
  /// - `List<E>` of an enum `E` → [multiSelect]
  /// - `int`, `double`, `num` → [numberInput]
  /// - any other type (`String`, …) → plain text field
  ///
  /// [multilineText], [password], [timePicker] and [dateTimePicker] are never
  /// inferred; set them explicitly.
  auto,

  /// Multi-line [TextFormField].
  multilineText,

  /// Obscured (password) [TextFormField].
  password,

  /// Numeric [TextFormField] with a numeric keyboard and an input formatter.
  /// Inferred for `int`, `double` and `num` fields.
  numberInput,

  /// Date picker backed by [showDatePicker].
  datePicker,

  /// Time picker backed by [showTimePicker]. Supports `Duration` (time since
  /// midnight) and `String` in `HH:mm` format.
  timePicker,

  /// Date picker followed by a time picker, for `DateTime` fields.
  dateTimePicker,

  /// [DropdownButtonFormField] for enum fields.
  dropdown,

  /// [Switch] widget regardless of the field type.
  toggle,

  /// Chips of free text for a `List<String>`: the user
  /// types a value and adds it with Enter or the add button, and removes it
  /// with the chip's delete icon. Inferred for `List<String>` fields.
  tags,

  /// Filter chips, one per value of the enum, for a `List<E>` of an enum `E`: the
  /// user selects any number of values. Inferred for lists
  /// of enums.
  multiSelect,
}
