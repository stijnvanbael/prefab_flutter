import '../../core/artifact.dart';
import '../../core/code.dart';
import '../../core/entity_context.dart';
import '../../core/feature.dart';
import '../../generators/detail_screen_generator.dart';
import '../../generators/list_screen_generator.dart';
import '../../manifest/entity_manifest.dart';
import 'breadcrumb_items.dart';

/// The breadcrumb row of list and detail screens of entities nested two or
/// more levels deep.
///
/// Each ancestor is a tappable step labelled with the first visible field of
/// the ancestor, read from the ancestor's detail provider; the last step is
/// the entity's own title (the plural title on the list screen). Contributes
/// to `appBarBottom` of both screens.
class BreadcrumbsFeature extends Feature {
  const BreadcrumbsFeature();

  static const _name = 'breadcrumbs';

  @override
  String get name => _name;

  @override
  void contribute(EntityContext entity, ArtifactSet artifacts) {
    final m = entity.manifest;
    if (!m.hasBreadcrumbs) return;
    final id = m.entityName;
    artifacts
        .get<ListScreenArtifact>(ArtifactKind.listScreen, id)
        ?.appBarBottom
        .add(_name, _bottom(m, m.pluralTitle));
    artifacts
        .get<DetailScreenArtifact>(ArtifactKind.detailScreen, id)
        ?.appBarBottom
        .add(_name, _bottom(m, m.title));
  }

  /// The `bottom:` argument of the AppBar of [m], ending in [last]: the
  /// plural title on the list screen, the title on the detail screen.
  static Code _bottom(EntityManifest m, String last) {
    final lines = <String>[
      'bottom: PrefabBreadcrumbBar(',
      '  items: [',
    ];
    lines.addAll(ancestorBreadcrumbItems(m));
    lines
      ..add("    const PrefabBreadcrumb(label: '${escapeDartString(last)}'),")
      ..add('  ],')
      ..add('),');
    return Code(
      lines.join('\n'),
      imports: {
        Libs.goRouter,
        Libs.widgets,
        // The ancestors' detail providers live in the other `.prefab.dart`
        // when they are declared in another library.
        ...ancestorImports([m]),
      },
    );
  }
}
