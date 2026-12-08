import '../../core/artifact.dart';
import '../../core/code.dart';
import '../../core/entity_context.dart';
import '../../core/feature.dart';
import '../../core/library_emitter.dart';
import '../../generators/routes_generator.dart';
import '../../manifest/entity_manifest.dart';
import '../breadcrumbs/breadcrumb_items.dart';

/// The navigation destinations of the app shell (PF-83).
///
/// Adds one artifact per source file, `$<file>Destinations`: a
/// `List<PrefabDestination>` with one destination per top-level entity of the
/// file (no `@Parent`, not `@Destination(enabled: false)`). The app passes the
/// lists of all its files, plus its own hand-written destinations, to
/// `prefabShellRoute`, so the shell is independent of how the routes are
/// generated or promoted.
class NavigationFeature extends Feature {
  const NavigationFeature();

  @override
  String get name => 'navigation';

  @override
  List<ArtifactFactory> get artifacts => const [DestinationsArtifact.create];

  @override
  void contribute(EntityContext entity, ArtifactSet artifacts) {}
}

/// The `$<file>Destinations` getter of one source file (one artifact per
/// library).
class DestinationsArtifact extends Artifact {
  DestinationsArtifact(this.entity, this.manifests);

  /// The first entity of the library.
  final EntityContext entity;

  /// The entities of the library that are destinations.
  final List<EntityManifest> manifests;

  /// The icon of an entity that sets none.
  static const defaultIcon = 'folder_outlined';

  static Iterable<Artifact> create(EntityContext entity) {
    if (entity.manifest != entity.libraryManifests.first) return const [];
    final manifests = [
      for (final m in entity.libraryManifests)
        if (!m.hasParent && m.destination.enabled) m,
    ];
    return manifests.isEmpty
        ? const []
        : [DestinationsArtifact(entity, manifests)];
  }

  @override
  ArtifactId get id =>
      ArtifactId(ArtifactKind.destinations, entity.manifest.entityName);

  @override
  String get primaryName => destinationsGetterName(entity.sourceFileName);

  /// `product.dart` -> `$productDestinations`, like the routes getter.
  static String destinationsGetterName(String sourceFileName) =>
      RoutesArtifact.routesGetterName(sourceFileName)
          .replaceFirst(RegExp(r'Routes$'), 'Destinations');

  @override
  Code emit() {
    final items = [
      for (final m in manifests)
        '''
const PrefabDestination(
  label: '${escapeDartString(m.destination.label ?? m.title)}',
  icon: Icons.${m.destination.icon ?? defaultIcon},
  path: '/${m.path}',${m.destination.order == 0 ? '' : '\n  order: ${m.destination.order},'}
),''',
    ];
    return Code(
      '''
List<PrefabDestination> get $primaryName => [
${indent(items.join('\n'), 2)}
];''',
      imports: {Libs.materialUi, Libs.widgets},
    );
  }
}
