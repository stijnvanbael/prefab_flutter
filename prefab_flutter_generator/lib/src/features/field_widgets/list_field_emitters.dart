import 'package:prefab_flutter/prefab_flutter.dart';
import 'package:source_gen/source_gen.dart';

import '../../core/code.dart';
import '../../manifest/field_manifest.dart';
import 'form_field_emitter.dart';
import 'form_validation.dart';

/// Shared by the widgets that edit a `List` as a whole (PF-79); the form state
/// keeps the list in `_<name>Value`, which is never `null`.
///
/// A list is required (at least one value) only with an explicit
/// `Validator.required`: an empty list is a value, unlike an empty text.
abstract class ListFieldEmitter extends FormFieldEmitter {
  const ListFieldEmitter();

  @override
  bool get usesController => false;

  @override
  bool get isTextInput => false;

  /// The element type of [field], which the widget supports.
  bool supportsElement(FieldManifest field);

  /// What the widget needs to know about [field] beyond the label.
  String extraArguments(FieldManifest field) => '';

  Set<String> get imports => const {Libs.widgets};

  @override
  void check(FieldManifest field) {
    if (!field.isList || !supportsElement(field)) {
      throw InvalidGenerationSourceError(
        'Field "${field.name}" uses FieldWidget.${widget.name} but has type '
        '${field.dartType}. ${widget.name} supports ${_supports()}.',
      );
    }
  }

  String _supports();

  @override
  Code? stateDeclaration(FieldManifest field) =>
      Code('  List<${field.listElementType}> _${field.name}Value = [];\n');

  @override
  Code initialValue(FieldManifest field, String entity) {
    final source = field.isNullable
        ? '$entity.${field.name} ?? const []'
        : '$entity.${field.name}';
    return Code('    _${field.name}Value = List.of($source);\n');
  }

  @override
  String valueExpression(FieldManifest field) => field.isNullable
      ? '_${field.name}Value.isEmpty ? null : _${field.name}Value'
      : '_${field.name}Value';

  @override
  Code formField(FieldManifest field) {
    checkValidatorsFor(field, this);
    final buffer = StringBuffer()
      ..writeln('            ${_widgetName(field)}(')
      ..writeln("              label: '${field.label}',");
    final extra = extraArguments(field);
    if (extra.isNotEmpty) buffer.write(extra);
    buffer
      ..writeln('              initialValue: _${field.name}Value,')
      ..writeln('              onChanged: (v) => _${field.name}Value = v,');
    if (field.validators.any((v) => v is RequiredValidator)) {
      buffer.writeln(
        '              validator: (value) => value == null || value.isEmpty '
        '? ${requiredMessage(field)} : null,',
      );
    }
    buffer.writeln('            ),');
    return Code(buffer.toString(), imports: imports);
  }

  String _widgetName(FieldManifest field);
}

/// [FieldWidget.tags]: chips of free text for a `List<String>`.
class TagsFieldEmitter extends ListFieldEmitter {
  const TagsFieldEmitter();

  @override
  FieldWidget get widget => FieldWidget.tags;

  @override
  bool supportsElement(FieldManifest field) => field.listElementType == 'String';

  @override
  bool accepts(FieldManifest field) => supportsElement(field);

  @override
  String _supports() => 'List<String>';

  @override
  String _widgetName(FieldManifest field) => 'PrefabTagsField';
}

/// [FieldWidget.multiSelect]: filter chips, one per value of an enum, for a
/// `List` of that enum.
class MultiSelectFieldEmitter extends ListFieldEmitter {
  const MultiSelectFieldEmitter();

  @override
  FieldWidget get widget => FieldWidget.multiSelect;

  @override
  bool supportsElement(FieldManifest field) => field.listElementIsEnum;

  @override
  bool accepts(FieldManifest field) => supportsElement(field);

  @override
  String _supports() => 'a List of an enum';

  @override
  String _widgetName(FieldManifest field) =>
      'PrefabMultiSelectField<${field.listElementType}>';

  @override
  String extraArguments(FieldManifest field) =>
      '              options: ${field.listElementType}.values,\n'
      '              labelOf: (v) => v.name,\n';
}
