// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// PrefabGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
//
// ignore_for_file: curly_braces_in_flow_control_structures, deprecated_member_use
// **************************************************************************
// PrefabGenerator
// **************************************************************************

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

import 'dart:async';
import 'plural_titles.dart';

class CategoryApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  CategoryApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<Category>> list(
      {String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/categories',
      queryParameters: _adapter.queryParameters(
        search: search,
        sort: sort,
        descending: descending,
        page: page,
        pageSize: pageSize,
      ),
    );
    return _adapter.parsePage(
      response.data,
      Category.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<Category> getById(int id) async {
    final response = await _dio.get('/categories/${_adapter.encodeId(id)}');
    return Category.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(Category category) async {
    await _dio.delete('/categories/${_adapter.encodeId(category.id)}');
  }
}

class PersonApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  PersonApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<Person>> list(
      {String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/people',
      queryParameters: _adapter.queryParameters(
        search: search,
        sort: sort,
        descending: descending,
        page: page,
        pageSize: pageSize,
      ),
    );
    return _adapter.parsePage(
      response.data,
      Person.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<Person> getById(int id) async {
    final response = await _dio.get('/people/${_adapter.encodeId(id)}');
    return Person.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(Person person) async {
    await _dio.delete('/people/${_adapter.encodeId(person.id)}');
  }
}

class TaskApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  TaskApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<Task>> list(
      {required int personId,
      String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/people/$personId/tasks',
      queryParameters: _adapter.queryParameters(
        search: search,
        sort: sort,
        descending: descending,
        page: page,
        pageSize: pageSize,
      ),
    );
    return _adapter.parsePage(
      response.data,
      Task.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<Task> getById(int id, {required int personId}) async {
    final response =
        await _dio.get('/people/$personId/tasks/${_adapter.encodeId(id)}');
    return Task.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(Task task, {required int personId}) async {
    await _dio.delete('/people/$personId/tasks/${_adapter.encodeId(task.id)}');
  }
}

class TaskNoteApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  TaskNoteApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<TaskNote>> list(
      {required int personId,
      required int taskId,
      String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/people/$personId/tasks/$taskId/notes',
      queryParameters: _adapter.queryParameters(
        search: search,
        sort: sort,
        descending: descending,
        page: page,
        pageSize: pageSize,
      ),
    );
    return _adapter.parsePage(
      response.data,
      TaskNote.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<TaskNote> getById(int id,
      {required int personId, required int taskId}) async {
    final response = await _dio
        .get('/people/$personId/tasks/$taskId/notes/${_adapter.encodeId(id)}');
    return TaskNote.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(TaskNote taskNote,
      {required int personId, required int taskId}) async {
    await _dio.delete(
        '/people/$personId/tasks/$taskId/notes/${_adapter.encodeId(taskNote.id)}');
  }
}

final categoryDetailProvider = FutureProvider.autoDispose.family<Category, int>(
    (ref, id) => ref.watch(categoryApiClientProvider).getById(id));

final categorysProvider =
    AsyncNotifierProvider.autoDispose<CategorysNotifier, PrefabPage<Category>>(
        CategorysNotifier.new);

class CategorysNotifier extends AutoDisposeAsyncNotifier<PrefabPage<Category>> {
  CategoryApiClient get _client => ref.read(categoryApiClientProvider);

  String _search = '';
  String? _sort;
  bool _descending = false;
  int _page = 0;
  int? _pageSize;
  Timer? _searchDebounce;

  /// The search text currently applied to the list.
  String get search => _search;

  /// The field the list is sorted by, or `null`.
  String? get sort => _sort;

  /// Whether the list is sorted descending.
  bool get descending => _descending;

  /// Zero-based index of the current page.
  int get page => _page;

  @override
  Future<PrefabPage<Category>> build() {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state = const AsyncLoading<PrefabPage<Category>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize));
  }

  /// Applies [query] after a short pause in typing and
  /// returns to the first page.
  void setSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query == _search) return;
      _search = query;
      _page = 0;
      _load();
    });
  }

  /// Sorts by [field] (`null` clears the sort) and reloads.
  Future<void> setSort(String? field, {bool descending = false}) {
    _sort = field;
    _descending = descending;
    _page = 0;
    return _load();
  }

  /// Loads the zero-based page [page].
  Future<void> goToPage(int page) {
    _page = page;
    return _load();
  }

  /// Changes the page size and returns to the first page.
  Future<void> setPageSize(int pageSize) {
    _pageSize = pageSize;
    _page = 0;
    return _load();
  }
}

final categoryApiClientProvider = Provider.autoDispose<CategoryApiClient>(
    (ref) => CategoryApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

final personDetailProvider = FutureProvider.autoDispose.family<Person, int>(
    (ref, id) => ref.watch(personApiClientProvider).getById(id));

final personsProvider =
    AsyncNotifierProvider.autoDispose<PersonsNotifier, PrefabPage<Person>>(
        PersonsNotifier.new);

class PersonsNotifier extends AutoDisposeAsyncNotifier<PrefabPage<Person>> {
  PersonApiClient get _client => ref.read(personApiClientProvider);

  String _search = '';
  String? _sort;
  bool _descending = false;
  int _page = 0;
  int? _pageSize;
  Timer? _searchDebounce;

  /// The search text currently applied to the list.
  String get search => _search;

  /// The field the list is sorted by, or `null`.
  String? get sort => _sort;

  /// Whether the list is sorted descending.
  bool get descending => _descending;

  /// Zero-based index of the current page.
  int get page => _page;

  @override
  Future<PrefabPage<Person>> build() {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state = const AsyncLoading<PrefabPage<Person>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize));
  }

  /// Applies [query] after a short pause in typing and
  /// returns to the first page.
  void setSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query == _search) return;
      _search = query;
      _page = 0;
      _load();
    });
  }

  /// Sorts by [field] (`null` clears the sort) and reloads.
  Future<void> setSort(String? field, {bool descending = false}) {
    _sort = field;
    _descending = descending;
    _page = 0;
    return _load();
  }

  /// Loads the zero-based page [page].
  Future<void> goToPage(int page) {
    _page = page;
    return _load();
  }

  /// Changes the page size and returns to the first page.
  Future<void> setPageSize(int pageSize) {
    _pageSize = pageSize;
    _page = 0;
    return _load();
  }
}

final personApiClientProvider = Provider.autoDispose<PersonApiClient>((ref) =>
    PersonApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

final taskDetailProvider = FutureProvider.autoDispose.family<Task, (int, int)>(
    (ref, args) =>
        ref.watch(taskApiClientProvider).getById(args.$1, personId: args.$2));

final tasksProvider = AsyncNotifierProvider.autoDispose
    .family<TasksNotifier, PrefabPage<Task>, int>(TasksNotifier.new);

class TasksNotifier
    extends AutoDisposeFamilyAsyncNotifier<PrefabPage<Task>, int> {
  int get personId => arg;

  TaskApiClient get _client => ref.read(taskApiClientProvider);

  String _search = '';
  String? _sort;
  bool _descending = false;
  int _page = 0;
  int? _pageSize;
  Timer? _searchDebounce;

  /// The search text currently applied to the list.
  String get search => _search;

  /// The field the list is sorted by, or `null`.
  String? get sort => _sort;

  /// Whether the list is sorted descending.
  bool get descending => _descending;

  /// Zero-based index of the current page.
  int get page => _page;

  @override
  Future<PrefabPage<Task>> build(int arg) {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        personId: personId,
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state = const AsyncLoading<PrefabPage<Task>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _client.list(
        personId: personId,
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize));
  }

  /// Applies [query] after a short pause in typing and
  /// returns to the first page.
  void setSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query == _search) return;
      _search = query;
      _page = 0;
      _load();
    });
  }

  /// Sorts by [field] (`null` clears the sort) and reloads.
  Future<void> setSort(String? field, {bool descending = false}) {
    _sort = field;
    _descending = descending;
    _page = 0;
    return _load();
  }

  /// Loads the zero-based page [page].
  Future<void> goToPage(int page) {
    _page = page;
    return _load();
  }

  /// Changes the page size and returns to the first page.
  Future<void> setPageSize(int pageSize) {
    _pageSize = pageSize;
    _page = 0;
    return _load();
  }
}

final taskApiClientProvider = Provider.autoDispose<TaskApiClient>((ref) =>
    TaskApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

final taskNoteDetailProvider = FutureProvider.autoDispose
    .family<TaskNote, (int, int, int)>((ref, args) => ref
        .watch(taskNoteApiClientProvider)
        .getById(args.$1, personId: args.$2, taskId: args.$3));

final taskNotesProvider = AsyncNotifierProvider.autoDispose
    .family<TaskNotesNotifier, PrefabPage<TaskNote>, (int, int)>(
        TaskNotesNotifier.new);

class TaskNotesNotifier
    extends AutoDisposeFamilyAsyncNotifier<PrefabPage<TaskNote>, (int, int)> {
  int get personId => arg.$1;
  int get taskId => arg.$2;

  TaskNoteApiClient get _client => ref.read(taskNoteApiClientProvider);

  String _search = '';
  String? _sort;
  bool _descending = false;
  int _page = 0;
  int? _pageSize;
  Timer? _searchDebounce;

  /// The search text currently applied to the list.
  String get search => _search;

  /// The field the list is sorted by, or `null`.
  String? get sort => _sort;

  /// Whether the list is sorted descending.
  bool get descending => _descending;

  /// Zero-based index of the current page.
  int get page => _page;

  @override
  Future<PrefabPage<TaskNote>> build((int, int) arg) {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        personId: personId,
        taskId: taskId,
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state = const AsyncLoading<PrefabPage<TaskNote>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _client.list(
        personId: personId,
        taskId: taskId,
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize));
  }

  /// Applies [query] after a short pause in typing and
  /// returns to the first page.
  void setSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query == _search) return;
      _search = query;
      _page = 0;
      _load();
    });
  }

  /// Sorts by [field] (`null` clears the sort) and reloads.
  Future<void> setSort(String? field, {bool descending = false}) {
    _sort = field;
    _descending = descending;
    _page = 0;
    return _load();
  }

  /// Loads the zero-based page [page].
  Future<void> goToPage(int page) {
    _page = page;
    return _load();
  }

  /// Changes the page size and returns to the first page.
  Future<void> setPageSize(int pageSize) {
    _pageSize = pageSize;
    _page = 0;
    return _load();
  }
}

final taskNoteApiClientProvider = Provider.autoDispose<TaskNoteApiClient>(
    (ref) => TaskNoteApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

class CategoryDetailScreen extends ConsumerWidget {
  final int id;

  const CategoryDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryAsync = ref.watch(categoryDetailProvider(id));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Category'),
      ),
      body: categoryAsync.when(
        data: (category) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Name',
              Text(category.name.toString()),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) =>
            ref.read(prefabBackendProvider).parseError(error).isNotFound
                ? prefabTheme.notFoundBuilder(
                    context, () => context.go('/categories'))
                : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class PersonDetailScreen extends ConsumerWidget {
  final int id;

  const PersonDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personAsync = ref.watch(personDetailProvider(id));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Person'),
      ),
      body: personAsync.when(
        data: (person) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Name',
              Text(person.name.toString()),
            ),
            ListTile(
              title: const Text('Task'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/people/$id/tasks'),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) => ref
                .read(prefabBackendProvider)
                .parseError(error)
                .isNotFound
            ? prefabTheme.notFoundBuilder(context, () => context.go('/people'))
            : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class TaskDetailScreen extends ConsumerWidget {
  final int id;
  final int personId;

  const TaskDetailScreen({super.key, required this.id, required this.personId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(taskDetailProvider((id, personId)));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task'),
      ),
      body: taskAsync.when(
        data: (task) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Title',
              Text(task.title.toString()),
            ),
            ListTile(
              title: const Text('Task Note'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/people/$personId/tasks/$id/notes'),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) =>
            ref.read(prefabBackendProvider).parseError(error).isNotFound
                ? prefabTheme.notFoundBuilder(
                    context, () => context.go('/people/$personId/tasks'))
                : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class TaskNoteDetailScreen extends ConsumerWidget {
  final int id;
  final int personId;
  final int taskId;

  const TaskNoteDetailScreen(
      {super.key,
      required this.id,
      required this.personId,
      required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskNoteAsync =
        ref.watch(taskNoteDetailProvider((id, personId, taskId)));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Note'),
        bottom: PrefabBreadcrumbBar(
          items: [
            PrefabBreadcrumb(
              label: ref
                      .watch(personDetailProvider(personId))
                      .valueOrNull
                      ?.name
                      .toString() ??
                  '…',
              onTap: () => context.go('/people/$personId'),
            ),
            PrefabBreadcrumb(
              label: ref
                      .watch(taskDetailProvider((taskId, personId)))
                      .valueOrNull
                      ?.title
                      .toString() ??
                  '…',
              onTap: () => context.go('/people/$personId/tasks/$taskId'),
            ),
            const PrefabBreadcrumb(label: 'Task Note'),
          ],
        ),
      ),
      body: taskNoteAsync.when(
        data: (taskNote) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Text',
              Text(taskNote.text.toString()),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) =>
            ref.read(prefabBackendProvider).parseError(error).isNotFound
                ? prefabTheme.notFoundBuilder(context,
                    () => context.go('/people/$personId/tasks/$taskId/notes'))
                : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class CategoryListScreen extends ConsumerWidget {
  const CategoryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorysAsync = ref.watch(categorysProvider);
    final notifier = ref.read(categorysProvider.notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
      ),
      body: Column(
        children: [
          Expanded(
            child: categorysAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final category = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(category.name.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () =>
                              context.push('/categories/${category.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: categorysAsync.valueOrNull?.page ?? 0,
            totalPages: categorysAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

class PersonListScreen extends ConsumerWidget {
  const PersonListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personsAsync = ref.watch(personsProvider);
    final notifier = ref.read(personsProvider.notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
      ),
      body: Column(
        children: [
          Expanded(
            child: personsAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final person = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(person.name.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () => context.push('/people/${person.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: personsAsync.valueOrNull?.page ?? 0,
            totalPages: personsAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

class TaskListScreen extends ConsumerWidget {
  final int personId;

  const TaskListScreen({super.key, required this.personId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider(personId));
    final notifier = ref.read(tasksProvider(personId).notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
      ),
      body: Column(
        children: [
          Expanded(
            child: tasksAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final task = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(task.title.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () => context
                              .push('/people/$personId/tasks/${task.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: tasksAsync.valueOrNull?.page ?? 0,
            totalPages: tasksAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

class TaskNoteListScreen extends ConsumerWidget {
  final int personId;
  final int taskId;

  const TaskNoteListScreen(
      {super.key, required this.personId, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskNotesAsync = ref.watch(taskNotesProvider((personId, taskId)));
    final notifier = ref.read(taskNotesProvider((personId, taskId)).notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Notes'),
        bottom: PrefabBreadcrumbBar(
          items: [
            PrefabBreadcrumb(
              label: ref
                      .watch(personDetailProvider(personId))
                      .valueOrNull
                      ?.name
                      .toString() ??
                  '…',
              onTap: () => context.go('/people/$personId'),
            ),
            PrefabBreadcrumb(
              label: ref
                      .watch(taskDetailProvider((taskId, personId)))
                      .valueOrNull
                      ?.title
                      .toString() ??
                  '…',
              onTap: () => context.go('/people/$personId/tasks/$taskId'),
            ),
            const PrefabBreadcrumb(label: 'Task Notes'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: taskNotesAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final taskNote = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(taskNote.text.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () => context.push(
                              '/people/$personId/tasks/$taskId/notes/${taskNote.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: taskNotesAsync.valueOrNull?.page ?? 0,
            totalPages: taskNotesAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

List<RouteBase> get $pluralTitlesRoutes => [
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoryListScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => int.tryParse(
                        state.pathParameters['id']!) ==
                    null
                ? PrefabNotFoundScreen(
                    onBack: () => context.go(
                        PrefabNotFoundScreen.parentOf(state.matchedLocation)))
                : CategoryDetailScreen(
                    id: int.parse(state.pathParameters['id']!)),
          ),
        ],
      ),
      GoRoute(
        path: '/people',
        builder: (context, state) => const PersonListScreen(),
        routes: [
          GoRoute(
            path: ':personId',
            builder: (context, state) => int.tryParse(
                        state.pathParameters['personId']!) ==
                    null
                ? PrefabNotFoundScreen(
                    onBack: () => context.go(
                        PrefabNotFoundScreen.parentOf(state.matchedLocation)))
                : PersonDetailScreen(
                    id: int.parse(state.pathParameters['personId']!)),
            routes: [
              GoRoute(
                path: 'tasks',
                builder: (context, state) =>
                    int.tryParse(state.pathParameters['personId']!) == null
                        ? PrefabNotFoundScreen(
                            onBack: () => context.go(
                                PrefabNotFoundScreen.parentOf(
                                    state.matchedLocation)))
                        : TaskListScreen(
                            personId:
                                int.parse(state.pathParameters['personId']!)),
                routes: [
                  GoRoute(
                    path: ':taskId',
                    builder: (context, state) => int.tryParse(
                                    state.pathParameters['personId']!) ==
                                null ||
                            int.tryParse(state.pathParameters['taskId']!) ==
                                null
                        ? PrefabNotFoundScreen(
                            onBack: () => context.go(
                                PrefabNotFoundScreen.parentOf(
                                    state.matchedLocation)))
                        : TaskDetailScreen(
                            id: int.parse(state.pathParameters['taskId']!),
                            personId:
                                int.parse(state.pathParameters['personId']!)),
                    routes: [
                      GoRoute(
                        path: 'notes',
                        builder: (context, state) => int.tryParse(
                                        state.pathParameters['personId']!) ==
                                    null ||
                                int.tryParse(state.pathParameters['taskId']!) ==
                                    null
                            ? PrefabNotFoundScreen(
                                onBack: () => context.go(
                                    PrefabNotFoundScreen.parentOf(
                                        state.matchedLocation)))
                            : TaskNoteListScreen(
                                personId:
                                    int.parse(state.pathParameters['personId']!),
                                taskId: int.parse(state.pathParameters['taskId']!)),
                        routes: [
                          GoRoute(
                            path: ':id',
                            builder: (context, state) => int.tryParse(state
                                            .pathParameters['personId']!) ==
                                        null ||
                                    int.tryParse(state.pathParameters['taskId']!) ==
                                        null ||
                                    int.tryParse(state.pathParameters['id']!) ==
                                        null
                                ? PrefabNotFoundScreen(
                                    onBack: () => context.go(PrefabNotFoundScreen.parentOf(
                                        state.matchedLocation)))
                                : TaskNoteDetailScreen(
                                    id: int.parse(state.pathParameters['id']!),
                                    personId: int.parse(state.pathParameters['personId']!),
                                    taskId: int.parse(state.pathParameters['taskId']!)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ];

List<PrefabDestination> get $pluralTitlesDestinations => [
      const PrefabDestination(
        label: 'Category',
        icon: Icons.folder_outlined,
        path: '/categories',
      ),
      const PrefabDestination(
        label: 'Person',
        icon: Icons.folder_outlined,
        path: '/people',
      ),
    ];
