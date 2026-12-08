import 'package:analyzer/dart/element/element.dart';
import 'package:prefab_flutter/prefab_flutter.dart';
import 'package:source_gen/source_gen.dart';

final _destinationChecker =
    TypeChecker.typeNamed(Destination, inPackage: 'prefab_flutter');

/// The navigation destination of an entity (`@Destination`, PF-83): the
/// defaults, or what the annotation sets.
class DestinationManifest {
  const DestinationManifest({
    this.icon,
    this.label,
    this.order = 0,
    this.enabled = true,
  });

  /// Member of `Icons`, `null` for the default icon.
  final String? icon;

  /// Text of the destination, `null` for the entity's title.
  final String? label;

  final int order;

  final bool enabled;

  /// Reads `@Destination` of [element]; the defaults without it.
  static DestinationManifest from(ClassElement element) {
    final annotation = _destinationChecker.firstAnnotationOf(element);
    if (annotation == null) return const DestinationManifest();
    final reader = ConstantReader(annotation);
    final icon = reader.peek('icon')?.stringValue;
    if (icon != null && !RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(icon)) {
      throw InvalidGenerationSourceError(
        "@Destination(icon: '$icon') must be the name of a member of Icons "
        "as a string, e.g. 'inventory_2'.",
        element: element,
      );
    }
    return DestinationManifest(
      icon: icon,
      label: reader.peek('label')?.stringValue,
      order: reader.peek('order')?.intValue ?? 0,
      enabled: reader.peek('enabled')?.boolValue ?? true,
    );
  }
}
