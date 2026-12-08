import '../../core/code.dart';
import '../../core/field_registries.dart';
import '../../manifest/field_manifest.dart';

/// A `List` field (PF-79) in the detail screen and the list tiles: one chip per
/// value (`PrefabChipList`), the name of an enum value, `toString()` of any
/// other element, and an em dash for an empty or `null` list.
class ListFieldDisplay extends FieldDisplay {
  const ListFieldDisplay();

  @override
  bool accepts(FieldManifest field) => field.isList;

  String _values(FieldManifest field, String receiver) {
    final list = '$receiver.${field.name}';
    final access = field.isNullable ? '?' : '';
    if (field.listElementType == 'String') return list;
    final element = field.listElementIsEnum ? 'e.name' : 'e.toString()';
    return '$list$access.map((e) => $element)';
  }

  @override
  String text(FieldManifest field, String receiver) {
    final join = field.isNullable ? "?.join(', ') ?? '—'" : ".join(', ')";
    return '${_values(field, receiver)}$join';
  }

  @override
  Code? widget(FieldManifest field, String receiver) => Code(
        'PrefabChipList(values: ${_values(field, receiver)})',
        imports: const {Libs.widgets},
      );
}
